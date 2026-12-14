-- V0007: what the site generator needs from the API
--
--   person.slug                  first-last URL name (/people/chester-morris/), unique, set once
--   api.person_detail_by_slug()  person JSON by slug; person JSON now includes "slug"
--   api.list_people()            every active person, paged, for person pages and the sitemap
--   api.show_episodes()          one show's episodes, sorted and paged (no need to load the whole show)
--   api.site_stats()             counts for the home page
--   api.rebuild_changes() / api.ack_rebuild()   the rebuild queue for incremental builds
--
-- Errors for API callers use SQLSTATE CV400/CV404. Safe to run more than once.

begin;

-- ---------------------------------------------------------------------------
-- person.slug
-- ---------------------------------------------------------------------------
alter table crv.person add column if not exists slug text;

-- Unique slug from a name: chester-morris, then chester-morris-2, -3 ...
create or replace function crv.unique_person_slug(p_name text, p_person_id bigint)
returns text
language plpgsql
stable
as $$
declare
    v_base text := coalesce(nullif(crv.slugify(p_name), ''), 'person');
    v_try  text := v_base;
    v_n    integer := 1;
begin
    while exists (select 1 from crv.person p where p.slug = v_try and p.person_id is distinct from p_person_id) loop
        v_n := v_n + 1;
        v_try := v_base || '-' || v_n;
    end loop;
    return v_try;
end
$$;
alter function crv.unique_person_slug(text, bigint) owner to crv_owner;
comment on function crv.unique_person_slug(text, bigint) is
  'URL slug for a person''s name, made unique by adding -2, -3 ... (ignoring the person''s own row).';

-- Fill existing people, oldest first, so the first of any two with the same name keeps the plain slug.
do $$
declare r record;
begin
    for r in select person_id, full_name from crv.person where slug is null order by person_id loop
        update crv.person set slug = crv.unique_person_slug(r.full_name, r.person_id) where person_id = r.person_id;
    end loop;
end
$$;

alter table crv.person alter column slug set not null;
do $$
begin
    if not exists (select 1 from pg_constraint where conname = 'person_slug_key') then
        alter table crv.person add constraint person_slug_key unique (slug);
    end if;
    if not exists (select 1 from pg_constraint where conname = 'person_slug_check') then
        alter table crv.person add constraint person_slug_check check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$');
    end if;
end
$$;
comment on column crv.person.slug is
  'URL name, first-last (/people/<slug>/). Set once when the person is added and kept if the name changes, so links stay valid.';

-- New people get a slug after person_fill has built full_name (triggers fire in name order).
create or replace function crv.person_set_slug()
returns trigger
language plpgsql
as $$
begin
    if new.slug is null then
        new.slug := crv.unique_person_slug(new.full_name, new.person_id);
    end if;
    return new;
end
$$;
alter function crv.person_set_slug() owner to crv_owner;
comment on function crv.person_set_slug() is
  'Trigger on person: gives a new person a unique first-last slug (after person_fill sets full_name).';
drop trigger if exists person_slug on crv.person;
create trigger person_slug before insert on crv.person for each row execute function crv.person_set_slug();

-- ---------------------------------------------------------------------------
-- People
-- ---------------------------------------------------------------------------
create or replace function api.person_detail_by_id(p_person_id bigint)
returns jsonb
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select crv.person_detail_by_id(p_person_id)
           || jsonb_build_object('slug', (select p.slug from crv.person p where p.person_id = p_person_id));
$$;

create or replace function api.person_detail_by_slug(p_slug text)
returns jsonb
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select api.person_detail_by_id((select p.person_id from crv.person p where p.slug = p_slug and p.is_active));
$$;
alter function api.person_detail_by_slug(text) owner to crv_owner;

create or replace function api.list_people(p_limit integer default 100, p_offset integer default 0)
returns table (person_id bigint, slug text, full_name text, sort_name text, folder_name text,
               born date, born_precision text, died date, died_precision text,
               portrait_file text, credits bigint, modified_at timestamptz, total bigint)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select p.person_id, p.slug, p.full_name, p.sort_name, p.folder_name,
           p.born, p.born_precision, p.died, p.died_precision,
           (select i.file_name from crv.person_image pi join crv.image i on i.image_id = pi.image_id
             where pi.person_id = p.person_id and pi.is_primary and pi.is_active and i.is_active limit 1),
           (select count(*) from crv.episode_credit c where c.person_id = p.person_id and c.is_active)
         + (select count(*) from crv.show_credit c where c.person_id = p.person_id and c.is_active),
           p.modified_at,
           count(*) over ()
      from crv.person p
     where p.is_active
     order by p.sort_name, p.person_id
     limit least(greatest(p_limit, 1), 1000) offset greatest(p_offset, 0);
$$;
alter function api.list_people(integer, integer) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Episodes of one show
-- ---------------------------------------------------------------------------
create or replace function api.show_episodes(p_slug text, p_sort text default 'number', p_desc boolean default false,
                                             p_limit integer default 100, p_offset integer default 0)
