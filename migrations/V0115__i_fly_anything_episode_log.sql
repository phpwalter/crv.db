-- V0115: I Fly Anything episode log, cast and crew (from crv.research)
--
-- 30 episodes (30 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- goldindex, haendiges, network-logs, otrr, walter.
-- 0 rows left out, 0 merged (crv.research shows/i-fly-anything/load.json gives each reason).
-- 19 episode credits, 2 new people, 8 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. All 30 broadcasts of the one ABC run (1950-11-29 to 1951-07-19) are loaded
--   with the Haendiges/OTRR dates, which agree on every date (UCSB scripts confirm five). The two contested titles
--   are 2-2 ties between log sources of separate families; the resolver's reading was kept (RadioGOLDINdex/your
--   file 'A Date With Death'; Haendiges '3700 Pounds Of Diving Equipment', with OTRR's 'Off to the South Seas
--   (Destination Tahiti)' as an alternate title). OTRR's 'Date With Death' on 1950-12-27 is a misdating (three
--   sources put that recording on 1951-01-30): the majority was taken, so episode 5 is untitled with no known
--   recording, and only two recordings survive (1951-01-30, 1951-03-27). Every contested fact and uncertain person
--   is on the review list.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'i-fly-anything' and is_active) then raise exception 'V0115: show i-fly-anything not found'; end if; end $$;

drop table if exists i_fly_anything_src;
create temp table i_fly_anything_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into i_fly_anything_src values
  ('dunning', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998): I Fly Anything', 5, null),
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): I Fly Anything', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): I Fly Anything', 4, 'https://www.otrsite.com/logs/'),
  ('jackfrench-aviators', 'Jack French, ''Keep ''Em Flying: Radio Aviators'' (1997, otrsite.com articles): I Fly Anything', 4, 'https://otrsite.com/articles/artjf005.html'),
  ('network-logs', 'Network program logs and dated scripts: I Fly Anything', 6, null),
  ('otrr', 'Old Time Radio Researchers (OTRR) logs and certified sets: I Fly Anything', 4, 'https://www.otrr.org/'),
  ('walter', 'Walter''s collection (D:\OTR): I Fly Anything', 3, null),
  ('wikipedia', 'Wikipedia: I Fly Anything', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/i-fly-anything).'
  from i_fly_anything_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists i_fly_anything_ep;
