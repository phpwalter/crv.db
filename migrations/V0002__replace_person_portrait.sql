-- V0002: replace a person's portrait in place
--
--   api.person_portraits()         a person's active portraits (to pick the one to replace)
--   api.replace_person_portrait()  new picture, same image_id: the image row is updated,
--                                  the person link (primary, order) is untouched
--
-- The image keeps its id, so every reference to it stays valid. The previous
-- checksum, size and file name are written into image.notes so the history is
-- not lost; the old file itself is kept by the intake script in
-- people/_removed/<folder>/.
--
-- Safe to run more than once.

begin;

-- ---------------------------------------------------------------------------
-- api.person_portraits: active portraits, primary first
-- ---------------------------------------------------------------------------
create or replace function api.person_portraits(p_person_id bigint)
returns table (image_id uuid, file_name text, thumb_file_name text, width integer, height integer,
               is_primary boolean, sort_order smallint, checksum_sha256 text)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select i.image_id, i.file_name, i.thumb_file_name, i.width, i.height,
           pi.is_primary, pi.sort_order, i.checksum_sha256
      from crv.person_image pi
      join crv.image i on i.image_id = pi.image_id
     where pi.person_id = p_person_id and pi.is_active and i.is_active
     order by pi.is_primary desc, pi.sort_order nulls last, i.created_at;
$$;
alter function api.person_portraits(bigint) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- api.replace_person_portrait: same image_id, new picture
-- ---------------------------------------------------------------------------
create or replace function api.replace_person_portrait(
    p_person_id        bigint,
    p_image_id         uuid,              -- the portrait being replaced (keeps this id)
    p_mime_type        text,
    p_width            integer,
    p_height           integer,
    p_file_bytes       bigint,
    p_sha256           text,
    p_make_primary     boolean  default false,
    p_taken_year       smallint default null,   -- null keeps the current year
    p_taken_year_circa boolean  default null,
    p_notes            text     default null)
returns table (image_id uuid, file_name text, is_primary boolean, sort_order smallint)
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    v_old     crv.image%rowtype;
    v_ext     text;
    v_file    text;
    v_primary boolean;
    v_order   smallint;
begin
    perform crv.require_user();

    select i.* into v_old
      from crv.image i
      join crv.person_image pi on pi.image_id = i.image_id
     where i.image_id = p_image_id and pi.person_id = p_person_id
       and i.is_active and pi.is_active
       for update of i;
    if not found then
        raise exception 'image % is not an active portrait of person %', p_image_id, p_person_id;
    end if;

    if exists (select 1 from crv.image i where i.checksum_sha256 = lower(p_sha256)) then
        raise exception 'this image is already stored (checksum %)', lower(p_sha256);
    end if;

    v_ext  := case p_mime_type when 'image/webp' then 'webp' when 'image/png' then 'png'
                               when 'image/jpeg' then 'jpg' end;
    if v_ext is null then raise exception 'unsupported mime type %', p_mime_type; end if;
    v_file := p_image_id::text || '.' || v_ext;

    update crv.image i
       set file_name        = v_file,
           mime_type        = p_mime_type,
           width            = p_width,
           height           = p_height,
           file_bytes       = p_file_bytes,
           checksum_sha256  = lower(p_sha256),
           taken_year       = coalesce(p_taken_year, i.taken_year),
           taken_year_circa = case when p_taken_year is not null then coalesce(p_taken_year_circa, false)
                                   else i.taken_year_circa end,
           notes            = concat_ws(E'\n', nullif(btrim(i.notes), ''),
                                format('Replaced %s: was %s, %sx%s, %s bytes, sha256 %s.%s',
                                       to_char(now(), 'YYYY-MM-DD'), v_old.file_name,
                                       v_old.width, v_old.height, v_old.file_bytes,
                                       v_old.checksum_sha256,
                                       coalesce(' ' || nullif(btrim(p_notes), ''), '')))
     where i.image_id = p_image_id;

    if coalesce(p_make_primary, false) then
        update crv.person_image pi set is_primary = false
         where pi.person_id = p_person_id and pi.is_primary and pi.is_active
           and pi.image_id <> p_image_id;
        update crv.person_image pi set sort_order = coalesce(pi.sort_order, 1) + 1
         where pi.person_id = p_person_id and pi.is_active and pi.image_id <> p_image_id;
        update crv.person_image pi set is_primary = true, sort_order = 1
         where pi.person_id = p_person_id and pi.image_id = p_image_id and pi.is_active;
    end if;

    select pi.is_primary, pi.sort_order into v_primary, v_order
      from crv.person_image pi
     where pi.person_id = p_person_id and pi.image_id = p_image_id and pi.is_active;

    perform crv.queue_rebuild('person', p_person_id::text, 'portrait replaced');
    return query select p_image_id, v_file, v_primary, v_order;
end
$$;
alter function api.replace_person_portrait(bigint, uuid, text, integer, integer, bigint, text,
                                           boolean, smallint, boolean, text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Grants (same as the other api functions)
-- ---------------------------------------------------------------------------
revoke all on function api.person_portraits(bigint) from public;
revoke all on function api.replace_person_portrait(bigint, uuid, text, integer, integer, bigint, text,
                                                   boolean, smallint, boolean, text) from public;
grant execute on function api.person_portraits(bigint) to crv_app, crv_owner;
grant execute on function api.replace_person_portrait(bigint, uuid, text, integer, integer, bigint, text,
                                                      boolean, smallint, boolean, text) to crv_app, crv_owner;

commit;
