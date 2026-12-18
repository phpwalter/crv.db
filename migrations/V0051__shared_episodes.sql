-- V0051: a show can present an episode that belongs to another show; episodes can name their other productions
--
-- Walter (2026-12-18): "The War of the Worlds" is its own single-episode show in Science Fiction, and that
-- episode is also The Mercury Theatre on the Air #17. One episode record, shown under both shows:
--   crv.show_episode_share   the show, the shared episode, and its number on that show
--   crv.show_episode_v       every (show, episode) pair: a show's own episodes plus the ones it shares
--   crv.show_episode_list_v  episode_list_v for those pairs (the shared show's title and number)
-- The show's episode list, episode pages, cast and crew, completeness and person pages all read these,
-- so the broadcast is listed under both shows everywhere. Shared episode pages carry 'home' (the owning
-- show and number) so the generator can point back to it.
--
-- crv.episode_production links productions of one script on different shows (remake_of covers the same
-- show only); episode_detail returns them as 'other_productions'. First link: Lux Radio Theatre's 1955
-- "War of the Worlds" is a later production of Mercury Theatre #17.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create table if not exists crv.show_episode_share (
    share_id        bigint generated always as identity primary key,
    show_id         bigint not null references crv.show (show_id),
    episode_id      bigint not null references crv.episode (episode_id),
    episode_number  integer check (episode_number > 0),
    notes           text,
    is_active       boolean not null default true,
    created_at      timestamptz not null default now(),
    created_by      integer not null default crv.current_user_id() references crv.app_user (user_id),
    modified_at     timestamptz not null default now(),
    modified_by     integer not null default crv.current_user_id() references crv.app_user (user_id),
    unique (show_id, episode_id),
    unique (show_id, episode_number)
);
alter table crv.show_episode_share owner to crv_owner;
comment on table crv.show_episode_share is 'An episode that belongs to another show but is also presented under this one (The War of the Worlds = Mercury Theatre #17).';

create or replace function crv.show_episode_share_check() returns trigger language plpgsql as $$
begin
    if exists (select 1 from crv.episode e where e.episode_id = new.episode_id and e.show_id = new.show_id) then
        raise exception 'episode % already belongs to show %', new.episode_id, new.show_id;
    end if;
    if new.episode_number is not null and exists (select 1 from crv.episode e where e.show_id = new.show_id and e.episode_number = new.episode_number and e.is_active) then
        raise exception 'show % already has an episode numbered %', new.show_id, new.episode_number;
    end if;
    new.modified_at := now();
    return new;
end $$;
drop trigger if exists show_episode_share_check on crv.show_episode_share;
create trigger show_episode_share_check before insert or update on crv.show_episode_share
    for each row execute function crv.show_episode_share_check();

create table if not exists crv.episode_production (
    production_id        bigint generated always as identity primary key,
    episode_id           bigint not null references crv.episode (episode_id),
    original_episode_id  bigint not null references crv.episode (episode_id),
    notes                text,
    is_active            boolean not null default true,
    created_at           timestamptz not null default now(),
    created_by           integer not null default crv.current_user_id() references crv.app_user (user_id),
    unique (episode_id, original_episode_id),
    check (episode_id <> original_episode_id)
);
alter table crv.episode_production owner to crv_owner;
comment on table crv.episode_production is 'A later production (episode_id) of the script first produced as original_episode_id, on another show.';

create or replace view crv.show_episode_v as
select e.show_id, e.episode_id, e.episode_number, e.title, e.released, e.released_precision,
       null::bigint as home_show_id, null::integer as home_number
  from crv.episode e join crv.show s on s.show_id = e.show_id and s.is_active
 where e.is_active
union all
select x.show_id, e.episode_id, x.episode_number, e.title, e.released, e.released_precision,
       e.show_id, e.episode_number
  from crv.show_episode_share x
  join crv.episode e on e.episode_id = x.episode_id and e.is_active
  join crv.show s on s.show_id = x.show_id and s.is_active
  join crv.show h on h.show_id = e.show_id and h.is_active
 where x.is_active;
