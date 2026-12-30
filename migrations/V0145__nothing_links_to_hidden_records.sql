-- V0145: nothing links to a record that is hidden or switched off
--
-- Walter, 2026-12-30: "this should be a default setting. nothing should link to anything that is deactived or soft deleted".
-- A show is visible when is_active and is_published. Lists, search, totals and links now follow that everywhere.
-- People: someone credited on a hidden show, with nothing left on a visible one, is left out of the people list, search and
--   totals (crv.hidden_person_v). Nothing is stored about it, so they come back by themselves when their show does. Someone
--   with no credits at all is not affected. After V0144 this is 11 people.
-- Not changed: a hidden show or person can still be read by its own slug or id (V0101), and api.people_names and
--   api.match_person still see everyone, because the research and portrait tools use them to avoid adding a person twice.
-- Only what the functions return changes; no stored data does. Signatures, owners and grants stay. Safe to run again.

begin;

create or replace view crv.hidden_person_v as
select p.person_id
  from crv.person p
 where p.is_active
   and (exists (select 1 from crv.show_credit c join crv.show s on s.show_id = c.show_id
                 where c.person_id = p.person_id and not (s.is_active and s.is_published))
     or exists (select 1 from crv.episode_credit c join crv.episode e on e.episode_id = c.episode_id join crv.show s on s.show_id = e.show_id
                 where c.person_id = p.person_id and not (s.is_active and s.is_published)))
   and not exists (select 1 from crv.show_credit c join crv.show s on s.show_id = c.show_id
                    where c.person_id = p.person_id and c.is_active and s.is_active and s.is_published)
   and not exists (select 1 from crv.episode_credit c join crv.show_episode_v e on e.episode_id = c.episode_id
                     join crv.show s on s.show_id = e.show_id and s.is_published
                    where c.person_id = p.person_id and c.is_active)
   and not exists (select 1 from crv.source_work_credit c join crv.source_work w on w.source_work_id = c.source_work_id
                    where c.person_id = p.person_id and c.is_active and w.is_active);
alter view crv.hidden_person_v owner to crv_owner;
comment on view crv.hidden_person_v is 'People whose only shows are hidden or switched off: left out of the people list, search and totals.';
comment on column crv.show.is_published is 'Built into the website. False: in the database (research, admin), and nothing on the site lists or links to it.';

-- person page: credits only on visible shows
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
                                and (exists (select 1 from crv.show hs where hs.show_id = e.show_id and hs.is_active and hs.is_published)
                                  or exists (select 1 from crv.show_episode_share x join crv.show xs on xs.show_id = x.show_id
                                              where x.episode_id = e.episode_id and x.is_active and xs.is_active and xs.is_published))
                              group by r.role_name) z),
  'show_credits', (select jsonb_agg(jsonb_build_object('show_id', s.show_id, 'show', s.title, 'show_slug', s.slug,
                                                       'role', r.role_name, 'role_code', r.code, 'is_performer', r.is_performer,
                                                       'start', c.start_date, 'end', c.end_date,
                                                       'characters', to_jsonb(crv.credit_note_characters(c.notes, r.is_performer)))
                                    order by s.sort_title, r.role_id)
                     from crv.show_credit c
                     join crv.show s on s.show_id = c.show_id
                     join crv.credit_role r on r.role_id = c.role_id
                    where c.person_id = p.person_id and c.is_active and s.is_active and s.is_published),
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
                                join crv.show s on s.show_id = e.show_id and s.is_published
                                join crv.credit_role r on r.role_id = c.role_id
                                left join crv.person_alias al on al.alias_id = c.credited_alias_id and al.is_active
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

