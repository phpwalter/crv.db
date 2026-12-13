-- V0001__person_portraits.sql
--
-- Portrait intake: everything crv.assets/tools/portraits.py needs, written in
-- the same style as the existing api.* functions (SECURITY DEFINER, fixed
-- search_path, crv.require_user() before any write, owned by crv_owner,
-- EXECUTE granted to crv_app and crv_owner).
--
--   crv.rebuild_queue          pages to rebuild after data changes (read by crv.gen)
--   crv.queue_rebuild()        internal: add a pending rebuild once
--   api.match_person()         exact match of a name on primary name, alias or merged name
--   api.find_image_by_checksum() is this exact image already stored?
--   api.add_person()           create a person from name parts (folder_name set by trigger)
--   api.add_person_portrait()  add an image + person_image link, keep one primary, queue rebuild
--
-- Safe to run more than once.

begin;

-- ---------------------------------------------------------------------------
-- Rebuild queue
-- ---------------------------------------------------------------------------
create table if not exists crv.rebuild_queue (
    queue_id      bigint generated always as identity primary key,
    entity        text not null check (entity in ('person', 'show', 'episode', 'genre', 'character', 'home')),
    entity_id     text not null,
    reason        text,
    processed_at  timestamptz,
    is_active     boolean not null default true,
    created_at    timestamptz not null default now(),
    created_by    integer not null default crv.current_user_id() references crv.app_user (user_id),
    modified_at   timestamptz not null default now(),
    modified_by   integer not null default crv.current_user_id() references crv.app_user (user_id)
);
alter table crv.rebuild_queue owner to crv_owner;

create index if not exists rebuild_queue_pending
    on crv.rebuild_queue (entity, entity_id) where processed_at is null and is_active;

create or replace trigger audit_stamp before insert or update on crv.rebuild_queue
    for each row execute function crv.audit_stamp();
create or replace trigger no_delete before delete on crv.rebuild_queue
    for each statement execute function crv.block_delete();
create or replace trigger no_truncate before truncate on crv.rebuild_queue
    for each statement execute function crv.block_delete();

-- Internal: queue a page once (no duplicate pending rows).
create or replace function crv.queue_rebuild(p_entity text, p_entity_id text, p_reason text)
returns void
language sql
as $$
    insert into crv.rebuild_queue (entity, entity_id, reason)
    select p_entity, p_entity_id, p_reason
     where not exists (select 1 from crv.rebuild_queue q
                        where q.entity = p_entity and q.entity_id = p_entity_id
                          and q.processed_at is null and q.is_active);