returns table (episode_id bigint, episode_number integer, number_status text, title text, sort_title text,
               released date, released_precision text, released_display text, kind text,
               arc_title text, arc_part integer, remake_of_episode_id bigint, runtime_minutes integer,
               survives boolean, recordings bigint, on_hand bigint, recording_status text, total bigint)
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
    if p_sort not in ('number', 'title', 'released') then
        raise exception 'sort must be number, title or released' using errcode = 'CV400';
    end if;

    return query
    select v.episode_id, v.episode_number, v.number_status, v.title, v.sort_title,
           v.released, v.released_precision, v.released_display, v.kind_name,
           v.arc_title, v.arc_part::integer, v.remake_of_episode_id, v.runtime_minutes::integer,
           v.survives, v.recordings::bigint, v.on_hand::bigint, v.recording_status,
           count(*) over ()
      from crv.episode_list_v v
     where v.show_id = v_show
     order by
           case when p_sort = 'number'   and not p_desc then v.episode_number end asc nulls last,
           case when p_sort = 'number'   and p_desc     then v.episode_number end desc nulls last,
           case when p_sort = 'title'    and not p_desc then v.sort_title end asc nulls last,
           case when p_sort = 'title'    and p_desc     then v.sort_title end desc nulls last,
           case when p_sort = 'released' and not p_desc then v.released end asc nulls last,
           case when p_sort = 'released' and p_desc     then v.released end desc nulls last,
           v.episode_number nulls last, v.episode_id
     limit least(greatest(p_limit, 1), 1000) offset greatest(p_offset, 0);
end
$$;
alter function api.show_episodes(text, text, boolean, integer, integer) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Home-page counts
-- ---------------------------------------------------------------------------
create or replace function api.site_stats()
returns table (shows bigint, genres bigint, episodes bigint, episodes_surviving bigint, episodes_on_hand bigint,
               recordings bigint, recordings_on_hand bigint, people bigint, people_with_portraits bigint,
               characters bigint)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select
        (select count(*) from crv.show where is_active),
        (select count(distinct sg.genre_id) from crv.show_genre sg join crv.show s on s.show_id = sg.show_id
          where sg.is_active and s.is_active),
        (select count(*) from crv.episode_list_v),
        (select count(*) from crv.episode_list_v where survives),
        (select count(*) from crv.episode_list_v where on_hand > 0),
        (select count(*) from crv.recording where is_active),
        (select count(*) from crv.recording where is_active and is_on_hand),
        (select count(*) from crv.person where is_active),
        (select count(distinct pi.person_id) from crv.person_image pi join crv.person p on p.person_id = pi.person_id
          where pi.is_active and p.is_active),
        (select count(*) from crv.show_character where is_active);
$$;
alter function api.site_stats() owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Rebuild queue
-- ---------------------------------------------------------------------------
create or replace function api.rebuild_changes(p_limit integer default 500)
returns table (queue_id bigint, entity text, entity_id text, reason text, queued_at timestamptz)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select q.queue_id, q.entity, q.entity_id, q.reason, q.created_at
      from crv.rebuild_queue q
     where q.is_active and q.processed_at is null
     order by q.queue_id
     limit least(greatest(p_limit, 1), 5000);
$$;
alter function api.rebuild_changes(integer) owner to crv_owner;

create or replace function api.ack_rebuild(p_queue_ids bigint[])
returns integer
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare v_n integer;
begin
    if p_queue_ids is null or cardinality(p_queue_ids) = 0 then
        raise exception 'give the queue_ids that were rebuilt' using errcode = 'CV400';
    end if;
    perform crv.act_as_api_user();
    update crv.rebuild_queue q set processed_at = now()
     where q.queue_id = any (p_queue_ids) and q.processed_at is null and q.is_active;
    get diagnostics v_n = row_count;
    return v_n;
end
$$;
alter function api.ack_rebuild(bigint[]) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Comments and grants
-- ---------------------------------------------------------------------------
comment on function api.person_detail_by_id(bigint) is
  'Full person record as JSON by person_id, including its URL slug. Wraps crv.person_detail_by_id.';
comment on function api.person_detail_by_slug(text) is
  'Full person record as JSON by exact slug (null if none).';
comment on function api.list_people(integer, integer) is
  'Active people by sort name, paged (max 1000): slug, names, dates, primary portrait file, credit count, last change, total.';
comment on function api.show_episodes(text, text, boolean, integer, integer) is
  'One show''s active episodes sorted by number, title or released (asc/desc), paged (max 1000), with recording status and total. CV404 for an unknown show.';
comment on function api.site_stats() is
  'Home-page counts: shows, genres in use, episodes (surviving, on hand), recordings, people (with portraits), characters.';
comment on function api.rebuild_changes(integer) is
  'Pages waiting to be rebuilt (oldest first): entity, id, reason, when queued.';
comment on function api.ack_rebuild(bigint[]) is
  'Marks rebuild-queue entries as processed; returns how many changed. Recorded as the api user.';

revoke all on function api.person_detail_by_slug(text) from public;
revoke all on function api.list_people(integer, integer) from public;
revoke all on function api.show_episodes(text, text, boolean, integer, integer) from public;
revoke all on function api.site_stats() from public;
revoke all on function api.rebuild_changes(integer) from public;
revoke all on function api.ack_rebuild(bigint[]) from public;
revoke all on function crv.unique_person_slug(text, bigint) from public;

grant execute on function api.person_detail_by_slug(text) to crv_app, crv_owner;
grant execute on function api.list_people(integer, integer) to crv_app, crv_owner;
grant execute on function api.show_episodes(text, text, boolean, integer, integer) to crv_app, crv_owner;
grant execute on function api.site_stats() to crv_app, crv_owner;
grant execute on function api.rebuild_changes(integer) to crv_app, crv_owner;
grant execute on function api.ack_rebuild(bigint[]) to crv_app, crv_owner;

commit;