-- episode page: no link to a switched-off character or alternate name
CREATE OR REPLACE FUNCTION crv.episode_characters(p_episode_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
select jsonb_agg(jsonb_build_object(
         'episode_character_id', ech.episode_character_id, 'character_id', sc.character_id,
         'name', ech.name_used, 'character_name', sc.character_name, 'alias', al.alias_name,
         'appearance', at.code, 'notes', ech.notes,
         'played_by', (select jsonb_agg(jsonb_build_object('person_id', p.person_id, 'name', p.full_name, 'credit_id', c.credit_id) order by p.sort_name)
                         from crv.credit_character cc
                         join crv.episode_credit c on c.credit_id = cc.credit_id and c.is_active
                         join crv.person p on p.person_id = c.person_id and p.is_active
                        where cc.episode_character_id = ech.episode_character_id and cc.is_active))
       order by ech.appearance_type_id, ech.name_used)
  from crv.episode_character ech
  join crv.character_appearance_type at on at.appearance_type_id = ech.appearance_type_id
  left join crv.show_character sc on sc.character_id = ech.character_id and sc.is_active
  left join crv.character_alias al on al.alias_id = ech.alias_id and al.is_active
 where ech.episode_id = p_episode_id and ech.is_active
$function$;

-- episode page: other productions, remakes and presenting shows only when visible
CREATE OR REPLACE FUNCTION crv.episode_detail(p_episode_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
select jsonb_build_object(
  'episode_id', e.episode_id,
  'show', jsonb_build_object('show_id', s.show_id, 'title', s.title, 'slug', s.slug),
  'episode_number', e.episode_number, 'number_status', e.number_status,
  'title', e.title, 'synopsis', e.synopsis,
  'released', e.released, 'released_precision', e.released_precision,
  'kind', k.kind_name, 'runtime_minutes', e.runtime_minutes,
  'arc', case when a.arc_id is not null then jsonb_build_object('arc_id', a.arc_id, 'title', a.title, 'part', e.arc_part, 'parts_planned', a.parts_planned) end,
  'remake_of', (select jsonb_build_object('episode_id', r.episode_id, 'episode_number', r.episode_number, 'title', r.title, 'released', r.released)
                  from crv.episode r join crv.show rs on rs.show_id = r.show_id and rs.is_active and rs.is_published
                 where r.episode_id = e.remake_of_episode_id and r.is_active),
  'remakes', (select jsonb_agg(jsonb_build_object('episode_id', r.episode_id, 'episode_number', r.episode_number, 'title', r.title, 'released', r.released) order by r.released)
                from crv.episode r join crv.show rs on rs.show_id = r.show_id and rs.is_active and rs.is_published
               where r.remake_of_episode_id = e.episode_id and r.is_active),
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
                          join crv.show os on os.show_id = o.show_id and os.is_active and os.is_published),
  'presented_as', (select jsonb_agg(jsonb_build_object('show', jsonb_build_object('title', ss.title, 'slug', ss.slug), 'episode_number', x.episode_number)
                                    order by ss.sort_title)
                     from crv.show_episode_share x join crv.show ss on ss.show_id = x.show_id and ss.is_active and ss.is_published
                    where x.episode_id = e.episode_id and x.is_active),
  'alternate_titles', (select jsonb_agg(jsonb_build_object('title', t.title, 'type', tt.type_name) order by t.title)
                         from crv.episode_title t join crv.episode_title_type tt on tt.title_type_id = t.title_type_id
                        where t.episode_id = e.episode_id and t.is_active and tt.is_displayed),
  'genres', (select jsonb_agg(g.genre_name order by g.genre_name)
               from crv.episode_genre eg join crv.genre g on g.genre_id = eg.genre_id and g.is_active
              where eg.episode_id = e.episode_id and eg.is_active),
  'crew', (select jsonb_agg(jsonb_build_object('role', r.role_name, 'person_id', p.person_id, 'name', p.full_name, 'credited_as', al.alias_name,
                                               'uncredited', c.is_uncredited, 'confirmed', c.is_confirmed)
                            order by r.role_id, c.billing_order nulls last, p.sort_name)
             from crv.episode_credit c
             join crv.credit_role r on r.role_id = c.role_id
             join crv.person p on p.person_id = c.person_id
             left join crv.person_alias al on al.alias_id = c.credited_alias_id and al.is_active
            where c.episode_id = e.episode_id and c.is_active and p.is_active and not r.is_performer),
  'cast', (select jsonb_agg(jsonb_build_object('role', r.role_name, 'person_id', p.person_id, 'name', p.full_name, 'credited_as', al.alias_name,
                                               'billing', c.billing_order, 'billing_type', (select cb.billing_name from crv.credit_billing cb where cb.billing_id = c.billing_id), 'uncredited', c.is_uncredited, 'confirmed', c.is_confirmed,
                                               'characters', (select jsonb_agg(jsonb_build_object('episode_character_id', ech.episode_character_id,
                                                                     'character_id', sc.character_id, 'name', ech.name_used))
                                                                from crv.credit_character cc
                                                                join crv.episode_character ech on ech.episode_character_id = cc.episode_character_id and ech.is_active
                                                                left join crv.show_character sc on sc.character_id = ech.character_id and sc.is_active
                                                               where cc.credit_id = c.credit_id and cc.is_active))
                            order by c.billing_order nulls last, p.sort_name)
             from crv.episode_credit c
             join crv.credit_role r on r.role_id = c.role_id
             join crv.person p on p.person_id = c.person_id
             left join crv.person_alias al on al.alias_id = c.credited_alias_id and al.is_active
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
  'recordings', (select jsonb_agg(jsonb_build_object('recording_id', rc.recording_id, 'on_hand', rc.is_on_hand,
                                                     'quality', q.quality_name, 'duration_seconds', rc.duration_seconds,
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

-- show page: no switched-off genre or alternate name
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
  'original_first_aired', s.original_first_aired, 'original_first_aired_precision', s.original_first_aired_precision,
  'original_last_aired', s.original_last_aired, 'original_last_aired_precision', s.original_last_aired_precision,
  'summary', s.summary,
  'description', s.description,
  'alternate_titles', (select jsonb_agg(jsonb_build_object('title', t.title, 'type', tt.type_name, 'used_from', t.used_from, 'used_until', t.used_until)
                                        order by t.used_from nulls last, t.title)
                         from crv.show_title t join crv.show_title_type tt on tt.title_type_id = t.title_type_id
                        where t.show_id = s.show_id and t.is_active and tt.is_displayed),
  'genres', (select jsonb_agg(g.genre_name order by g.genre_name)
               from crv.show_genre sg join crv.genre g on g.genre_id = sg.genre_id and g.is_active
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
                left join crv.person_alias al on al.alias_id = c.credited_alias_id and al.is_active
               where c.show_id = s.show_id and c.is_active and p.is_active),
  'sponsors', (select jsonb_agg(jsonb_build_object('sponsor', sp.sponsor_name, 'start', ss.start_date, 'end', ss.end_date)
                                order by ss.start_date nulls last)
                 from crv.show_sponsor ss join crv.sponsor sp on sp.sponsor_id = ss.sponsor_id
                where ss.show_id = s.show_id and ss.is_active and sp.is_active),
  'characters', (select jsonb_agg(jsonb_build_object('character_id', sc.character_id, 'name', sc.character_name, 'description', sc.description, 'is_main', sc.is_main)
                                  order by sc.is_main desc, sc.character_name)
                   from crv.show_character sc where sc.show_id = s.show_id and sc.is_active),
  'story_arcs', (select jsonb_agg(jsonb_build_object('arc_id', a.arc_id, 'title', a.title, 'parts_planned', a.parts_planned) order by a.title)
                   from crv.story_arc a where a.show_id = s.show_id and a.is_active),
  'logo', (select jsonb_build_object('image_path', l.image_path, 'thumb_path', l.thumb_path, 'credit', l.credit, 'may_publish', l.may_publish)
             from crv.show_logo_v l where l.show_id = s.show_id),
  'completeness', (select to_jsonb(c) - 'show_id' - 'title' from crv.show_completeness_v c where c.show_id = s.show_id),
  'episodes', (select jsonb_agg(jsonb_build_object('episode_id', v.episode_id, 'number', v.episode_number, 'title', v.title,
                                                   'released', v.released_display, 'kind', v.kind_name, 'recording_status', v.recording_status)
                                order by v.episode_number nulls last, v.released nulls last, v.sort_title)
                 from crv.episode_list_v v where v.show_id = s.show_id),
  'sources', crv.citations_for('show', s.show_id::text))
from crv.show s join crv.show_format f on f.format_id = s.format_id
where s.show_id = p_show_id and s.is_active
$function$;

-- cast list: a switched-off character shows only as the name used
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
          left join crv.show_character ch on ch.character_id = ec.character_id and ch.is_active
         where cc.is_active and coalesce(ch.character_name, ec.name_used) is not null
         group by c.person_id, c.role_id
    ), noted as (
        -- "As X, Y; source" on a performer's show credit -> X, Y (first mention kept, in the note's order)
        select n.person_id, n.role_id, array_agg(n.name order by n.ord) as characters
          from (select c.person_id, c.role_id, btrim(part) as name, min(c.show_credit_id * 1000 + k) as ord
                  from crv.show_credit c
                  join crv.credit_role r on r.role_id = c.role_id and r.is_performer
                  cross join lateral unnest(string_to_array(split_part(substr(c.notes, 4), ';', 1), ', ')) with ordinality as t(part, k)
                 where c.show_id = v_show and c.is_active and c.notes like 'As %' and btrim(part) <> ''
                 group by c.person_id, c.role_id, btrim(part)) n
         group by n.person_id, n.role_id
    )
    select p.person_id, p.slug, p.full_name, p.sort_name, p.folder_name,
           r.code, r.role_name, r.is_performer,
           w.episodes, w.first_year, w.last_year, w.show_credit,
           case when pl.characters is null and nt.characters is null then null
                else coalesce(pl.characters, '{}'::text[])
                     || coalesce(array(select x from unnest(nt.characters) with ordinality as u(x, o)
                                        where pl.characters is null or not x = any (pl.characters) order by o), '{}'::text[])
           end,
           (select i.file_name from crv.person_image pi join crv.image i on i.image_id = pi.image_id
             where pi.person_id = p.person_id and pi.is_primary and pi.is_active and i.is_active limit 1)
      from who w
      join crv.person p on p.person_id = w.person_id and p.is_active
      join crv.credit_role r on r.role_id = w.role_id
      left join played pl on pl.person_id = w.person_id and pl.role_id = w.role_id
      left join noted nt on nt.person_id = w.person_id and nt.role_id = w.role_id
     order by r.is_performer desc, w.show_credit desc, w.episodes desc, p.sort_name;
end
$function$;

-- a shared episode names its home show only while that show is visible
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
                                           'episode_number', x.episode_number)
                     || case when h.show_id is null then '{}'::jsonb else jsonb_build_object(
                                           'home', jsonb_build_object('show_id', h.show_id, 'title', h.title, 'slug', h.slug,
                                                                      'episode_number', x.home_number)) end
           end,
           count(*) over ()
      from crv.show_episode_v x
      join crv.show s on s.show_id = x.show_id
      left join crv.show h on h.show_id = x.home_show_id and h.is_active and h.is_published
     where x.show_id = v_show
     order by x.episode_number nulls last, x.released nulls last, x.episode_id
     limit least(greatest(p_limit, 1), 500) offset greatest(p_offset, 0);
end
$function$;

-- search by title: every show, for research; of equal matches a visible show comes first
CREATE OR REPLACE FUNCTION crv.find_show(q text, min_similarity real DEFAULT 0.35)
 RETURNS TABLE(show_id bigint, title text, matched_title text, matched_on text, score real)
 LANGUAGE sql
 STABLE
AS $function$
  with k as (select crv.name_key(q) as key),
  names as (
    select s.show_id, s.title as name, s.title_key as key, 'primary title'::text as matched_on
      from crv.show s where s.is_active
    union all
    select t.show_id, t.title, t.title_key, tt.type_name
      from crv.show_title t join crv.show_title_type tt using (title_type_id) where t.is_active
  ),
  hits as (
    select n.*, case
             when n.key = k.key                   then 1.0
             when n.key like k.key || '%'         then 0.9
             when n.key like '% ' || k.key || '%' then 0.8
             else public.similarity(n.key, k.key) end::real as score
      from names n, k
     where k.key <> '' and (n.key like '%' || k.key || '%' or public.similarity(n.key, k.key) >= min_similarity)
  ),
  best as (
    select distinct on (h.show_id) h.show_id, h.name, h.matched_on, h.score
      from hits h order by h.show_id, h.score desc, (h.matched_on = 'primary title') desc
  )
  select b.show_id, s.title, b.name, b.matched_on, b.score
    from best b join crv.show s using (show_id)
   where s.is_active
   order by b.score desc, s.is_published desc, s.sort_title
$function$;

-- search: visible shows
CREATE OR REPLACE FUNCTION api.find_show(q text, min_similarity real DEFAULT 0.35)
 RETURNS TABLE(show_id bigint, title text, matched_title text, matched_on text, score real)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
  select f.* from crv.find_show(q, min_similarity) f join crv.show s on s.show_id = f.show_id
   where s.is_published
   order by f.score desc, s.sort_title
$function$;

-- search: visible people
CREATE OR REPLACE FUNCTION api.find_person(q text, min_similarity real DEFAULT 0.35)
 RETURNS TABLE(person_id bigint, primary_name text, matched_name text, matched_on text, score real)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
  select f.* from crv.find_person(q, min_similarity) f
   where not exists (select 1 from crv.hidden_person_v h where h.person_id = f.person_id)
   order by f.score desc, f.primary_name
$function$;

-- search: episodes of visible shows
CREATE OR REPLACE FUNCTION crv.find_episode(q text, p_show text DEFAULT NULL::text, min_similarity real DEFAULT 0.35)
 RETURNS TABLE(episode_id bigint, show_title text, episode_number integer, title text, matched_title text, matched_on text, score real)
 LANGUAGE sql
 STABLE
AS $function$
  with k  as (select crv.name_key(q) as key),
       sh as (select (select f.show_id from crv.find_show(p_show) f limit 1) as show_id),
  names as (
    select e.episode_id, e.title as name, e.title_key as key, 'title'::text as matched_on
      from crv.episode e
     where e.is_active and e.title is not null and (p_show is null or e.show_id = (select show_id from sh))
    union all
    select t.episode_id, t.title, t.title_key, tt.type_name
      from crv.episode_title t
      join crv.episode_title_type tt on tt.title_type_id = t.title_type_id
      join crv.episode e on e.episode_id = t.episode_id
     where t.is_active and e.is_active and (p_show is null or e.show_id = (select show_id from sh))
  ),
  hits as (
    select n.*, case
             when n.key = k.key                   then 1.0
             when n.key like k.key || '%'         then 0.9
             when n.key like '% ' || k.key || '%' then 0.8
             else public.similarity(n.key, k.key) end::real as score
      from names n, k
     where k.key <> '' and (n.key like '%' || k.key || '%' or public.similarity(n.key, k.key) >= min_similarity)
  ),
  best as (
    select distinct on (h.episode_id) h.episode_id, h.name, h.matched_on, h.score
      from hits h order by h.episode_id, h.score desc, (h.matched_on = 'title') desc
  )
  select b.episode_id, s.title, e.episode_number, e.title, b.name, b.matched_on, b.score
    from best b
    join crv.episode e on e.episode_id = b.episode_id
    join crv.show s on s.show_id = e.show_id
   where s.is_active and s.is_published
   order by b.score desc, s.sort_title, e.episode_number nulls last
$function$;

-- search: plots of visible shows
CREATE OR REPLACE FUNCTION crv.search_plots(q text, p_show text DEFAULT NULL::text)
 RETURNS TABLE(episode_id bigint, show_title text, episode_number integer, title text, rank real, snippet text)
 LANGUAGE sql
 STABLE
AS $function$
  with tq as (select websearch_to_tsquery('english', q) as query),
       sh as (select (select f.show_id from crv.find_show(p_show) f limit 1) as show_id)
  select e.episode_id, s.title, e.episode_number, e.title, ts_rank(e.search_tsv, tq.query),
         ts_headline('english', coalesce(e.synopsis, ''), tq.query, 'MaxWords=30, MinWords=10, StartSel=**, StopSel=**')
    from crv.episode e join crv.show s on s.show_id = e.show_id, tq
   where e.is_active and s.is_active and s.is_published and e.search_tsv @@ tq.query
     and (p_show is null or e.show_id = (select show_id from sh))
   order by 5 desc, s.sort_title, e.episode_number nulls last
   limit 100
$function$;

-- people list: visible people, counting credits on visible shows
CREATE OR REPLACE FUNCTION api.list_people(p_limit integer DEFAULT 100, p_offset integer DEFAULT 0)
 RETURNS TABLE(person_id bigint, slug text, full_name text, sort_name text, folder_name text, born date, born_precision text, died date, died_precision text, portrait_file text, credits bigint, modified_at timestamp with time zone, total bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select p.person_id, p.slug, p.full_name, p.sort_name, p.folder_name,
           p.born, p.born_precision, p.died, p.died_precision,
           (select i.file_name from crv.person_image pi join crv.image i on i.image_id = pi.image_id
             where pi.person_id = p.person_id and pi.is_primary and pi.is_active and i.is_active limit 1),
           (select count(*) from crv.episode_credit c join crv.episode e on e.episode_id = c.episode_id join crv.show s on s.show_id = e.show_id
             where c.person_id = p.person_id and c.is_active and e.is_active and s.is_active and s.is_published)
         + (select count(*) from crv.show_credit c join crv.show s on s.show_id = c.show_id
             where c.person_id = p.person_id and c.is_active and s.is_active and s.is_published),
           p.modified_at,
           count(*) over ()
      from crv.person p
     where p.is_active and not exists (select 1 from crv.hidden_person_v h where h.person_id = p.person_id)
     order by p.sort_name, p.person_id
     limit least(greatest(p_limit, 1), 1000) offset greatest(p_offset, 0);
$function$;

-- site totals: visible shows, and what belongs to them
CREATE OR REPLACE FUNCTION api.site_stats()
 RETURNS TABLE(shows bigint, genres bigint, episodes bigint, episodes_surviving bigint, episodes_on_hand bigint, recordings bigint, recordings_on_hand bigint, people bigint, people_with_portraits bigint, characters bigint, plays bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select
        (select count(*) from crv.show where is_active and is_published),
        (select count(distinct sg.genre_id) from crv.show_genre sg join crv.show s on s.show_id = sg.show_id
          where sg.is_active and s.is_active and s.is_published),
        (select count(*) from crv.episode_list_v v join crv.show s on s.show_id = v.show_id where s.is_published),
        (select count(*) from crv.episode_list_v v join crv.show s on s.show_id = v.show_id where s.is_published and v.survives),
        (select count(*) from crv.episode_list_v v join crv.show s on s.show_id = v.show_id where s.is_published and v.on_hand),
        (select count(*) from crv.recording r join crv.show s on s.show_id = r.show_id where r.is_active and s.is_active and s.is_published),
        (select count(*) from crv.recording r join crv.show s on s.show_id = r.show_id
          where r.is_active and r.is_on_hand and s.is_active and s.is_published),
        (select count(*) from crv.person p where p.is_active and not exists (select 1 from crv.hidden_person_v h where h.person_id = p.person_id)),
        (select count(distinct pi.person_id) from crv.person_image pi join crv.person p on p.person_id = pi.person_id
          where pi.is_active and p.is_active and not exists (select 1 from crv.hidden_person_v h where h.person_id = p.person_id)),
        (select count(*) from crv.show_character c join crv.show s on s.show_id = c.show_id where c.is_active and s.is_active and s.is_published),
        (select coalesce(sum(t.plays), 0)::bigint from stats.episode_total t
           join crv.episode e on e.episode_id = t.episode_id and e.is_active
           join crv.show s on s.show_id = e.show_id and s.is_active and s.is_published);
$function$;

-- plays: visible shows
CREATE OR REPLACE FUNCTION api.play_stats_by_show()
 RETURNS TABLE(show_id bigint, slug text, plays bigint, completes bigint, ranked_episodes bigint, is_sample boolean)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'stats', 'crv', 'pg_temp'
AS $function$
  select s.show_id, s.slug, coalesce(st.plays, 0), coalesce(st.completes, 0), coalesce(st.ranked_episodes, 0), coalesce(st.is_sample, false)
    from crv.show s left join stats.show_total st on st.show_id = s.show_id
   where s.is_active and s.is_published
   order by coalesce(st.plays, 0) desc, s.slug;
$function$;

-- plays: ranked among visible shows
CREATE OR REPLACE FUNCTION api.show_play_summary(p_show_slug text)
 RETURNS TABLE(show_id bigint, slug text, plays bigint, site_rank bigint, ranked_shows bigint, is_sample boolean)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'stats', 'crv', 'pg_temp'
AS $function$
  with totals as (
    select s.show_id, s.slug, coalesce(st.plays, 0)::bigint as plays, coalesce(st.is_sample, false) as is_sample
      from crv.show s left join stats.show_total st on st.show_id = s.show_id
     where s.is_active and (s.is_published or s.slug = p_show_slug)),
  ranked as (
    select t.*, case when t.plays >= 25 then rank() over (order by t.plays desc) end as site_rank
      from totals t)
  select r.show_id, r.slug, r.plays, r.site_rank,
         (select count(*) from totals where plays >= 25), r.is_sample
    from ranked r
   where r.slug = p_show_slug;
$function$;

-- categories: nothing for a switched-off show
CREATE OR REPLACE FUNCTION api.show_categories(p_slug text)
 RETURNS TABLE(slug text, category_name text, description text, sort_order smallint, episode_count bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select c.slug, c.category_name, c.description, c.sort_order,
           (select count(*) from crv.episode_category ec join crv.episode e using (episode_id)
             where ec.category_id = c.category_id and ec.is_active and e.is_active)
      from crv.show_category c join crv.show s using (show_id)
     where s.slug = p_slug and s.is_active and c.is_active
     order by c.sort_order, c.slug;
$function$;

-- episode categories: nothing for a switched-off show
CREATE OR REPLACE FUNCTION api.show_episode_categories(p_slug text)
 RETURNS TABLE(episode_id bigint, category_slug text, rank smallint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select ec.episode_id, c.slug, ec.rank
      from crv.episode_category ec
      join crv.show_category c using (category_id)
      join crv.show s on s.show_id = c.show_id
      join crv.episode e on e.episode_id = ec.episode_id
     where s.slug = p_slug and s.is_active and ec.is_active and c.is_active and e.is_active
     order by e.episode_number, ec.rank;
$function$;

-- years ago today: nothing for a switched-off show
CREATE OR REPLACE FUNCTION api.aired_on_day(p_slug text, p_month integer, p_day integer)
 RETURNS TABLE(episode_id bigint, episode_number integer, title text, released date)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select e.episode_id, e.episode_number, e.title, e.released
      from crv.episode e join crv.show s using (show_id)
     where s.slug = p_slug and s.is_active and e.is_active and e.released_precision = 'day'
       and extract(month from e.released) = p_month and extract(day from e.released) = p_day
     order by e.released, e.episode_number;
$function$;

-- character portraits: nothing for a switched-off show
CREATE OR REPLACE FUNCTION api.show_character_portraits(p_slug text)
 RETURNS TABLE(character_id bigint, character_name text, image_id uuid, file_name text, width integer, height integer, caption text, credit text, may_publish boolean)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select c.character_id, c.character_name, i.image_id, i.file_name, i.width, i.height, i.caption, i.credit, r.may_publish
      from crv.character_image ci
      join crv.show_character c on c.character_id = ci.character_id
      join crv.show s on s.show_id = c.show_id
      join crv.image i on i.image_id = ci.image_id
      join crv.image_rights r on r.rights_id = i.rights_id
     where s.slug = p_slug and s.is_active and ci.is_active and i.is_active and c.is_active
     order by c.character_name;
$function$;

-- audio: only for an episode and show still on file
CREATE OR REPLACE FUNCTION api.episode_audio(p_episode_id bigint)
 RETURNS TABLE(episode_id bigint, url text, mime_type text, duration_seconds integer, source_name text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select r.episode_id, r.file_path, coalesce(r.mime_type, 'audio/mpeg'), r.duration_seconds::integer, r.source_name
      from crv.recording r
      join crv.episode e on e.episode_id = r.episode_id and e.is_active
      join crv.show s on s.show_id = e.show_id and s.is_active
      left join crv.recording_quality q using (recording_quality_id)
     where r.episode_id = p_episode_id and r.is_active
       and r.file_path ~* '^https?://'
       and r.stream_status is distinct from 'broken'
     order by (r.stream_status = 'ok') desc nulls last, q.sort_order nulls last, r.recording_id
     limit 1;
$function$;

do $$ begin
  if exists (select 1 from api.list_shows() l join crv.show s using (show_id) where not (s.is_active and s.is_published)) then raise exception 'a hidden show is listed'; end if;
  if (select total from api.list_people(1, 0)) <> (select count(*) from crv.person where is_active) - (select count(*) from crv.hidden_person_v)
  then raise exception 'a hidden person is listed'; end if;
end $$;

commit;
