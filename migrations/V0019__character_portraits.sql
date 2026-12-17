-- V0019: character portraits, filed by show
--
--   crv.image.owner_character_id   an image can belong to a character (still at most one owner)
--   crv.image_path_v               character portraits live in shows/<show>/characters
--   crv.character_image            character <-> portrait; one active portrait per character
--   api.set_character_portrait()   store a character's portrait, replacing the active one
--   api.show_character_portraits() a show's active character portraits, for the generator
--
-- One file per character: <character-slug>_<image-id>.webp (the image id keeps names unique,
-- as every image file name must contain it). A new portrait switches the old record off.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

-- ---------------------------------------------------------------------------
-- Ownership and folder
-- ---------------------------------------------------------------------------
alter table crv.image add column if not exists owner_character_id bigint references crv.show_character (character_id);
create index if not exists image_owner_character_id_idx on crv.image (owner_character_id);
alter table crv.image drop constraint if exists image_one_owner;
alter table crv.image add constraint image_one_owner
    check (num_nonnulls(owner_person_id, owner_show_id, owner_episode_id, owner_character_id) <= 1);

create or replace view crv.image_path_v as
 with f as (
    select i.*,
           case
               when p.person_id is not null then 'people/' || p.folder_name
               when s.show_id is not null then 'shows/' || s.slug
               when es.show_id is not null then 'shows/' || es.slug || '/episodes'
               when cs.show_id is not null then 'shows/' || cs.slug || '/characters'
               else 'people/_group'
           end as folder
      from crv.image i
      left join crv.person p on p.person_id = i.owner_person_id
      left join crv.show s on s.show_id = i.owner_show_id
      left join crv.episode e on e.episode_id = i.owner_episode_id
      left join crv.show es on es.show_id = e.show_id
      left join crv.show_character c on c.character_id = i.owner_character_id
      left join crv.show cs on cs.show_id = c.show_id
     where i.is_active
 )
 select image_id, folder,
        '/public/' || folder || '/' || file_name as image_path,
        '/public/' || folder || '/' || thumb_file_name as thumb_path,
        owner_person_id, owner_show_id, owner_episode_id, owner_character_id
   from f;

-- ---------------------------------------------------------------------------
-- Character <-> portrait
-- ---------------------------------------------------------------------------
create table if not exists crv.character_image (
    character_id bigint not null references crv.show_character (character_id),
    image_id     uuid   not null references crv.image (image_id),
    primary key (character_id, image_id)
);
alter table crv.character_image owner to crv_owner;
call crv.standardize_table('character_image');
create unique index if not exists character_image_one_active on crv.character_image (character_id) where is_active;
create index if not exists character_image_image_id_idx on crv.character_image (image_id);
comment on table crv.character_image is 'A character''s portrait (filed under its show); one active per character.';

-- ---------------------------------------------------------------------------
-- Write: set (or replace) a character's portrait
-- ---------------------------------------------------------------------------
create or replace function api.set_character_portrait(
    p_character_id bigint, p_image_id uuid, p_mime_type text, p_width integer, p_height integer,
    p_file_bytes bigint, p_sha256 text, p_caption text default null, p_credit text default null,
    p_rights text default 'original', p_notes text default null)
returns table (image_id uuid, file_name text, show_slug text, genre_slug text, replaced_file_name text)
language plpgsql security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    v_name     text;
    v_show     text;
    v_genre    text;
    v_rights   smallint;
    v_file     text;
    v_old      uuid;
    v_old_file text;
begin
    perform crv.require_user();

    select c.character_name, s.slug,
           (select crv.slugify(g.canonical_key) from crv.show_genre sg join crv.genre g using (genre_id)
             where sg.show_id = s.show_id and sg.is_active order by g.genre_id limit 1)
      into v_name, v_show, v_genre
      from crv.show_character c join crv.show s on s.show_id = c.show_id
     where c.character_id = p_character_id and c.is_active and s.is_active;
    if v_name is null then
        raise exception 'Character % not found', p_character_id using errcode = 'CV404';
    end if;
    select r.rights_id into v_rights from crv.image_rights r where r.code = p_rights and r.is_active;
    if v_rights is null then
        raise exception 'unknown image rights code "%"', p_rights using errcode = 'CV400';
    end if;
    if exists (select 1 from crv.image i where i.checksum_sha256 = lower(p_sha256) and i.is_active) then
        raise exception 'this image is already stored (checksum %)', lower(p_sha256) using errcode = 'CV409';
    end if;

    -- The active portrait (if any) is switched off, not deleted.
    select ci.image_id, i.file_name into v_old, v_old_file
      from crv.character_image ci join crv.image i on i.image_id = ci.image_id
     where ci.character_id = p_character_id and ci.is_active;
    if v_old is not null then
        update crv.character_image ci set is_active = false where ci.character_id = p_character_id and ci.is_active;
        update crv.image i set is_active = false where i.image_id = v_old;
    end if;

    v_file := coalesce(nullif(crv.slugify(v_name), ''), 'character') || '_' || p_image_id::text || '.webp';
    insert into crv.image (image_id, file_name, mime_type, width, height, file_bytes, checksum_sha256,
                           caption, credit, rights_id, notes, owner_character_id)
    values (p_image_id, v_file, p_mime_type, p_width, p_height, p_file_bytes, lower(p_sha256),
            coalesce(nullif(btrim(p_caption), ''), v_name), nullif(btrim(p_credit), ''), v_rights,
            nullif(btrim(p_notes), ''), p_character_id);
    insert into crv.character_image (character_id, image_id) values (p_character_id, p_image_id);

    perform crv.queue_rebuild('show', v_show, 'character portrait');
    return query select p_image_id, v_file, v_show, v_genre, v_old_file;
end
$$;

-- ---------------------------------------------------------------------------
-- Read: a show's character portraits
-- ---------------------------------------------------------------------------
create or replace function api.show_character_portraits(p_slug text)
returns table (character_id bigint, character_name text, image_id uuid, file_name text, width integer,
               height integer, caption text, credit text, may_publish boolean)
language sql stable security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select c.character_id, c.character_name, i.image_id, i.file_name, i.width, i.height, i.caption, i.credit, r.may_publish
      from crv.character_image ci
      join crv.show_character c on c.character_id = ci.character_id
      join crv.show s on s.show_id = c.show_id
      join crv.image i on i.image_id = ci.image_id
      join crv.image_rights r on r.rights_id = i.rights_id
     where s.slug = p_slug and ci.is_active and i.is_active and c.is_active
     order by c.character_name;
$$;

comment on function api.set_character_portrait(bigint, uuid, text, integer, integer, bigint, text, text, text, text, text) is
    'Store a character''s portrait (requires a user): returns its file name and where it is filed; the previous active portrait is switched off and its file name returned.';
comment on function api.show_character_portraits(text) is 'A show''s active character portraits.';
grant execute on function api.set_character_portrait(bigint, uuid, text, integer, integer, bigint, text, text, text, text, text) to crv_app, crv_owner;
grant execute on function api.show_character_portraits(text) to crv_app, crv_owner;

commit;
