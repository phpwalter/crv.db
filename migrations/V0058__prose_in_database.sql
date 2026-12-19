-- V0058: show summaries, character descriptions and main characters live in the database
--
-- Walter (2026-12-19): every show's header summary, show summary and character descriptions belong in
-- the database, not in an external file. Until now three featured pages kept theirs in crv.assets
-- feature.json (Adventures by Morse, The Adventures of Topper, Bold Venture), which also said which
-- characters were "main". This moves them:
--   crv.show_character.is_main   new: the show's leading characters (featured pages list them first)
--   crv.show.summary             the header summary (Topper, Bold Venture; Adventures by Morse already had one)
--   crv.show_character.description  the main characters' descriptions, as the pages showed them
--     (Adventures by Morse's two leads had short notes; the fuller page text replaces them)
-- show_detail returns is_main with each character, main ones first. feature.json keeps layout and art only.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

alter table crv.show_character add column if not exists is_main boolean not null default false;
comment on column crv.show_character.is_main is 'One of the show''s leading characters (listed first on its pages).';

drop table if exists _sum;
create temp table _sum (slug text, summary text) on commit drop;
insert into _sum values
 ('adventures-of-topper', 'Banker Cosmo Topper is haunted by George and Marion Kerby, a fun-loving couple who died in an accident and came back as ghosts only he can see. Roland Young, Topper of the films, brought him to NBC for a summer in 1945.'),
 ('bold-venture', 'Slate Shannon runs Shannon''s Place, a Havana hotel, and charters his boat, the Bold Venture, around the Caribbean, with his ward Sailor Duval at his side and calypso singer King Moses telling the tale. Humphrey Bogart and Lauren Bacall made the series for Ziv in 1951.');
update crv.show s set summary = x.summary from _sum x
 where s.slug = x.slug and (s.summary is null or btrim(s.summary) = '');

drop table if exists _chr;
create temp table _chr (slug text, name text, description text) on commit drop;
insert into _chr values
 ('adventures-by-morse', 'Captain Bart Friday', 'A determined San Francisco private investigator, Friday leads every expedition, and his cases reach far beyond routine detective work, from a haunted country cemetery to the jungles of Cambodia.'),
 ('adventures-by-morse', 'Skip Turner', 'Friday''s partner, an easygoing Southerner whose humor and charm balance Friday''s seriousness. He is at Friday''s side in all eight serials.'),
 ('adventures-of-topper', 'Cosmo Topper', 'A proper, mild-mannered banker whose orderly life is turned upside down by the two ghosts who have decided he needs livening up. Only he can see and hear them, so everyone else thinks he has lost his mind.'),
 ('adventures-of-topper', 'Marion Kerby', 'The glamorous, mischievous half of the ghostly Kerbys, who delights in teasing Topper and leading him into trouble.'),
 ('adventures-of-topper', 'George Kerby', 'Marion''s husband, a carefree man-about-town in life and just as carefree as a ghost.'),
 ('adventures-of-topper', 'Malvena Topper', 'Topper''s prim, suspicious wife, who cannot understand why her husband keeps talking to empty rooms.'),
 ('bold-venture', 'Slate Shannon', 'Owner of Shannon''s Place, a run-down hotel in Havana, and skipper of the Bold Venture, a boat he charters to anyone who can pay. A tough, fair-minded adventurer who keeps ending up between crooks and the people they prey on.'),
 ('bold-venture', 'Sailor Duval', 'Shannon''s ward, left in his care by her late father. Sharp, independent and never content to stay behind at the hotel.'),
 ('bold-venture', 'King Moses', 'A calypso singer who works at Shannon''s Place and sings the story along, commenting on each adventure in song.');
update crv.show_character c
   set is_main = true,
       description = x.description
  from _chr x join crv.show s on s.slug = x.slug
 where c.show_id = s.show_id and c.character_name = x.name and c.is_active;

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

do $$ begin
  if (select count(*) from crv.show_character c join crv.show s using (show_id) join _chr x on x.slug = s.slug and x.name = c.character_name
       where c.is_main and c.is_active and c.description is not null) <> (select count(*) from _chr) then
    raise exception 'V0058: a main character was not found';
  end if;
end $$;

select crv.queue_rebuild('show', x, 'prose in the database (V0058)') from unnest(array['adventures-by-morse', 'adventures-of-topper', 'bold-venture']) x;

commit;
