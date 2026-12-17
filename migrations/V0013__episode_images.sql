-- V0013: images for episodes
--
--   crv.image_rights 'original'   Original artwork (made for Classic Radio Vault; publishable)
--   crv.image.owner_episode_id    an image can belong to an episode (at most one owner of any kind)
--   crv.image_path_v              episode images live in shows/<show>/episodes
--   crv.episode_image             episode <-> image, one active primary per episode (like person_image)
--   api.episode_ref()             what the API needs to file an upload: show, genre, number, title
--   api.add_episode_image()       store an image and link it to an episode (requires a user)
--   episode records               api.episode_detail and api.show_episode_details gain "images"
--
-- Safe to run more than once.

begin;

-- ---------------------------------------------------------------------------
-- Rights and ownership
-- ---------------------------------------------------------------------------
insert into crv.image_rights (code, rights_name, may_publish, description)
select 'original', 'Original artwork', true, 'Made for Classic Radio Vault (much of it AI-generated); ours to publish.'
 where not exists (select 1 from crv.image_rights where code = 'original');

alter table crv.image add column if not exists owner_episode_id bigint references crv.episode (episode_id);
alter table crv.image drop constraint if exists image_one_owner;
alter table crv.image add constraint image_one_owner
    check (num_nonnulls(owner_person_id, owner_show_id, owner_episode_id) <= 1);
create index if not exists image_owner_episode_idx on crv.image (owner_episode_id) where owner_episode_id is not null;

create or replace view crv.image_path_v as
 with f as (
    select i.image_id, i.file_name, i.thumb_file_name, i.mime_type, i.width, i.height, i.file_bytes,
           i.checksum_sha256, i.caption, i.taken_year, i.taken_year_circa, i.credit, i.source_url, i.rights_id,
           i.rights_notes, i.notes, i.created_at, i.owner_person_id, i.is_active, i.created_by, i.modified_at,
           i.modified_by, i.owner_show_id, i.owner_episode_id,
           case
               when p.person_id is not null then 'people/' || p.folder_name
               when s.show_id is not null then 'shows/' || s.slug
               when es.show_id is not null then 'shows/' || es.slug || '/episodes'
               else 'people/_group'
           end as folder
      from crv.image i
      left join crv.person p on p.person_id = i.owner_person_id
      left join crv.show s on s.show_id = i.owner_show_id
      left join crv.episode e on e.episode_id = i.owner_episode_id
      left join crv.show es on es.show_id = e.show_id
     where i.is_active
 )
 select image_id, folder,
        '/public/' || folder || '/' || file_name as image_path,
        '/public/' || folder || '/' || thumb_file_name as thumb_path,
        owner_person_id, owner_show_id, owner_episode_id
   from f;

-- ---------------------------------------------------------------------------
-- Episode <-> image
-- ---------------------------------------------------------------------------
create table if not exists crv.episode_image (
    episode_id  bigint not null references crv.episode (episode_id),
    image_id    uuid   not null references crv.image (image_id),
    is_primary  boolean not null default false,
    sort_order  smallint,
    primary key (episode_id, image_id)
);
alter table crv.episode_image owner to crv_owner;
call crv.standardize_table('episode_image');
create unique index if not exists episode_image_one_primary on crv.episode_image (episode_id) where is_primary and is_active;
create index if not exists episode_image_image_id_idx on crv.episode_image (image_id);
comment on table crv.episode_image is 'Images of an episode (artwork); one active primary per episode.';

-- Images of one episode as JSON, primary first (null when none).
create or replace function crv.episode_images_json(p_episode_id bigint)
returns jsonb
language sql
stable
as $$
    select jsonb_agg(jsonb_build_object(
               'image_id', i.image_id, 'file_name', i.file_name, 'mime_type', i.mime_type,
               'width', i.width, 'height', i.height, 'caption', i.caption, 'credit', i.credit,
               'rights', r.code, 'may_publish', r.may_publish,
               'is_primary', ei.is_primary, 'sort_order', ei.sort_order)
           order by ei.is_primary desc, ei.sort_order nulls last, i.created_at)
      from crv.episode_image ei
      join crv.image i on i.image_id = ei.image_id and i.is_active
      join crv.image_rights r on r.rights_id = i.rights_id
     where ei.episode_id = p_episode_id and ei.is_active;
$$;
alter function crv.episode_images_json(bigint) owner to crv_owner;
comment on function crv.episode_images_json(bigint) is 'An episode''s active images as JSON, primary first; null when it has none.';

-- ---------------------------------------------------------------------------
-- Episode records gain "images"
-- ---------------------------------------------------------------------------
create or replace function api.episode_detail(p_episode_id bigint)
returns jsonb
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select crv.episode_detail(p_episode_id) || jsonb_build_object('images', crv.episode_images_json(p_episode_id));
$$;

create or replace function api.show_episode_details(p_slug text, p_limit integer default 200, p_offset integer default 0)
returns table (episode_id bigint, detail jsonb, total bigint)
language plpgsql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare v_show bigint;
begin
    select s.show_id into v_show from crv.show s where s.slug = p_slug and s.is_active;
    if v_show is null then
        raise exception 'Show "%" not found', p_slug using errcode = 'CV404';
    end if;
    return query
    select e.episode_id,
           crv.episode_detail(e.episode_id) || jsonb_build_object('images', crv.episode_images_json(e.episode_id)),
           count(*) over ()
      from crv.episode e
     where e.show_id = v_show and e.is_active
     order by e.episode_number nulls last, e.released nulls last, e.episode_id
     limit least(greatest(p_limit, 1), 500) offset greatest(p_offset, 0);