$$;
alter function crv.queue_rebuild(text, text, text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- api.match_person: exact matches only (fuzzy suggestions: api.find_person)
-- ---------------------------------------------------------------------------
create or replace function api.match_person(p_name text)
returns table (person_id bigint, full_name text, folder_name text, matched_on text)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    with k as (select crv.name_key(p_name) as key),
    hits as (
        select p.person_id, 'primary name'::text as matched_on, 1 as rank
          from crv.person p, k
         where p.is_active and p.name_key = k.key
        union all
        select a.person_id, 'alias (' || t.type_name || ')', 2
          from crv.person_alias a
          join crv.person_alias_type t on t.alias_type_id = a.alias_type_id, k
         where a.is_active and a.name_key = k.key
        union all
        select m.into_person_id, 'merged name', 3
          from crv.person_merge m, k
         where m.is_active and crv.name_key(m.merged_name) = k.key
    )
    select distinct on (p.person_id) p.person_id, p.full_name, p.folder_name, h.matched_on
      from hits h
      join crv.person p on p.person_id = h.person_id
     where p.is_active and (select key from k) <> ''
     order by p.person_id, h.rank;
$$;
alter function api.match_person(text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- api.find_image_by_checksum: duplicate check before any file is written
-- ---------------------------------------------------------------------------
create or replace function api.find_image_by_checksum(p_sha256 text)
returns table (image_id uuid, file_name text, owner_person_id bigint, owner_name text, is_active boolean)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select i.image_id, i.file_name, i.owner_person_id, p.full_name, i.is_active
      from crv.image i
      left join crv.person p on p.person_id = i.owner_person_id
     where i.checksum_sha256 = lower(p_sha256);
$$;
alter function api.find_image_by_checksum(text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- api.add_person: new person from name parts
-- ---------------------------------------------------------------------------
create or replace function api.add_person(
    p_given_name  text,
    p_middle_name text,
    p_family_name text,
    p_suffix      text,
    p_notes       text default null)
returns table (person_id bigint, full_name text, folder_name text)
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    v_given  text := nullif(btrim(p_given_name), '');
    v_middle text := nullif(btrim(p_middle_name), '');
    v_family text := nullif(btrim(p_family_name), '');
    v_suffix text := nullif(btrim(p_suffix), '');
    v_id     bigint;
begin
    perform crv.require_user();
    if v_given is null or v_family is null then
        raise exception 'a new person needs at least a given name and a family name';
    end if;
    insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
    values (concat_ws(' ', v_given, v_middle, v_family, v_suffix), v_given, v_middle, v_family, v_suffix,
            nullif(btrim(p_notes), ''))
    returning crv.person.person_id into v_id;           -- folder_name, sort_name: person_fill trigger

    perform crv.queue_rebuild('person', v_id::text, 'person added');
    return query select p.person_id, p.full_name, p.folder_name from crv.person p where p.person_id = v_id;
end
$$;
alter function api.add_person(text, text, text, text, text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- api.add_person_portrait: image record + link; one primary per person
-- ---------------------------------------------------------------------------
create or replace function api.add_person_portrait(
    p_person_id        bigint,
    p_image_id         uuid,
    p_file_name        text,              -- thumb_file_name is generated from it: <id>.thumb.<ext>
    p_mime_type        text,
    p_width            integer,
    p_height           integer,
    p_file_bytes       bigint,
    p_sha256           text,
    p_make_primary     boolean  default false,
    p_taken_year       smallint default null,
    p_taken_year_circa boolean  default false,
    p_rights           text     default 'public_domain',
    p_notes            text     default null)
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

    if not exists (select 1 from crv.person p where p.person_id = p_person_id and p.is_active) then
        raise exception 'person % not found or inactive', p_person_id;
    end if;
    select r.rights_id into v_rights from crv.image_rights r where r.code = p_rights and r.is_active;
    if v_rights is null then raise exception 'unknown image rights code %', p_rights; end if;
    if exists (select 1 from crv.image i where i.checksum_sha256 = lower(p_sha256)) then
        raise exception 'this image is already stored (checksum %)', lower(p_sha256);
    end if;

    insert into crv.image (image_id, file_name, mime_type, width, height, file_bytes,
                           checksum_sha256, taken_year, taken_year_circa, rights_id, notes, owner_person_id)
    values (p_image_id, p_file_name, p_mime_type, p_width, p_height, p_file_bytes,
            lower(p_sha256), p_taken_year, coalesce(p_taken_year_circa, false), v_rights,
            nullif(btrim(p_notes), ''), p_person_id);

    -- Primary if asked for, or if the person has no active primary yet.
    v_primary := coalesce(p_make_primary, false)
                 or not exists (select 1 from crv.person_image pi
                                 where pi.person_id = p_person_id and pi.is_primary and pi.is_active);

    if v_primary then
        -- Demote the current primary first (one active primary per person), then
        -- move everyone down one place so the new primary is first.
        update crv.person_image pi set is_primary = false
         where pi.person_id = p_person_id and pi.is_primary and pi.is_active;
        update crv.person_image pi set sort_order = coalesce(pi.sort_order, 1) + 1
         where pi.person_id = p_person_id and pi.is_active;
        v_order := 1;
    else
        select coalesce(max(pi.sort_order), 0) + 1 into v_order
          from crv.person_image pi where pi.person_id = p_person_id and pi.is_active;
    end if;

    insert into crv.person_image (person_id, image_id, is_primary, sort_order)
    values (p_person_id, p_image_id, v_primary, v_order);

    perform crv.queue_rebuild('person', p_person_id::text, 'portrait added');
    return query select p_image_id, v_primary, v_order;
end
$$;
alter function api.add_person_portrait(bigint, uuid, text, text, integer, integer, bigint, text,
                                       boolean, smallint, boolean, text, text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Grants (same as the existing api functions)
-- ---------------------------------------------------------------------------
revoke all on function api.match_person(text) from public;
revoke all on function api.find_image_by_checksum(text) from public;
revoke all on function api.add_person(text, text, text, text, text) from public;
revoke all on function api.add_person_portrait(bigint, uuid, text, text, integer, integer, bigint, text,
                                               boolean, smallint, boolean, text, text) from public;
grant execute on function api.match_person(text) to crv_app, crv_owner;
grant execute on function api.find_image_by_checksum(text) to crv_app, crv_owner;
grant execute on function api.add_person(text, text, text, text, text) to crv_app, crv_owner;
grant execute on function api.add_person_portrait(bigint, uuid, text, text, integer, integer, bigint, text,
                                                  boolean, smallint, boolean, text, text) to crv_app, crv_owner;

commit;