alter view crv.show_episode_v owner to crv_owner;
alter function crv.show_episode_share_check() owner to crv_owner;
comment on view crv.show_episode_v is 'Every (show, episode) pair: own episodes, plus shared ones with their number on the sharing show.';

create or replace view crv.show_episode_list_v as
select v.* from crv.episode_list_v v
union all
select v.episode_id, x.show_id, s.title, x.episode_number, 'confirmed'::text, v.title, v.sort_title, v.released, v.released_precision,
       v.released_display, v.kind_name, null::text, null::smallint, null::bigint, v.runtime_minutes, v.survives,
       v.recordings, v.on_hand, v.recording_status
  from crv.show_episode_share x
  join crv.episode_list_v v on v.episode_id = x.episode_id
  join crv.show s on s.show_id = x.show_id and s.is_active
 where x.is_active;
alter view crv.show_episode_list_v owner to crv_owner;

create or replace view crv.show_completeness_v as
 select s.show_id, s.title, s.episodes_produced,
    count(e.episode_id) as episodes_logged,
    count(e.episode_id) filter (where e.survives) as episodes_surviving,
    count(e.episode_id) filter (where e.survives is null) as survival_unknown,
    round(100.0 * count(e.episode_id)::numeric / nullif(s.episodes_produced, 0)::numeric, 1) as pct_logged,
    round(100.0 * (count(e.episode_id) filter (where e.survives))::numeric / nullif(s.episodes_produced, 0)::numeric, 1) as pct_surviving,
    count(e.episode_id) filter (where exists (select 1 from crv.recording r where r.episode_id = e.episode_id and r.is_active and r.is_on_hand)) as episodes_on_hand,
    count(e.episode_id) filter (where e.survives is false) as episodes_lost
   from crv.show s
   left join crv.show_episode_v x on x.show_id = s.show_id
   left join crv.episode e on e.episode_id = x.episode_id
  where s.is_active
  group by s.show_id;

