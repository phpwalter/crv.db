-- V0140: original-run dates, so the site can show a show's first run without its revivals
--
-- Walter, 2026-12-30: show dates "do not include revivals".
-- Adds original_first_aired and original_last_aired to crv.show, each with its precision. They are filled only where the
--   original run differs from first_aired and last_aired, and always as a pair. first_aired and last_aired keep the full range.
-- What counts: the show came back after four years or more off the air, or a source calls the return a revival,
--   or what followed was only repeats. A change of network, a summer break or a new cast is not a revival.
-- Left out of the original run, for each of the 19 shows:
--   against-the-storm: returned 1949 and 1951-52
--   air-adventures-of-jimmy-allen: new series 1946-47
--   arch-obolers-plays: returned 1945; new productions 1964
--   buck-rogers: returned 1939, 1940 and 1946-47
--   bulldog-drummond: brief revival 1953-54
--   chandu: revived 1948-50
--   columbia: revived 1946-47; one broadcast 1951
--   doc-savage: reruns to 1935; separate series 1943
--   first-nighter: 1952-53 season was repeats
--   goon-show: The Last Goon Show of All, 1972
--   hitchhikers-guide-to-the-galaxy: later series 2004-05 and 2018
--   i-love-a-mystery: New York revival 1949-52
--   journey-into-space: returned 1981, 2008 and 2009
--   lone-ranger: repeats to 1956
--   murder-at-midnight: repeats 1950
--   price-of-fear: third series 1983
--   tarzan: new series 1951-53
--   the-saint: Irish series 1940; BBC series 1995
--   vic-and-sade: short returns 1945 and 1946
-- The sources differ on three ends. Chandu: Wikipedia has 1936, Dunning 1935. The Saint: Dunning and Wikipedia have
--   14 October 1951, Haendiges and Digital Deli list one more on 21 October. Columbia Workshop: the logs end 8 November 1942,
--   Wikipedia says 1943 but names no broadcast.
-- Journey into Space ends in 1958 with the re-recorded first serial, as Wikipedia dates the programme.
-- api.list_shows() and crv.show_detail_by_id(bigint) return the new fields.
-- Safe to run again. If one of these dates has been changed since, it stops and changes nothing.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

alter table crv.show
  add column if not exists original_first_aired date,
  add column if not exists original_first_aired_precision text,
  add column if not exists original_last_aired date,
  add column if not exists original_last_aired_precision text;

alter table crv.show drop constraint if exists show_original_run_ck;
alter table crv.show add constraint show_original_run_ck check (
  num_nulls(original_first_aired, original_first_aired_precision, original_last_aired, original_last_aired_precision) = 4
  or (num_nulls(original_first_aired, original_first_aired_precision, original_last_aired, original_last_aired_precision) = 0
      and original_first_aired_precision in ('day', 'month', 'year') and original_last_aired_precision in ('day', 'month', 'year')
      and original_last_aired >= original_first_aired));

comment on column crv.show.original_first_aired is 'Start of the original run. Empty when first_aired and last_aired already cover only that run.';
comment on column crv.show.original_last_aired is 'End of the original run, before any revival, reunion or repeats. Empty when first_aired and last_aired already cover only that run.';

create temp table _v (slug text, first_date date, first_prec text, last_date date, last_prec text) on commit drop;
insert into _v values
('against-the-storm', '1939-10-16', 'day', '1942-12-25', 'day'),
('air-adventures-of-jimmy-allen', '1933-02-23', 'day', '1937-01-01', 'year'),
('arch-obolers-plays', '1939-03-25', 'day', '1940-03-23', 'day'),
('buck-rogers', '1932-11-07', 'day', '1936-05-22', 'day'),
('bulldog-drummond', '1941-04-13', 'day', '1949-01-12', 'day'),
('chandu', '1931-01-01', 'year', '1936-01-01', 'year'),
('columbia', '1936-07-18', 'day', '1942-11-08', 'day'),
('doc-savage', '1934-02-10', 'day', '1934-08-04', 'day'),
('first-nighter', '1930-11-27', 'day', '1949-10-20', 'day'),
('goon-show', '1951-05-28', 'day', '1960-01-28', 'day'),
('hitchhikers-guide-to-the-galaxy', '1978-03-08', 'day', '1980-01-25', 'day'),
('i-love-a-mystery', '1939-01-16', 'day', '1944-12-29', 'day'),
('journey-into-space', '1953-09-21', 'day', '1958-06-18', 'day'),
('lone-ranger', '1933-01-31', 'day', '1954-09-03', 'day'),
('murder-at-midnight', '1946-09-16', 'day', '1947-09-08', 'day'),
('price-of-fear', '1973-09-01', 'day', '1974-05-11', 'day'),
('tarzan', '1932-09-12', 'day', '1936-01-01', 'year'),
('the-saint', '1945-01-06', 'day', '1951-10-14', 'day'),
('vic-and-sade', '1932-06-29', 'day', '1944-09-29', 'day');