create temp table i_fly_anything_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into i_fly_anything_ep values
  ('haendiges:ep01', 1, null, date '1950-11-29', 'day', 1, null, false, date '1950-11-29', 'ABC 1950-51', null, 'agreed', 'haendiges:ep01 otrr:ep01'),
  ('haendiges:ep02', 2, null, date '1950-12-06', 'day', 1, null, false, date '1950-12-06', 'ABC 1950-51', null, 'agreed', 'haendiges:ep02 otrr:ep02'),
  ('haendiges:ep03', 3, null, date '1950-12-13', 'day', 1, null, false, date '1950-12-13', 'ABC 1950-51', null, 'agreed', 'haendiges:ep03 otrr:ep03'),
  ('haendiges:ep04', 4, null, date '1950-12-20', 'day', 1, null, false, date '1950-12-20', 'ABC 1950-51', null, 'agreed', 'haendiges:ep04 otrr:ep04'),
  ('haendiges:ep05', 5, null, date '1950-12-27', 'day', 1, null, false, date '1950-12-27', 'ABC 1950-51', 'OTRR gives this date the title Date With Death and a survival mark; three sources place that recording on 1951-01-30.', 'agreed', 'haendiges:ep05 otrr:ep05'),
  ('haendiges:ep06', 6, null, date '1951-01-23', 'day', 1, null, false, date '1951-01-23', 'ABC 1950-51', null, 'agreed', 'haendiges:ep06 otrr:ep06'),
  ('goldindex:88541', 7, 'A Date With Death', date '1951-01-30', 'day', 1, true, false, date '1951-01-30', 'ABC 1950-51', null, 'contested', 'goldindex:88541 haendiges:ep07 otrr:ep07 walter:walter-1'),
  ('haendiges:ep08', 8, null, date '1951-02-06', 'day', 1, null, false, date '1951-02-06', 'ABC 1950-51', null, 'agreed', 'haendiges:ep08 otrr:ep08'),
  ('haendiges:ep09', 9, null, date '1951-02-13', 'day', 1, null, false, date '1951-02-13', 'ABC 1950-51', null, 'agreed', 'haendiges:ep09 otrr:ep09'),
  ('haendiges:ep10', 10, null, date '1951-02-20', 'day', 1, null, false, date '1951-02-20', 'ABC 1950-51', null, 'agreed', 'haendiges:ep10 otrr:ep10'),
  ('network-logs:ucsb-pamss185-1951-02-27', 11, null, date '1951-02-27', 'day', 1, null, false, date '1951-02-27', 'ABC 1950-51', null, 'agreed', 'network-logs:ucsb-pamss185-1951-02-27 haendiges:ep11 otrr:ep11'),
  ('network-logs:ucsb-pamss185-1951-03-06', 12, 'One for the Birds', date '1951-03-06', 'day', 1, null, false, date '1951-03-06', 'ABC 1950-51', null, 'agreed', 'network-logs:ucsb-pamss185-1951-03-06 haendiges:ep12 otrr:ep12'),
  ('haendiges:ep13', 13, null, date '1951-03-13', 'day', 1, null, false, date '1951-03-13', 'ABC 1950-51', null, 'agreed', 'haendiges:ep13 otrr:ep13'),
  ('haendiges:ep14', 14, null, date '1951-03-20', 'day', 1, null, false, date '1951-03-20', 'ABC 1950-51', null, 'agreed', 'haendiges:ep14 otrr:ep14'),
  ('goldindex:24053', 15, '3700 Pounds Of Diving Equipment', date '1951-03-27', 'day', 1, true, false, date '1951-03-27', 'ABC 1950-51', null, 'contested', 'goldindex:24053 haendiges:ep15 otrr:ep15 walter:walter-2'),
  ('haendiges:ep16', 16, null, date '1951-04-03', 'day', 1, null, false, date '1951-04-03', 'ABC 1950-51', null, 'agreed', 'haendiges:ep16 otrr:ep16'),
  ('haendiges:ep17', 17, null, date '1951-04-10', 'day', 1, null, false, date '1951-04-10', 'ABC 1950-51', null, 'agreed', 'haendiges:ep17 otrr:ep17'),
  ('haendiges:ep18', 18, null, date '1951-04-17', 'day', 1, null, false, date '1951-04-17', 'ABC 1950-51', null, 'agreed', 'haendiges:ep18 otrr:ep18'),
  ('haendiges:ep19', 19, null, date '1951-04-24', 'day', 1, null, false, date '1951-04-24', 'ABC 1950-51', null, 'agreed', 'haendiges:ep19 otrr:ep19'),
  ('haendiges:ep20', 20, null, date '1951-05-01', 'day', 1, null, false, date '1951-05-01', 'ABC 1950-51', null, 'agreed', 'haendiges:ep20 otrr:ep20'),
  ('haendiges:ep21', 21, null, date '1951-05-08', 'day', 1, null, false, date '1951-05-08', 'ABC 1950-51', null, 'agreed', 'haendiges:ep21 otrr:ep21'),
  ('haendiges:ep22', 22, null, date '1951-05-15', 'day', 1, null, false, date '1951-05-15', 'ABC 1950-51', null, 'agreed', 'haendiges:ep22 otrr:ep22'),
  ('haendiges:ep23', 23, null, date '1951-05-22', 'day', 1, null, false, date '1951-05-22', 'ABC 1950-51', null, 'agreed', 'haendiges:ep23 otrr:ep23'),
  ('haendiges:ep24', 24, null, date '1951-05-29', 'day', 1, null, false, date '1951-05-29', 'ABC 1950-51', null, 'agreed', 'haendiges:ep24 otrr:ep24'),
  ('haendiges:ep25', 25, null, date '1951-06-14', 'day', 1, null, false, date '1951-06-14', 'ABC 1950-51', null, 'agreed', 'haendiges:ep25 otrr:ep25'),
  ('haendiges:ep26', 26, null, date '1951-06-21', 'day', 1, null, false, date '1951-06-21', 'ABC 1950-51', null, 'agreed', 'haendiges:ep26 otrr:ep26'),
  ('haendiges:ep27', 27, null, date '1951-06-28', 'day', 1, null, false, date '1951-06-28', 'ABC 1950-51', null, 'agreed', 'haendiges:ep27 otrr:ep27'),
  ('network-logs:ucsb-pamss185-1951-07-05', 28, null, date '1951-07-05', 'day', 1, null, false, date '1951-07-05', 'ABC 1950-51', null, 'agreed', 'network-logs:ucsb-pamss185-1951-07-05 haendiges:ep28 otrr:ep28'),
  ('network-logs:ucsb-pamss185-1951-07-12', 29, 'The Empty Suit Case', date '1951-07-12', 'day', 1, null, false, date '1951-07-12', 'ABC 1950-51', null, 'agreed', 'network-logs:ucsb-pamss185-1951-07-12 haendiges:ep29 otrr:ep29'),
  ('network-logs:ucsb-pamss185-1951-07-19', 30, 'The Ming Llama', date '1951-07-19', 'day', 1, null, false, date '1951-07-19', 'ABC 1950-51', null, 'agreed', 'network-logs:ucsb-pamss185-1951-07-19 haendiges:ep30 otrr:ep30');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "ABC 1950-51", "from": "1950-11-29", "to": "1951-07-19", "notes": "Dunning p.352: Nov. 29, 1950 - July 19, 1951, ABC, 30m, various times. Dick Haymes as Dockery Crane, air-cargo pilot."}]',
       'shows/i-fly-anything/dossier.md', 8, 'ABC sustaining, Wednesdays 8:30 (from 1950-11-29), Tuesdays 8:30 (from 1951-01-23), Thursdays 8:30 (from 1951-06-14) per Haendiges and OTRR; 30 broadcasts, two survive. Haendiges/OTRR numbers 1-30 are compilers'' numbers.'
  from crv.show s where s.slug = 'i-fly-anything' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'i-fly-anything' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists i_fly_anything_re;