CREATE OR REPLACE FUNCTION api.show_episodes(p_slug text, p_sort text DEFAULT 'number'::text, p_desc boolean DEFAULT false, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0)
 RETURNS TABLE(episode_id bigint, episode_number integer, number_status text, title text, sort_title text, released date, released_precision text, released_display text, kind text, arc_title text, arc_part integer, remake_of_episode_id bigint, runtime_minutes integer, survives boolean, recordings bigint, on_hand boolean, recording_status text, total bigint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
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
           v.survives, v.recordings, v.on_hand, v.recording_status,
           count(*) over ()
      from crv.show_episode_list_v v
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
$function$;

CREATE OR REPLACE FUNCTION api.show_episode_details(p_slug text, p_limit integer DEFAULT 200, p_offset integer DEFAULT 0)
 RETURNS TABLE(episode_id bigint, detail jsonb, total bigint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
declare v_show bigint;
begin
    select s.show_id into v_show from crv.show s where s.slug = p_slug and s.is_active;
    if v_show is null then
        raise exception 'Show "%" not found', p_slug using errcode = 'CV404';
    end if;
    return query
    select x.episode_id,
           case when x.home_show_id is null
                then crv.episode_detail(x.episode_id) || jsonb_build_object('images', crv.episode_images_json(x.episode_id))
                else crv.episode_detail(x.episode_id) || jsonb_build_object('images', crv.episode_images_json(x.episode_id))
                     || jsonb_build_object('show', jsonb_build_object('show_id', s.show_id, 'title', s.title, 'slug', s.slug),
                                           'episode_number', x.episode_number,
                                           'home', jsonb_build_object('show_id', h.show_id, 'title', h.title, 'slug', h.slug,
                                                                      'episode_number', x.home_number))
           end,
           count(*) over ()
      from crv.show_episode_v x
      join crv.show s on s.show_id = x.show_id
      left join crv.show h on h.show_id = x.home_show_id
     where x.show_id = v_show
     order by x.episode_number nulls last, x.released nulls last, x.episode_id
     limit least(greatest(p_limit, 1), 500) offset greatest(p_offset, 0);
end
$function$;

CREATE OR REPLACE FUNCTION api.show_people(p_slug text)
 RETURNS TABLE(person_id bigint, slug text, full_name text, sort_name text, folder_name text, role_code text, role_name text, is_performer boolean, episodes bigint, first_year integer, last_year integer, show_credit boolean, characters text[], portrait_file text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
declare v_show bigint;
begin
    select s.show_id into v_show from crv.show s where s.slug = p_slug and s.is_active;
    if v_show is null then
        raise exception 'Show "%" not found', p_slug using errcode = 'CV404';
    end if;

    return query
    with ep as (
        select c.person_id, c.role_id,
               count(distinct c.episode_id) as episodes,
               min(extract(year from e.released))::integer as first_year,
               max(extract(year from e.released))::integer as last_year
          from crv.episode_credit c
          join crv.show_episode_v e on e.episode_id = c.episode_id and e.show_id = v_show
         where c.is_active
         group by c.person_id, c.role_id
    ), sc as (
        select distinct c.person_id, c.role_id
          from crv.show_credit c
         where c.show_id = v_show and c.is_active
    ), who as (
        select coalesce(ep.person_id, sc.person_id) as person_id, coalesce(ep.role_id, sc.role_id) as role_id,
               coalesce(ep.episodes, 0) as episodes, ep.first_year, ep.last_year, sc.person_id is not null as show_credit
          from ep full join sc on sc.person_id = ep.person_id and sc.role_id = ep.role_id
    ), played as (
        select c.person_id, c.role_id,
               array_agg(distinct coalesce(ch.character_name, ec.name_used)
                         order by coalesce(ch.character_name, ec.name_used)) as characters
          from crv.credit_character cc
          join crv.episode_credit c on c.credit_id = cc.credit_id and c.is_active
          join crv.show_episode_v e on e.episode_id = c.episode_id and e.show_id = v_show
          join crv.episode_character ec on ec.episode_character_id = cc.episode_character_id and ec.is_active
          left join crv.show_character ch on ch.character_id = ec.character_id
         where cc.is_active and coalesce(ch.character_name, ec.name_used) is not null
         group by c.person_id, c.role_id
    )
    select p.person_id, p.slug, p.full_name, p.sort_name, p.folder_name,
           r.code, r.role_name, r.is_performer,
           w.episodes, w.first_year, w.last_year, w.show_credit,
           pl.characters,
           (select i.file_name from crv.person_image pi join crv.image i on i.image_id = pi.image_id
             where pi.person_id = p.person_id and pi.is_primary and pi.is_active and i.is_active limit 1)
      from who w
      join crv.person p on p.person_id = w.person_id and p.is_active
      join crv.credit_role r on r.role_id = w.role_id
      left join played pl on pl.person_id = w.person_id and pl.role_id = w.role_id
     order by r.is_performer desc, w.show_credit desc, w.episodes desc, p.sort_name;
end
$function$;

CREATE OR REPLACE FUNCTION crv.person_detail_by_id(p_person_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
select jsonb_build_object(
  'person_id', p.person_id, 'slug', p.slug, 'folder_name', p.folder_name,
  'full_name', p.full_name, 'sort_name', p.sort_name,
  'given_name', p.given_name, 'middle_name', p.middle_name, 'family_name', p.family_name, 'suffix', p.suffix,
  'born', p.born, 'born_precision', p.born_precision, 'died', p.died, 'died_precision', p.died_precision, 'bio', p.bio,
  'aliases', (select jsonb_agg(jsonb_build_object('name', a.alias_name, 'type', t.type_name) order by a.alias_name)
                from crv.person_alias a join crv.person_alias_type t on t.alias_type_id = a.alias_type_id
               where a.person_id = p.person_id and a.is_active and t.is_displayed),
  'links', (select jsonb_agg(jsonb_build_object('source', l.source, 'id', l.external_id, 'url', l.url) order by l.source)
              from crv.person_identifier_link_v l where l.person_id = p.person_id),
  'portrait', (select jsonb_build_object('image_path', v.image_path, 'thumb_path', v.thumb_path, 'credit', v.credit,
                                         'may_publish', v.may_publish,
                                         'file_name', i.file_name, 'taken_year', v.taken_year,
                                         'taken_year_circa', v.taken_year_circa, 'rights', v.rights_name)
                 from crv.person_portrait_v v join crv.image i on i.image_id = v.image_id
                where v.person_id = p.person_id),
  'credit_summary', (select jsonb_object_agg(z.role_name, z.n)
                       from (select r.role_name, count(*) as n
                               from crv.episode_credit c
                               join crv.credit_role r on r.role_id = c.role_id
                               join crv.episode e on e.episode_id = c.episode_id
                              where c.person_id = p.person_id and c.is_active and e.is_active
                              group by r.role_name) z),
  'show_credits', (select jsonb_agg(jsonb_build_object('show_id', s.show_id, 'show', s.title, 'show_slug', s.slug,
                                                       'role', r.role_name, 'role_code', r.code, 'is_performer', r.is_performer,
                                                       'start', c.start_date, 'end', c.end_date)
                                    order by s.sort_title, r.role_id)
                     from crv.show_credit c
                     join crv.show s on s.show_id = c.show_id
                     join crv.credit_role r on r.role_id = c.role_id
                    where c.person_id = p.person_id and c.is_active and s.is_active),
  'episode_credits', (select jsonb_agg(q.x order by q.sort_show, q.released nulls last, q.num nulls last)
                        from (select s.sort_title as sort_show, e.released, e.episode_number as num,
                                     jsonb_build_object('episode_id', e.episode_id, 'show', s.title, 'show_slug', s.slug,
                                                        'number', e.episode_number,
                                                        'title', e.title, 'released', e.released,
                                                        'released_precision', e.released_precision,
                                                        'role', r.role_name, 'role_code', r.code, 'is_performer', r.is_performer,
                                                        'credited_as', al.alias_name,
                                                        'characters', (select jsonb_agg(ech.name_used)
                                                                         from crv.credit_character cc
                                                                         join crv.episode_character ech on ech.episode_character_id = cc.episode_character_id and ech.is_active
                                                                        where cc.credit_id = c.credit_id and cc.is_active)) as x
                                from crv.episode_credit c
                                join crv.show_episode_v e on e.episode_id = c.episode_id
                                join crv.show s on s.show_id = e.show_id
                                join crv.credit_role r on r.role_id = c.role_id
                                left join crv.person_alias al on al.alias_id = c.credited_alias_id
                               where c.person_id = p.person_id and c.is_active) q),
  'source_works', (select jsonb_agg(jsonb_build_object('source_work_id', w.source_work_id, 'title', w.title, 'type', w.work_type,
                                                       'year', w.published_year, 'role', r.role_name)
                                    order by w.published_year nulls last, w.sort_title)
                     from crv.source_work_credit c
                     join crv.source_work w on w.source_work_id = c.source_work_id
                     join crv.credit_role r on r.role_id = c.role_id
                    where c.person_id = p.person_id and c.is_active and w.is_active),
  'sources', crv.citations_for('person', p.person_id::text))
from crv.person p
where p.person_id = coalesce((select pm.into_person_id from crv.person_merge pm where pm.merged_person_id = p_person_id and pm.is_active), p_person_id) and p.is_active
$function$;

CREATE OR REPLACE FUNCTION crv.show_detail_by_id(p_show_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
select jsonb_build_object(
  'show_id', s.show_id, 'title', s.title, 'sort_title', s.sort_title, 'slug', s.slug,
  'format', f.format_name, 'country', s.country_code, 'language', s.language_code,
  'first_aired', s.first_aired, 'first_aired_precision', s.first_aired_precision,
  'last_aired', s.last_aired, 'last_aired_precision', s.last_aired_precision,
  'summary', s.summary,
  'description', s.description, 'notes', s.notes,
  'alternate_titles', (select jsonb_agg(jsonb_build_object('title', t.title, 'type', tt.type_name, 'used_from', t.used_from, 'used_until', t.used_until)
                                        order by t.used_from nulls last, t.title)
                         from crv.show_title t join crv.show_title_type tt on tt.title_type_id = t.title_type_id
                        where t.show_id = s.show_id and t.is_active and tt.is_displayed),
  'genres', (select jsonb_agg(g.genre_name order by g.genre_name)
               from crv.show_genre sg join crv.genre g on g.genre_id = sg.genre_id
              where sg.show_id = s.show_id and sg.is_active),
  'network_runs', (select jsonb_agg(jsonb_build_object('network', coalesce(n.network_name, 'Syndicated'),
                                                       'start', r.start_date, 'start_precision', r.start_precision,
                                                       'end', r.end_date, 'end_precision', r.end_precision,
                                                       'transmission', r.transmission_type, 'runtime_minutes', r.runtime_minutes,
                                                       'frequency', r.frequency, 'air_days', r.air_days, 'schedule_notes', r.schedule_notes)
                                    order by r.start_date nulls last)
                     from crv.show_network_run r left join crv.network n on n.network_id = r.network_id
                    where r.show_id = s.show_id and r.is_active),
  'credits', (select jsonb_agg(jsonb_build_object('role', cr.role_name, 'person_id', p.person_id, 'name', p.full_name,
                                                  'credited_as', al.alias_name, 'start', c.start_date, 'end', c.end_date)
                               order by cr.role_id, c.billing_order nulls last, p.sort_name)
                from crv.show_credit c
                join crv.credit_role cr on cr.role_id = c.role_id
                join crv.person p on p.person_id = c.person_id
                left join crv.person_alias al on al.alias_id = c.credited_alias_id
               where c.show_id = s.show_id and c.is_active and p.is_active),
  'sponsors', (select jsonb_agg(jsonb_build_object('sponsor', sp.sponsor_name, 'start', ss.start_date, 'end', ss.end_date)
                                order by ss.start_date nulls last)
                 from crv.show_sponsor ss join crv.sponsor sp on sp.sponsor_id = ss.sponsor_id
                where ss.show_id = s.show_id and ss.is_active and sp.is_active),
  'characters', (select jsonb_agg(jsonb_build_object('character_id', sc.character_id, 'name', sc.character_name, 'description', sc.description)
                                  order by sc.character_name)
                   from crv.show_character sc where sc.show_id = s.show_id and sc.is_active),
  'story_arcs', (select jsonb_agg(jsonb_build_object('arc_id', a.arc_id, 'title', a.title, 'parts_planned', a.parts_planned) order by a.title)
                   from crv.story_arc a where a.show_id = s.show_id and a.is_active),
  'logo', (select jsonb_build_object('image_path', l.image_path, 'thumb_path', l.thumb_path, 'credit', l.credit, 'may_publish', l.may_publish)
             from crv.show_logo_v l where l.show_id = s.show_id),
  'completeness', (select to_jsonb(c) - 'show_id' - 'title' from crv.show_completeness_v c where c.show_id = s.show_id),
  'episodes', (select jsonb_agg(jsonb_build_object('episode_id', v.episode_id, 'number', v.episode_number, 'title', v.title,
                                                   'released', v.released_display, 'kind', v.kind_name, 'recording_status', v.recording_status)
                                order by v.episode_number nulls last, v.released nulls last, v.sort_title)
                 from crv.show_episode_list_v v where v.show_id = s.show_id),
  'sources', crv.citations_for('show', s.show_id::text))
from crv.show s join crv.show_format f on f.format_id = s.format_id
where s.show_id = p_show_id and s.is_active
$function$;

CREATE OR REPLACE FUNCTION crv.episode_detail(p_episode_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
select jsonb_build_object(
  'episode_id', e.episode_id,
  'show', jsonb_build_object('show_id', s.show_id, 'title', s.title, 'slug', s.slug),
  'episode_number', e.episode_number, 'number_status', e.number_status,
  'title', e.title, 'synopsis', e.synopsis, 'notes', e.notes,
  'released', e.released, 'released_precision', e.released_precision,
  'kind', k.kind_name, 'runtime_minutes', e.runtime_minutes,
  'arc', case when a.arc_id is not null then jsonb_build_object('arc_id', a.arc_id, 'title', a.title, 'part', e.arc_part, 'parts_planned', a.parts_planned) end,
  'remake_of', (select jsonb_build_object('episode_id', r.episode_id, 'episode_number', r.episode_number, 'title', r.title, 'released', r.released)
                  from crv.episode r where r.episode_id = e.remake_of_episode_id and r.is_active),
  'remakes', (select jsonb_agg(jsonb_build_object('episode_id', r.episode_id, 'episode_number', r.episode_number, 'title', r.title, 'released', r.released) order by r.released)
                from crv.episode r where r.remake_of_episode_id = e.episode_id and r.is_active),
  'other_productions', (select jsonb_agg(jsonb_build_object('relation', z.relation, 'episode_id', o.episode_id, 'episode_number', o.episode_number,
                                                         'title', o.title, 'released', o.released, 'released_precision', o.released_precision,
                                                         'show', jsonb_build_object('title', os.title, 'slug', os.slug))
                                      order by o.released nulls last)
                          from (select p.original_episode_id as other, 'original' as relation from crv.episode_production p
                                 where p.episode_id = e.episode_id and p.is_active
                                union
                                select p.episode_id, 'later' from crv.episode_production p
                                 where p.original_episode_id = e.episode_id and p.is_active) z
                          join crv.episode o on o.episode_id = z.other and o.is_active
                          join crv.show os on os.show_id = o.show_id and os.is_active),
  'alternate_titles', (select jsonb_agg(jsonb_build_object('title', t.title, 'type', tt.type_name) order by t.title)
                         from crv.episode_title t join crv.episode_title_type tt on tt.title_type_id = t.title_type_id
                        where t.episode_id = e.episode_id and t.is_active and tt.is_displayed),
  'genres', (select jsonb_agg(g.genre_name order by g.genre_name)
               from crv.episode_genre eg join crv.genre g on g.genre_id = eg.genre_id
              where eg.episode_id = e.episode_id and eg.is_active),
  'crew', (select jsonb_agg(jsonb_build_object('role', r.role_name, 'person_id', p.person_id, 'name', p.full_name, 'credited_as', al.alias_name,
                                               'uncredited', c.is_uncredited, 'confirmed', c.is_confirmed)
                            order by r.role_id, c.billing_order nulls last, p.sort_name)
             from crv.episode_credit c
             join crv.credit_role r on r.role_id = c.role_id
             join crv.person p on p.person_id = c.person_id
             left join crv.person_alias al on al.alias_id = c.credited_alias_id
            where c.episode_id = e.episode_id and c.is_active and p.is_active and not r.is_performer),
  'cast', (select jsonb_agg(jsonb_build_object('role', r.role_name, 'person_id', p.person_id, 'name', p.full_name, 'credited_as', al.alias_name,
                                               'billing', c.billing_order, 'billing_type', (select cb.billing_name from crv.credit_billing cb where cb.billing_id = c.billing_id), 'uncredited', c.is_uncredited, 'confirmed', c.is_confirmed,
                                               'notes', c.notes,
                                               'characters', (select jsonb_agg(jsonb_build_object('episode_character_id', ech.episode_character_id,
                                                                     'character_id', ech.character_id, 'name', ech.name_used))
                                                                from crv.credit_character cc
                                                                join crv.episode_character ech on ech.episode_character_id = cc.episode_character_id and ech.is_active
                                                               where cc.credit_id = c.credit_id and cc.is_active))
                            order by c.billing_order nulls last, p.sort_name)
             from crv.episode_credit c
             join crv.credit_role r on r.role_id = c.role_id
             join crv.person p on p.person_id = c.person_id
             left join crv.person_alias al on al.alias_id = c.credited_alias_id
            where c.episode_id = e.episode_id and c.is_active and p.is_active and r.is_performer),
  'characters', crv.episode_characters(e.episode_id),
  'airings', (select jsonb_agg(jsonb_build_object('date', b.air_date, 'time', b.air_time, 'time_zone', b.air_time_zone, 'feed', b.feed,
                                                  'type', b.airing_type, 'network', n.network_name, 'station', st.call_sign,
                                                  'title_as_aired', b.title_as_aired, 'notes', b.notes)
                               order by b.air_date, b.air_time nulls last)
                from crv.broadcast b
                left join crv.network n on n.network_id = b.network_id
                left join crv.station st on st.station_id = b.station_id
               where b.episode_id = e.episode_id and b.is_active),
  'recording_status', (select v.recording_status from crv.episode_list_v v where v.episode_id = e.episode_id),
  'recordings', (select jsonb_agg(jsonb_build_object('recording_id', rc.recording_id, 'on_hand', rc.is_on_hand, 'location', rc.location,
                                                     'file_path', rc.file_path, 'quality', q.quality_name, 'duration_seconds', rc.duration_seconds,
                                                     'has_commercials', rc.has_commercials, 'has_news', rc.has_news)
                                  order by rc.is_on_hand desc, q.sort_order desc nulls last)
                   from crv.recording rc left join crv.recording_quality q on q.recording_quality_id = rc.recording_quality_id
                  where rc.episode_id = e.episode_id and rc.is_active),
  'adaptations', (select jsonb_agg(jsonb_build_object('source_title', v.source_title, 'work_type', v.work_type,
                                                      'published_year', v.published_year, 'relation', v.relation, 'authors', v.authors))
                    from crv.episode_adaptation_v v where v.episode_id = e.episode_id),
  'fisher_rubric', (select f.score from crv.fisher_rubric f where f.episode_id = e.episode_id and f.is_active),
  'sources', crv.citations_for('episode', e.episode_id::text))
from crv.episode e
join crv.show s on s.show_id = e.show_id
join crv.episode_kind k on k.kind_id = e.kind_id
left join crv.story_arc a on a.arc_id = e.arc_id and a.is_active
where e.episode_id = p_episode_id and e.is_active and s.is_active
$function$;

-- The War of the Worlds presents Mercury Theatre #17 as its episode 1
insert into crv.show_episode_share (show_id, episode_id, episode_number, notes)
select w.show_id, e.episode_id, 1, 'The broadcast is The Mercury Theatre on the Air #17'
  from crv.show w, crv.show m join crv.episode e on e.show_id = m.show_id and e.episode_number = 17 and e.is_active
 where w.slug = 'war-of-worlds' and m.slug = 'mercury-theatre'
   and not exists (select 1 from crv.show_episode_share x where x.show_id = w.show_id and x.episode_id = e.episode_id);

-- Lux Radio Theatre 1955-02-08 is a later production of it
insert into crv.episode_production (episode_id, original_episode_id, notes)
select l.episode_id, o.episode_id, 'Both adapt H. G. Wells''s novel; Lux used its own script'
  from crv.episode l join crv.show ls on ls.show_id = l.show_id and ls.slug = 'lux'
  join crv.episode o on o.episode_number = 17 join crv.show ms on ms.show_id = o.show_id and ms.slug = 'mercury-theatre'
 where l.title = 'War of the Worlds' and l.released = date '1955-02-08' and l.is_active
   and not exists (select 1 from crv.episode_production p where p.episode_id = l.episode_id and p.original_episode_id = o.episode_id);

do $$ begin
  if (select count(*) from crv.show_episode_v v join crv.show s using (show_id) where s.slug = 'war-of-worlds') <> 1 then raise exception 'War of the Worlds should have one episode'; end if;
end $$;

select crv.queue_rebuild('show', x, 'shared episode (V0051)') from unnest(array['war-of-worlds', 'mercury-theatre', 'lux']) as x;

commit;