end
$$;

-- ---------------------------------------------------------------------------
-- What the API needs to file an upload
-- ---------------------------------------------------------------------------
create or replace function api.episode_ref(p_episode_id bigint)
returns table (episode_id bigint, episode_number integer, title text, show_slug text, genre_slug text)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select e.episode_id, e.episode_number, e.title, s.slug,
           (select nullif(crv.slugify(g.genre_name), '')
              from crv.show_genre sg join crv.genre g on g.genre_id = sg.genre_id and g.is_active
             where sg.show_id = s.show_id and sg.is_active order by g.genre_name limit 1)
      from crv.episode e
      join crv.show s on s.show_id = e.show_id and s.is_active
     where e.episode_id = p_episode_id and e.is_active;
$$;
alter function api.episode_ref(bigint) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- api.add_episode_image
-- ---------------------------------------------------------------------------
create or replace function api.add_episode_image(
    p_episode_id   bigint,
    p_image_id     uuid,
    p_file_name    text,
    p_mime_type    text,
    p_width        integer,
    p_height       integer,
    p_file_bytes   bigint,
    p_sha256       text,
    p_make_primary boolean default false,
    p_caption      text    default null,
    p_credit       text    default null,
    p_rights       text    default 'original',
    p_notes        text    default null)
returns table (image_id uuid, is_primary boolean, sort_order smallint)
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    v_rights  smallint;
    v_primary boolean;
    v_order   smallint;
begin
    perform crv.require_user();

    if not exists (select 1 from crv.episode e where e.episode_id = p_episode_id and e.is_active) then
        raise exception 'Episode % not found', p_episode_id using errcode = 'CV404';
    end if;
    select r.rights_id into v_rights from crv.image_rights r where r.code = p_rights and r.is_active;
    if v_rights is null then
        raise exception 'unknown image rights code "%"', p_rights using errcode = 'CV400';
    end if;
    if exists (select 1 from crv.image i where i.checksum_sha256 = lower(p_sha256)) then
        raise exception 'this image is already stored (checksum %)', lower(p_sha256) using errcode = 'CV409';
    end if;

    insert into crv.image (image_id, file_name, mime_type, width, height, file_bytes, checksum_sha256,
                           caption, credit, rights_id, notes, owner_episode_id)
    values (p_image_id, p_file_name, p_mime_type, p_width, p_height, p_file_bytes, lower(p_sha256),
            nullif(btrim(p_caption), ''), nullif(btrim(p_credit), ''), v_rights, nullif(btrim(p_notes), ''), p_episode_id);

    v_primary := coalesce(p_make_primary, false)
                 or not exists (select 1 from crv.episode_image ei
                                 where ei.episode_id = p_episode_id and ei.is_primary and ei.is_active);
    if v_primary then
        update crv.episode_image ei set is_primary = false
         where ei.episode_id = p_episode_id and ei.is_primary and ei.is_active;
        update crv.episode_image ei set sort_order = coalesce(ei.sort_order, 1) + 1
         where ei.episode_id = p_episode_id and ei.is_active;
        v_order := 1;
    else
        select coalesce(max(ei.sort_order), 0) + 1 into v_order
          from crv.episode_image ei where ei.episode_id = p_episode_id and ei.is_active;
    end if;

    insert into crv.episode_image (episode_id, image_id, is_primary, sort_order)
    values (p_episode_id, p_image_id, v_primary, v_order);

    perform crv.queue_rebuild('episode', p_episode_id::text, 'image added');
    return query select p_image_id, v_primary, v_order;
end
$$;
alter function api.add_episode_image(bigint, uuid, text, text, integer, integer, bigint, text, boolean, text, text, text, text)
    owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Comments and grants
-- ---------------------------------------------------------------------------
comment on function api.episode_detail(bigint) is
  'Full episode record as JSON, with its images (primary first). Wraps crv.episode_detail.';
comment on function api.show_episode_details(text, integer, integer) is
  'Full episode records (with images) of one show by number, paged (max 500), with the total. CV404 for an unknown show.';
comment on function api.episode_ref(bigint) is
  'An active episode''s number, title, show slug and genre slug (for filing uploaded images).';
comment on function api.add_episode_image(bigint, uuid, text, text, integer, integer, bigint, text, boolean, text, text, text, text) is
  'Stores an image and links it to an episode; first image or make_primary becomes primary; queues the episode page. CV404 unknown episode, CV409 duplicate, CV400 bad rights. Requires a user.';

revoke all on function crv.episode_images_json(bigint) from public;
revoke all on function api.episode_ref(bigint) from public;
revoke all on function api.add_episode_image(bigint, uuid, text, text, integer, integer, bigint, text, boolean, text, text, text, text) from public;
grant execute on function api.episode_ref(bigint) to crv_app, crv_owner;
grant execute on function api.add_episode_image(bigint, uuid, text, text, integer, integer, bigint, text, boolean, text, text, text, text) to crv_app, crv_owner;

commit;