create temp table i_fly_anything_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into i_fly_anything_re values
  ('haendiges:ep01', 'ABC 1950-51', 1, date '1950-11-29', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1950-11-29": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep02', 'ABC 1950-51', 2, date '1950-12-06', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1950-12-06": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep03', 'ABC 1950-51', 3, date '1950-12-13', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1950-12-13": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep04', 'ABC 1950-51', 4, date '1950-12-20', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1950-12-20": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep05', 'ABC 1950-51', 5, date '1950-12-27', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1950-12-27": 4}, "title": {"Date With Death": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep06', 'ABC 1950-51', 6, date '1951-01-23', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-01-23": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:88541', 'ABC 1950-51', 7, date '1951-01-30', 'day', 'A Date With Death', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1951-01-30": 6}, "title": {"A Date With Death": 2, "Date With Death Matter": 2}}'::jsonb, '{"title": {"Date With Death Matter": ["haendiges"]}}'::jsonb, 'contested'),
  ('haendiges:ep08', 'ABC 1950-51', 8, date '1951-02-06', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-02-06": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep09', 'ABC 1950-51', 9, date '1951-02-13', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-02-13": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep10', 'ABC 1950-51', 10, date '1951-02-20', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-02-20": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('network-logs:ucsb-pamss185-1951-02-27', 'ABC 1950-51', 11, date '1951-02-27', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-02-27": 8}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('network-logs:ucsb-pamss185-1951-03-06', 'ABC 1950-51', 12, date '1951-03-06', 'day', 'One for the Birds', null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-03-06": 8}, "title": {"One for the Birds": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep13', 'ABC 1950-51', 13, date '1951-03-13', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-03-13": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep14', 'ABC 1950-51', 14, date '1951-03-20', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-03-20": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:24053', 'ABC 1950-51', 15, date '1951-03-27', 'day', '3700 Pounds Of Diving Equipment', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1951-03-27": 6}, "title": {"3700 Pounds Of Diving Equipment": 2, "Off to the South Seas (Destination Tahiti)": 2}}'::jsonb, '{"title": {"Off to the South Seas (Destination Tahiti)": ["otrr"]}}'::jsonb, 'contested'),
  ('haendiges:ep16', 'ABC 1950-51', 16, date '1951-04-03', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-04-03": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep17', 'ABC 1950-51', 17, date '1951-04-10', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-04-10": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep18', 'ABC 1950-51', 18, date '1951-04-17', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-04-17": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep19', 'ABC 1950-51', 19, date '1951-04-24', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-04-24": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep20', 'ABC 1950-51', 20, date '1951-05-01', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-05-01": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep21', 'ABC 1950-51', 21, date '1951-05-08', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-05-08": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep22', 'ABC 1950-51', 22, date '1951-05-15', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-05-15": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep23', 'ABC 1950-51', 23, date '1951-05-22', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-05-22": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep24', 'ABC 1950-51', 24, date '1951-05-29', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-05-29": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep25', 'ABC 1950-51', 25, date '1951-06-14', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-06-14": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep26', 'ABC 1950-51', 26, date '1951-06-21', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-06-21": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep27', 'ABC 1950-51', 27, date '1951-06-28', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-06-28": 4}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('network-logs:ucsb-pamss185-1951-07-05', 'ABC 1950-51', 28, date '1951-07-05', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-07-05": 8}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('network-logs:ucsb-pamss185-1951-07-12', 'ABC 1950-51', 29, date '1951-07-12', 'day', 'The Empty Suit Case', null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-07-12": 8}, "title": {"The Empty Suit Case": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('network-logs:ucsb-pamss185-1951-07-19', 'ABC 1950-51', 30, date '1951-07-19', 'day', 'The Ming Llama', null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-07-19": 8}, "title": {"The Ming Llama": 4}}'::jsonb, '{}'::jsonb, 'agreed');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from i_fly_anything_re r join i_fly_anything_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'i-fly-anything' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join i_fly_anything_ep x on x.key = t.episode_key
            where s.slug = 'i-fly-anything' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists i_fly_anything_map;
create temp table i_fly_anything_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'i-fly-anything' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from i_fly_anything_ep x join i_fly_anything_map m on m.key = x.key cross join crv.show s
 where s.slug = 'i-fly-anything' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists i_fly_anything_alt;
create temp table i_fly_anything_alt (key text, title text) on commit drop;
insert into i_fly_anything_alt values
  ('goldindex:24053', 'Off to the South Seas (Destination Tahiti)');
insert into crv.episode_title (episode_id, title, title_type_id, notes)
select m.episode_id, a.title, 1, 'Title used by another source (research vote).' from i_fly_anything_alt a join i_fly_anything_map m on m.key = a.key
 where not exists (select 1 from crv.episode_title t where t.episode_id = m.episode_id and lower(t.title) = lower(a.title))
   and not exists (select 1 from crv.episode e where e.episode_id = m.episode_id and lower(e.title) = lower(a.title));
drop table if exists i_fly_anything_np;
create temp table i_fly_anything_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into i_fly_anything_np values
  ('Jay Arlen', 'Jay', null, 'Arlen', null),
  ('Cy Fisher', 'Cy', null, 'Fisher', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the I Fly Anything research log (V0115).'
  from i_fly_anything_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists i_fly_anything_npid;
create temp table i_fly_anything_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from i_fly_anything_np n;
drop table if exists i_fly_anything_cr;
create temp table i_fly_anything_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into i_fly_anything_cr values
  ('goldindex:88541', 10237, 'actor', 1, '{}'::text[]),
  ('goldindex:88541', 361, 'actor', 2, '{}'::text[]),
  ('goldindex:88541', 796, 'actor', 3, '{}'::text[]),
  ('goldindex:88541', 13709, 'writer', 4, '{}'::text[]),
  ('goldindex:88541', 4719, 'director', 5, '{}'::text[]),
  ('goldindex:88541', 11952, 'producer', 6, '{}'::text[]),
  ('goldindex:88541', (select person_id from i_fly_anything_npid where full_name = 'Cy Fisher'), 'producer', 7, '{}'::text[]),
  ('goldindex:88541', 9369, 'writer', 8, '{}'::text[]),
  ('goldindex:88541', 3129, 'music', 9, '{}'::text[]),
  ('goldindex:88541', 14044, 'announcer', 10, '{}'::text[]),
  ('goldindex:24053', 10237, 'actor', 1, '{}'::text[]),
  ('goldindex:24053', 361, 'actor', 2, '{}'::text[]),
  ('goldindex:24053', 3129, 'music', 3, '{}'::text[]),
  ('goldindex:24053', 796, 'announcer', 4, '{}'::text[]),
  ('goldindex:24053', 11952, 'producer', 5, '{}'::text[]),
  ('goldindex:24053', (select person_id from i_fly_anything_npid where full_name = 'Cy Fisher'), 'producer', 6, '{}'::text[]),
  ('goldindex:24053', 370, 'writer', 7, '{}'::text[]),
  ('goldindex:24053', 4719, 'director', 8, '{}'::text[]),
  ('goldindex:24053', 14044, 'announcer', 9, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from i_fly_anything_cr c join i_fly_anything_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists i_fly_anything_ch;
create temp table i_fly_anything_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from i_fly_anything_cr c join i_fly_anything_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from i_fly_anything_ch x cross join crv.show s where s.slug = 'i-fly-anything'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'i-fly-anything' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from i_fly_anything_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from i_fly_anything_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists i_fly_anything_sc;
create temp table i_fly_anything_sc (person_id bigint, role text, notes text) on commit drop;
insert into i_fly_anything_sc values
  (10237, 'actor', 'As Dockery Crane; in 2 logged episodes (1951)'),
  (796, 'actor', 'As Buzz; in 1 logged episode (1951)'),
  (361, 'actor', 'As June, Crane''s secretary; in 2 logged episodes (1951)'),
  (55, 'actor', null),
  (208, 'actor', null),
  (14044, 'announcer', 'In 2 logged episodes (1951)'),
  ((select person_id from i_fly_anything_npid where full_name = 'Jay Arlen'), 'announcer', null),
  (3129, 'music', 'In 2 logged episodes (1951)'),
  (14116, 'music', null),
  (4719, 'director', 'In 2 logged episodes (1951)'),
  (9369, 'writer', 'In 1 logged episode (1951)'),
  (13709, 'writer', 'In 1 logged episode (1951)'),
  (370, 'writer', 'In 1 logged episode (1951)'),
  (11952, 'producer', 'In 2 logged episodes (1951)'),
  ((select person_id from i_fly_anything_npid where full_name = 'Cy Fisher'), 'producer', 'In 2 logged episodes (1951)'),
  (796, 'announcer', 'In 1 logged episode (1951)'),
  (5322, 'director', null);
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from i_fly_anything_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'i-fly-anything' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join i_fly_anything_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from i_fly_anything_ep x join i_fly_anything_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists i_fly_anything_rv;
create temp table i_fly_anything_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into i_fly_anything_rv values
  ('goldindex:88541', 'title differs', '1951-01-30: ''A Date With Death'' or ''Date With Death Matter''?', 'A Date With Death (RadioGOLDINdex; also your file name)', 'A Date With Death (RadioGOLDINdex); Date With Death Matter (Haendiges)'),
  ('goldindex:24053', 'title differs', '1951-03-27 (RadioGOLDINdex untitled; Tahiti pearl-diving plot): ''3700 Pounds Of Diving Equipment'' or ''Off to the South Seas (Destination Tahiti)''? Both look like collectors'' descriptive titles.', '3700 Pounds Of Diving Equipment; OTRR title loaded as an alternate title', '3700 Pounds Of Diving Equipment (Haendiges); Off to the South Seas (Destination Tahiti) (OTRR)'),
  ('haendiges:ep05', 'airdate differs', 'OTRR puts ''Date With Death'' (and its * survival mark) on 1950-12-27, noting RadioGOLDINdex has 1951-01-30; Haendiges, RadioGOLDINdex and your file put the surviving ''Date With Death'' on 1951-01-30. Is the 1950-12-27 entry a misdating?', 'yes (majority): episode 5 (1950-12-27) loaded untitled, survival unknown like the other lost broadcasts; title and survival belong to 1951-01-30; two recordings survive', 'misdating (Haendiges, RadioGOLDINdex, your file); 1950-12-27 (OTRR)'),
  (null, 'person name', 'Abe Guiness (RadioGOLDINdex writer, 1 record) = Abe Ginniss (Dunning, Wikipedia; on file 13709)? Treated as a misspelling, not an alias.', 'mapped to 13709 Abe Ginniss, no alias', 'same person, misspelling; different person'),
  ('goldindex:24053', 'uncertain credit', 'George Fenneman is tagged announcer on one RadioGOLDINdex record (1951-03-27) besides playing Buzz. Keep the Announcer credit?', 'kept (announcer on that one record, actor as Buzz)', 'keep; drop the announcer credit'),
  (null, 'person name', 'Dunning p.352 support cast ''Eddie Marr'': the OCR text of the page reads ''Eddie Man''; it was read as Eddie Marr (208). Please check the printed page.', 'Eddie Marr (208), show credit as actor', 'Eddie Marr; another name (check printed Dunning p.352)'),
  (null, 'possible duplicate person', 'Announcer ''Jay Arlen'' (Dunning p.352 and Wikipedia) vs Jan Arlen on file (4876, an actor in Barrie Craig). Same person?', 'new person Jay Arlen (announcer)', 'new Jay Arlen; map to Jan Arlen 4876'),
  (null, 'person name', 'Producer ''Cy Fisher'' (RadioGOLDINdex, 2 records) or ''Sy Fisher'' (Wikipedia)? Neither is on file; both spellings were loaded as one new person.', 'new person Cy Fisher (RadioGOLDINdex spelling, more records); Sy Fisher mapped to him', 'Cy Fisher (RadioGOLDINdex); Sy Fisher (Wikipedia)');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: I Fly Anything', v.category, null, v.taken, v.options, v.question
  from i_fly_anything_rv v cross join crv.show s left join i_fly_anything_map m on m.key = v.key
 where s.slug = 'i-fly-anything'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: I Fly Anything');
do $$ declare missing int; begin
  select count(*) into missing from i_fly_anything_ep x where not exists (select 1 from i_fly_anything_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0115: % episodes did not load', missing; end if;
  select count(*) into missing from i_fly_anything_cr c join i_fly_anything_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0115: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'i-fly-anything', 'V0115 episode log loaded');

commit;