update crv.show s
   set original_first_aired = v.first_date, original_first_aired_precision = v.first_prec,
       original_last_aired = v.last_date, original_last_aired_precision = v.last_prec
  from _v v where s.slug = v.slug and s.is_active and s.original_first_aired is null;

-- Sources: the source's address, or its title for Dunning (one address, two records) and Haendiges (no address).
create temp table _c (slug text, col text, source text, locator text, confidence text) on commit drop;
insert into _c values
('against-the-storm', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 32', 'confirmed'),
('against-the-storm', 'original_first_aired', 'https://en.wikipedia.org/wiki/Against_the_Storm_%28radio_program%29', null, 'confirmed'),
('against-the-storm', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 32', 'confirmed'),
('against-the-storm', 'original_last_aired', 'https://en.wikipedia.org/wiki/Against_the_Storm_%28radio_program%29', null, 'confirmed'),
('air-adventures-of-jimmy-allen', 'original_first_aired', 'https://en.wikipedia.org/wiki/The_Air_Adventures_of_Jimmie_Allen', null, 'probable'),
('air-adventures-of-jimmy-allen', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 33', 'confirmed'),
('air-adventures-of-jimmy-allen', 'original_last_aired', 'https://en.wikipedia.org/wiki/The_Air_Adventures_of_Jimmie_Allen', null, 'confirmed'),
('arch-obolers-plays', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 53', 'confirmed'),
('arch-obolers-plays', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/loga1001.htm', 'confirmed'),
('arch-obolers-plays', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 53', 'confirmed'),
('arch-obolers-plays', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/loga1001.htm', 'confirmed'),
('buck-rogers', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 138', 'confirmed'),
('buck-rogers', 'original_first_aired', 'https://en.wikipedia.org/wiki/Buck_Rogers_in_the_25th_Century_(radio_series)', null, 'confirmed'),
('buck-rogers', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 138', 'confirmed'),
('buck-rogers', 'original_last_aired', 'https://en.wikipedia.org/wiki/Buck_Rogers_in_the_25th_Century_(radio_series)', null, 'confirmed'),
('bulldog-drummond', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 139', 'confirmed'),
('bulldog-drummond', 'original_first_aired', 'https://en.wikipedia.org/wiki/Bulldog_Drummond_(radio_program)', null, 'confirmed'),
('bulldog-drummond', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 139', 'confirmed'),
('bulldog-drummond', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logb1123.htm', 'confirmed'),
('chandu', 'original_first_aired', 'https://en.wikipedia.org/wiki/Chandu_the_Magician', null, 'probable'),
('chandu', 'original_last_aired', 'https://en.wikipedia.org/wiki/Chandu_the_Magician', null, 'probable'),
('columbia', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 184', 'confirmed'),
('columbia', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logc1015.htm', 'confirmed'),
('columbia', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 184', 'confirmed'),
('columbia', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logc1015.htm', 'confirmed'),
('doc-savage', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logd1016.htm', 'probable'),
('doc-savage', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logd1016.htm', 'probable'),
('first-nighter', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 268', 'probable'),
('first-nighter', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 268', 'confirmed'),
('first-nighter', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logf1020.htm', 'confirmed'),
('goon-show', 'original_first_aired', 'https://en.wikipedia.org/wiki/The_Goon_Show', null, 'probable'),
('goon-show', 'original_last_aired', 'https://en.wikipedia.org/wiki/The_Goon_Show', null, 'confirmed'),
('goon-show', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logg1015.htm', 'confirmed'),
('hitchhikers-guide-to-the-galaxy', 'original_first_aired', 'https://en.wikipedia.org/wiki/The_Hitchhiker%27s_Guide_to_the_Galaxy_%28radio_series%29', null, 'confirmed'),
('hitchhikers-guide-to-the-galaxy', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logh1010.htm', 'confirmed'),
('hitchhikers-guide-to-the-galaxy', 'original_last_aired', 'https://en.wikipedia.org/wiki/The_Hitchhiker%27s_Guide_to_the_Galaxy_%28radio_series%29', null, 'probable'),
('i-love-a-mystery', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 352', 'confirmed'),
('i-love-a-mystery', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logi1006.htm', 'confirmed'),
('i-love-a-mystery', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 352', 'confirmed'),
('i-love-a-mystery', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logi1006.htm', 'confirmed'),
('journey-into-space', 'original_first_aired', 'https://en.wikipedia.org/wiki/Journey_into_Space', null, 'confirmed'),
('journey-into-space', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logj1005.htm', 'confirmed'),
('journey-into-space', 'original_last_aired', 'https://en.wikipedia.org/wiki/Journey_into_Space', null, 'probable'),
('lone-ranger', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 420', 'confirmed'),
('lone-ranger', 'original_first_aired', 'https://en.wikipedia.org/wiki/Lone_Ranger', null, 'confirmed'),
('lone-ranger', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 420', 'confirmed'),
('lone-ranger', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logl1011.htm', 'confirmed'),
('murder-at-midnight', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 486', 'confirmed'),
('murder-at-midnight', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logm1020.htm', 'confirmed'),
('murder-at-midnight', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 486', 'confirmed'),
('murder-at-midnight', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logm1020.htm', 'confirmed'),
('price-of-fear', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logp1078.htm', 'probable'),
('price-of-fear', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logp1078.htm', 'confirmed'),
('price-of-fear', 'original_last_aired', 'http://web.archive.org/web/20101108135420id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Price-of-Fear.html', null, 'confirmed'),
('tarzan', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 670', 'confirmed'),
('tarzan', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logt1021.htm', 'confirmed'),
('tarzan', 'original_last_aired', 'https://en.wikipedia.org/wiki/Tarzan_(radio_program)', null, 'confirmed'),
('tarzan', 'original_last_aired', 'Haendiges', 'otrsite.com/logs/logt1021.htm', 'confirmed'),
('the-saint', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 612', 'confirmed'),
('the-saint', 'original_first_aired', 'Haendiges', 'otrsite.com/logs/logs1031.htm', 'confirmed'),
('the-saint', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 612', 'confirmed'),
('the-saint', 'original_last_aired', 'https://en.wikipedia.org/wiki/The_Saint_(radio_program)', null, 'confirmed'),
('vic-and-sade', 'original_first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 711', 'confirmed'),
('vic-and-sade', 'original_first_aired', 'https://en.wikipedia.org/wiki/Vic_and_Sade', null, 'confirmed'),
('vic-and-sade', 'original_last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', 'p. 711', 'confirmed'),
('vic-and-sade', 'original_last_aired', 'https://en.wikipedia.org/wiki/Vic_and_Sade', null, 'confirmed');

insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence)
select r.source_id, 'show', s.show_id::text, c.col, c.locator, c.confidence
  from _c c join crv.show s on s.slug = c.slug and s.is_active
  join lateral (select min(source_id) source_id from crv.reference_source r
                 where r.is_active and (r.url = c.source or r.title = c.source)) r on r.source_id is not null
on conflict do nothing;

-- A changed result type needs drop and create, so the owner, the grant and the comment are set again.
drop function if exists api.list_shows();
create function api.list_shows()
 returns table(show_id bigint, title text, sort_title text, slug text, format text, genre_name text, genre_slug text, description text,
               first_aired date, first_aired_precision text, last_aired date, last_aired_precision text,
               original_first_aired date, original_first_aired_precision text, original_last_aired date, original_last_aired_precision text,
               episodes_produced integer, episodes_logged bigint, episodes_on_hand bigint)
 language sql
 stable security definer
 set search_path to 'crv', 'public', 'pg_temp'
as $function$
    select s.show_id, s.title, s.sort_title, s.slug, f.format_name,
           g.genre_name, nullif(crv.slugify(g.genre_name), ''), s.description,
           s.first_aired, s.first_aired_precision, s.last_aired, s.last_aired_precision,
           s.original_first_aired, s.original_first_aired_precision, s.original_last_aired, s.original_last_aired_precision,
           s.episodes_produced, c.episodes_logged, c.episodes_on_hand
      from crv.show s
      join crv.show_format f on f.format_id = s.format_id
      left join lateral (select g.genre_name
                           from crv.show_genre sg join crv.genre g on g.genre_id = sg.genre_id and g.is_active
                          where sg.show_id = s.show_id and sg.is_active
                          order by g.genre_name limit 1) g on true
      left join crv.show_completeness_v c on c.show_id = s.show_id
     where s.is_active and s.is_published
     order by s.sort_title;
$function$;
alter function api.list_shows() owner to crv_owner;
revoke all on function api.list_shows() from public;
grant execute on function api.list_shows() to crv_app;
comment on function api.list_shows() is 'Every active show, by sort title: format, genre (name and slug), description, first/last aired, original run (only where it differs), episodes produced, logged and on hand.';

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

do $$ declare bad text; begin
  select string_agg(v.slug, ', ') into bad from _v v left join crv.show s on s.slug = v.slug and s.is_active
   where (s.original_first_aired, s.original_first_aired_precision, s.original_last_aired, s.original_last_aired_precision)
         is distinct from (v.first_date, v.first_prec, v.last_date, v.last_prec);
  if bad is not null then raise exception 'original run not loaded (missing show, or changed since): %', bad; end if;
  select string_agg(s.slug, ', ') into bad from _v v join crv.show s on s.slug = v.slug and s.is_active
   where s.original_first_aired < s.first_aired or extract(year from s.original_last_aired) > extract(year from s.last_aired)
      or extract(year from s.original_first_aired) = extract(year from s.first_aired) and s.original_last_aired >= s.last_aired;
  if bad is not null then raise exception 'original run is not inside the full range: %', bad; end if;
  select string_agg(c.slug || '.' || c.col, ', ') into bad from _c c join crv.show s on s.slug = c.slug and s.is_active
   where (select count(*) from crv.citation t where t.table_name = 'show' and t.record_id = s.show_id::text and t.column_name = c.col and t.is_active)
         < (select count(*) from _c x where x.slug = c.slug and x.col = c.col);
  if bad is not null then raise exception 'missing source for %', bad; end if;
end $$;

commit;
