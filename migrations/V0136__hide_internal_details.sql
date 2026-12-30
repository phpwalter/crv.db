-- V0136: show and episode details no longer return file paths, recording locations or internal notes
--
-- Anyone can sign up for a read key, and these details are what that key sees. Five fields are left out:
--   crv.episode_detail      notes, cast[].notes, recordings[].location, recordings[].file_path
--   crv.show_detail_by_id   notes
-- No page uses them. The data stays in the tables, and everything else in both functions is unchanged.
-- Kept, because the site shows them or they are plain facts: notes on airings, characters and sources,
-- and schedule_notes on network runs. Audio still comes from api.episode_audio (audio keys only).
-- Safe to run more than once.
-- Already on the live database, applied there as V0117 before other files in main took that number.

begin;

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
  'presented_as', (select jsonb_agg(jsonb_build_object('show', jsonb_build_object('title', ss.title, 'slug', ss.slug), 'episode_number', x.episode_number)
                                    order by ss.sort_title)
                     from crv.show_episode_share x join crv.show ss on ss.show_id = x.show_id and ss.is_active
                    where x.episode_id = e.episode_id and x.is_active),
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
  'description', s.description,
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

-- Stop, and undo everything above, if one of the five fields is still there.
do $$
begin
    if exists (select 1
                 from pg_proc p
                where p.oid in ('crv.episode_detail(bigint)'::regprocedure, 'crv.show_detail_by_id(bigint)'::regprocedure)
                  and p.prosrc ~ '(rc\.file_path|rc\.location|\me\.notes|\mc\.notes|\ms\.notes)') then
        raise exception 'an internal field is still returned';
    end if;
end $$;

commit;
