-- V0117: Sky King episode log, cast and crew (from crv.research)
--
-- 61 episodes (59 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- goldindex, haendiges, network-logs, otrr, walter, wikipedia.
-- 2 rows left out, 1 merged (crv.research shows/sky-king/load.json gives each reason).
-- 19 episode credits, 4 new people, 17 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. 48 of the contested facts come from one cause: OTRR's 1948-50 titles are the
--   UMD Library of American Broadcasting script folders (Box 5) in folder order, each given the next folder's
--   date. The stated default was taken: UMD (dated script catalogue, broadcast weight 4) wins every one, OTRR's
--   values stay as dissent, and this is ONE review item. OTRR's leftover row 'Attack With The Silent Gun'
--   (1949-01-21) is the same script as UMD folder 71 (1949-01-11) and is merged into it; OTRR's correct spellings
--   fix two UMD catalogue typos (Blue Streak, My Memory Forgets) and 'Theif' is corrected to Thief. The untitled
--   UMD script of 1950-05-31 stays untitled (OTRR's 'The Night Raiders' there is the shift). OTRR's undated
--   'Danger On The Roaring River' is a 1935 Sinclair Minstrels script and RadioGOLDINdex 88410 names no Sky King
--   character: both are left out, on review. The five other contested facts are 2-2 title ties between Haendiges
--   and OTRR (log weight, separate families): the resolver's Haendiges reading was kept (with 'Pearles' corrected
--   to Pearls) and OTRR's titles, which your files also use, are loaded as alternate titles. Undated episodes (The
--   Battle for Oil, The Black Circle) load unnumbered.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'sky-king' and is_active) then raise exception 'V0117: show sky-king not found'; end if; end $$;

drop table if exists sky_king_src;
create temp table sky_king_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into sky_king_src values
  ('dunning', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998): Sky King', 5, null),
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): Sky King', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): Sky King', 4, 'https://www.otrsite.com/logs/'),
  ('jackfrench-aviators', 'Jack French, ''Keep ''Em Flying: Radio Aviators'' (1997, otrsite.com articles): Sky King', 4, 'https://otrsite.com/articles/artjf005.html'),
  ('network-logs', 'Network program logs and dated scripts: Sky King', 6, null),
  ('otrdownloads', 'oldtimeradiodownloads.com (RadioGOLDINdex notes): Sky King', 4, 'https://www.oldtimeradiodownloads.com/'),
  ('otrr', 'Old Time Radio Researchers (OTRR) logs and certified sets: Sky King', 4, 'https://www.otrr.org/'),
  ('walter', 'Walter''s collection (D:\OTR): Sky King', 3, null),
  ('wikipedia', 'Wikipedia: Sky King', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/sky-king).'
  from sky_king_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists sky_king_ep;
create temp table sky_king_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into sky_king_ep values
  ('goldindex:24880', 1, 'Prince Aron-Sibi', date '1947-06-30', 'day', 1, true, false, date '1947-06-30', 'ABC 15m serial', null, 'contested', 'goldindex:24880 haendiges:84539A1 otrr:otrr-2'),
  ('goldindex:17630', 2, 'In The Land Of The Diamond Scarab', date '1947-07-14', 'day', 1, true, false, date '1947-07-14', 'ABC 15m serial', null, 'contested', 'goldindex:17630 haendiges:84539A2 otrr:otrr-3 walter:walter-1'),
  ('goldindex:24881', 3, 'The Snodgrass Pearls', date '1947-07-23', 'day', 1, true, false, date '1947-07-23', 'ABC 15m serial', null, 'contested', 'goldindex:24881 haendiges:84539B1 otrr:otrr-4'),
  ('goldindex:24882', 4, 'The Pearl Necklace', date '1947-07-31', 'day', 1, true, false, date '1947-07-31', 'ABC 15m serial', null, 'contested', 'goldindex:24882 haendiges:84539B2 otrr:otrr-5 walter:walter-2'),
  ('network-logs:umd-box5-f44', 5, 'The Mystery of the Vanishing Pearls', date '1947-08-22', 'day', 1, null, false, date '1947-08-22', 'ABC 15m serial', null, 'single-source', 'network-logs:umd-box5-f44'),
  ('goldindex:10946', 6, 'Mountain Detour', date '1947-11-02', 'day', 1, true, false, date '1947-11-02', 'ABC 30m', null, 'agreed', 'goldindex:10946 otrr:otrr-1 wikipedia:wp-1'),
  ('goldindex:13287', 7, 'A Message In Code', date '1947-12-04', 'day', 1, true, false, date '1947-12-04', 'ABC 30m', null, 'agreed', 'goldindex:13287 haendiges:84540B otrr:otrr-6 walter:walter-3'),
  ('network-logs:umd-box5-f45', 8, 'Mystery on Mesa Blanca', date '1948-06-10', 'day', 1, null, false, date '1948-06-10', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f45 otrr:otrr-7'),
  ('network-logs:umd-box5-f46', 9, 'The Rainmakers Magic', date '1948-06-18', 'day', 1, null, false, date '1948-06-18', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f46 otrr:otrr-8'),
  ('network-logs:umd-box5-f47', 10, 'Danger Rides at the Rodeo', date '1948-06-28', 'day', 1, null, false, date '1948-06-28', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f47 otrr:otrr-9'),
  ('network-logs:umd-box5-f48', 11, 'The Lobster Claw', date '1948-07-08', 'day', 1, null, false, date '1948-07-08', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f48 otrr:otrr-10'),
  ('network-logs:umd-box5-f49', 12, 'Search for the Teakwood Chest', date '1948-07-16', 'day', 1, null, false, date '1948-07-16', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f49 otrr:otrr-11'),
  ('network-logs:umd-box5-f50', 13, 'Blue Streak Across the Border', date '1948-07-22', 'day', 1, null, false, date '1948-07-22', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f50 otrr:otrr-12'),
  ('network-logs:umd-box5-f51', 14, 'Disaster Walks Underground', date '1948-08-03', 'day', 1, null, false, date '1948-08-03', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f51 otrr:otrr-13'),
  ('network-logs:umd-box5-f52', 15, 'Destruction on Wheels', date '1948-08-17', 'day', 1, null, false, date '1948-08-17', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f52 otrr:otrr-14'),
  ('network-logs:umd-box5-f53', 16, 'Mystery Under Roaring River', date '1948-08-23', 'day', 1, null, false, date '1948-08-23', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f53 otrr:otrr-15'),
  ('network-logs:umd-box5-f54', 17, 'Man Hunt in Skull Creek Valley', date '1948-08-31', 'day', 1, null, false, date '1948-08-31', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f54 otrr:otrr-16'),
  ('network-logs:umd-box5-f55', 18, 'Peril on the Highline', date '1948-09-07', 'day', 1, null, false, date '1948-09-07', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f55 otrr:otrr-17'),
  ('network-logs:umd-box5-f56', 19, 'Medical Mission to Devil''s Mesa', date '1948-09-13', 'day', 1, null, false, date '1948-09-13', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f56 otrr:otrr-18'),
  ('network-logs:umd-box5-f57', 20, 'The Man with the Bamboo Cane', date '1948-09-17', 'day', 1, null, false, date '1948-09-17', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f57 otrr:otrr-19'),
  ('network-logs:umd-box5-f58', 21, 'The Clue', date '1948-09-23', 'day', 1, null, false, date '1948-09-23', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f58 otrr:otrr-20'),
  ('network-logs:umd-box5-f59', 22, 'Meeting at Midnight', date '1948-09-30', 'day', 1, null, false, date '1948-09-30', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f59 otrr:otrr-21'),
  ('network-logs:umd-box5-f60', 23, 'Disaster Canyon', date '1948-10-07', 'day', 1, null, false, date '1948-10-07', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f60 otrr:otrr-22'),
  ('network-logs:umd-box5-f61', 24, 'The Post Card Heiress', date '1948-10-19', 'day', 1, null, false, date '1948-10-19', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f61 otrr:otrr-23'),
  ('network-logs:umd-box5-f62', 25, 'Nine Perilous Flights', date '1948-10-25', 'day', 1, null, false, date '1948-10-25', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f62 otrr:otrr-24'),
  ('network-logs:umd-box5-f63', 26, 'The Final Clue', date '1948-11-01', 'day', 1, null, false, date '1948-11-01', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f63 otrr:otrr-25'),
  ('network-logs:umd-box5-f64', 27, 'The Dead Ringer', date '1948-11-22', 'day', 1, null, false, date '1948-11-22', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f64 otrr:otrr-26'),
  ('network-logs:umd-box5-f65', 28, 'Battle at Sawmill', date '1948-11-30', 'day', 1, null, false, date '1948-11-30', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f65 otrr:otrr-27'),
  ('network-logs:umd-box5-f66', 29, 'The Riddle of the Lost Loot', date '1948-12-06', 'day', 1, null, false, date '1948-12-06', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f66 otrr:otrr-28'),
  ('network-logs:umd-box5-f67', 30, 'Ambush in Miracle Pass', date '1948-12-14', 'day', 1, null, false, date '1948-12-14', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f67 otrr:otrr-29'),
  ('network-logs:umd-box5-f68', 31, 'The Battle of the Twenty Ton Cats', date '1948-12-20', 'day', 1, null, false, date '1948-12-20', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f68 otrr:otrr-30'),
  ('network-logs:umd-box5-f69', 32, 'The Evidence in Wax', date '1948-12-28', 'day', 1, null, false, date '1948-12-28', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f69 otrr:otrr-31'),
  ('network-logs:umd-box5-f70', 33, 'The Listener', date '1949-01-03', 'day', 1, null, false, date '1949-01-03', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f70 otrr:otrr-32'),
  ('network-logs:umd-box5-f71', 34, 'Attack with the Silent Gun', date '1949-01-11', 'day', 1, null, false, date '1949-01-11', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f71 otrr:otrr-33 otrr:otrr-34'),
  ('network-logs:umd-box5-f72', 35, 'Nine Secret Steps', date '1949-01-21', 'day', 1, null, false, date '1949-01-21', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f72 otrr:otrr-35'),
  ('network-logs:umd-box5-f73', 36, 'The Tree House People', date '1949-01-24', 'day', 1, null, false, date '1949-01-24', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f73 otrr:otrr-36'),
  ('network-logs:umd-box5-f74', 37, 'The Fires of Ogalar', date '1949-01-31', 'day', 1, null, false, date '1949-01-31', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f74 otrr:otrr-37'),
  ('network-logs:umd-box5-f75', 38, 'The Laughing Bandit', date '1949-02-07', 'day', 1, null, false, date '1949-02-07', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f75 otrr:otrr-38'),
  ('network-logs:umd-box5-f76', 39, 'The Tiger Clawed Gang', date '1949-02-14', 'day', 1, null, false, date '1949-02-14', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f76 otrr:otrr-39'),
  ('network-logs:umd-box5-f77', 40, 'Showdown in Phantom Canyon', date '1949-02-22', 'day', 1, null, false, date '1949-02-22', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f77 otrr:otrr-40'),
  ('network-logs:umd-box5-f78', 41, 'The Comet Racer', date '1949-03-08', 'day', 1, null, false, date '1949-03-08', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f78 otrr:otrr-41'),
  ('network-logs:umd-box5-f79', 42, 'The Weaver''s Ghost', date '1949-03-15', 'day', 1, null, false, date '1949-03-15', 'ABC 30m', null, 'single-source', 'network-logs:umd-box5-f79'),
  ('network-logs:umd-box5-f80', 43, 'The Four Point Star', date '1949-03-24', 'day', 1, null, false, date '1949-03-24', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f80 otrr:otrr-42'),
  ('network-logs:umd-box5-f81', 44, 'Peril on the Border', date '1949-03-31', 'day', 1, null, false, date '1949-03-31', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f81 otrr:otrr-43'),
  ('network-logs:umd-box5-f82', 45, 'The Man From Shark Tooth Key', date '1949-04-08', 'day', 1, null, false, date '1949-04-08', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f82 otrr:otrr-44'),
  ('network-logs:umd-box5-f83', 46, 'The Leap for Life', date '1949-04-15', 'day', 1, null, false, date '1949-04-15', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f83 otrr:otrr-45'),
  ('network-logs:umd-box5-f84', 47, 'The Whistling Thief', date '1949-04-22', 'day', 1, null, false, date '1949-04-22', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f84 otrr:otrr-46'),
  ('network-logs:umd-box5-f85', 48, 'Fire Under Water', date '1949-04-28', 'day', 1, null, false, date '1949-04-28', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f85 otrr:otrr-47'),
  ('network-logs:umd-box5-f86', 49, 'My Memory Forgets', date '1949-05-16', 'day', 1, null, false, date '1949-05-16', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f86 otrr:otrr-48'),
  ('network-logs:umd-box5-f87', 50, 'The Phantom Highjacker', date '1949-05-24', 'day', 1, null, false, date '1949-05-24', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f87 otrr:otrr-49'),
  ('network-logs:umd-box5-f88', 51, 'The Highline Flyer', date '1949-06-16', 'day', 1, null, false, date '1949-06-16', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f88 otrr:otrr-50'),
  ('network-logs:umd-box5-f89', 52, 'Peril Rides the Cattle Train', date '1949-07-26', 'day', 1, null, false, date '1949-07-26', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f89 otrr:otrr-51'),
  ('network-logs:umd-box5-f90', 53, 'The Mystery Clouds', date '1949-08-04', 'day', 1, null, false, date '1949-08-04', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f90 otrr:otrr-52'),
  ('network-logs:umd-box5-f91', 54, 'The Puzzle in a Blue Envelope', date '1949-08-11', 'day', 1, null, false, date '1949-08-11', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f91 otrr:otrr-53'),
  ('network-logs:umd-box5-f92', 55, 'The Whip', date '1949-08-23', 'day', 1, null, false, date '1949-08-23', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f92 otrr:otrr-54'),
  ('network-logs:umd-box5-f93', 56, 'The Night Raiders', date '1949-08-30', 'day', 1, null, false, date '1949-08-30', 'ABC 30m', null, 'contested', 'network-logs:umd-box5-f93 otrr:otrr-55'),
  ('network-logs:umd-box5-f94', 57, null, date '1950-05-31', 'day', 1, null, false, date '1950-05-31', 'ABC 30m', null, 'agreed', 'network-logs:umd-box5-f94 otrr:otrr-56'),
  ('goldindex:52932', 58, 'The Lady Sheriff', date '1951-04-12', 'day', 1, true, false, date '1951-04-12', 'Mutual 30m', null, 'agreed', 'goldindex:52932 haendiges:84540A otrr:otrr-58 walter:walter-4'),
  ('goldindex:64555', 59, 'The Mark Of El Diablo', date '1951-04-17', 'day', 1, true, false, date '1951-04-17', 'Mutual 30m', null, 'agreed', 'goldindex:64555 haendiges:9078B3 otrr:otrr-59 walter:walter-5'),
  ('network-logs:umd-box5-f42', null, 'The Battle for Oil', null, null, 1, null, false, null, null, null, 'agreed', 'network-logs:umd-box5-f42 otrr:otrr-61'),
  ('goldindex:63687', null, 'The Black Circle', null, null, 1, true, false, null, null, null, 'contested', 'goldindex:63687 otrr:otrr-57 walter:walter-6');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "ABC 15m serial", "from": "1946-10-28", "to": "1947-08-29", "notes": "Dunning p.636: ABC, 15m weekdays at 5:15, Swift. A daily serial \"for most of a year\" before ABC turned it into self-contained half-hours."}, {"label": "ABC 30m", "from": "1947-09-02", "to": "1950-06-02", "notes": "Dunning p.636: ABC 30m two and three times a week on alternate weeks at 5:30, sharing the slot with Jack Armstrong; with The Sea Hound in summer 1948; Peter Pan Peanut Butter. Montana Labor News 1949-03-10 listing: 5:30 Sky King, \"above alternates weekly\". UMD scripts run through 1949-08-30 and one on 1950-05-31."}, {"label": "Mutual 30m", "from": "1950-09-12", "to": "1954-06-03", "notes": "Dunning p.636: Mutual, 30m twice a week at 5:30, Derby Foods for Peter Pan. oldtimeradiodownloads splits it at a summer break (to 1953-06-11; from 1953-09-14). The TV series (NBC/ABC from 1951, Kirby Grant) is a separate production, out of scope."}]',
       'shows/sky-king/dossier.md', 9, 'Self-contained half-hours from 1947-09; only the 1946-47 run is a serial (chapter titles from logs, no numbers). Robert M. Burtt and Wilfred G. Moore created the series (Wikipedia, Jack French); Roy Winsor wrote the story it was based on (Wikipedia). RadioGOLDINdex program name Sky King only.'
  from crv.show s where s.slug = 'sky-king' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'sky-king' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists sky_king_re;
create temp table sky_king_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into sky_king_re values
  ('goldindex:24880', 'ABC 15m serial', 1, date '1947-06-30', 'day', 'Prince Aron-Sibi', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1947-06-30": 6}, "title": {"Prince Aron-Sibi": 2, "Prince Aron Zibi": 2}}'::jsonb, '{"title": {"Prince Aron Zibi": ["otrr"]}}'::jsonb, 'contested'),
  ('goldindex:17630', 'ABC 15m serial', 2, date '1947-07-14', 'day', 'In The Land Of The Diamond Scarab', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1947-07-14": 6}, "title": {"In The Land Of The Diamond Scarab": 2, "Land Of The Diamond Scarab": 2, "Army of Blue Men": 2}}'::jsonb, '{"title": {"Land Of The Diamond Scarab": ["haendiges"], "Army of Blue Men": ["otrr"]}}'::jsonb, 'contested'),
  ('goldindex:24881', 'ABC 15m serial', 3, date '1947-07-23', 'day', 'The Snodgrass Pearls', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1947-07-23": 6}, "title": {"The Snodgrass Pearles": 2, "The Stolen Pearls": 2}}'::jsonb, '{"title": {"The Stolen Pearls": ["otrr"]}}'::jsonb, 'contested'),
  ('goldindex:24882', 'ABC 15m serial', 4, date '1947-07-31', 'day', 'The Pearl Necklace', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1947-07-31": 6}, "title": {"The Pearl Necklace": 2, "Capture of the Pearl Thief": 2}}'::jsonb, '{"title": {"Capture of the Pearl Thief": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f44', 'ABC 15m serial', 5, date '1947-08-22', 'day', 'The Mystery of the Vanishing Pearls', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-08-22": 4}, "title": {"The Mystery of the Vanishing Pearls": 4}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:10946', 'ABC 30m', 6, date '1947-11-02', 'day', 'Mountain Detour', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1947-11-02": 4}, "title": {"Mountain Detour": 6}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:13287', 'ABC 30m', 7, date '1947-12-04', 'day', 'A Message In Code', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1947-12-04": 4}, "title": {"A Message In Code": 6}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('network-logs:umd-box5-f45', 'ABC 30m', 8, date '1948-06-10', 'day', 'Mystery on Mesa Blanca', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-06-10": 6}, "title": {"Mystery on Mesa Blanca": 4, "The Mystery Of The Vanishing Pearls": 2}}'::jsonb, '{"title": {"The Mystery Of The Vanishing Pearls": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f46', 'ABC 30m', 9, date '1948-06-18', 'day', 'The Rainmakers Magic', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-06-18": 6}, "title": {"The Rainmakers Magic": 4, "Mystery On Mesa Blanca": 2}}'::jsonb, '{"title": {"Mystery On Mesa Blanca": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f47', 'ABC 30m', 10, date '1948-06-28', 'day', 'Danger Rides at the Rodeo', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-06-28": 6}, "title": {"Danger Rides at the Rodeo": 4, "The Rainmakers Magic": 2}}'::jsonb, '{"title": {"The Rainmakers Magic": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f48', 'ABC 30m', 11, date '1948-07-08', 'day', 'The Lobster Claw', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-07-08": 6}, "title": {"The Lobster Claw": 4, "Danger Rides At The Rodeo": 2}}'::jsonb, '{"title": {"Danger Rides At The Rodeo": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f49', 'ABC 30m', 12, date '1948-07-16', 'day', 'Search for the Teakwood Chest', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-07-16": 6}, "title": {"Search for the Teakwood Chest": 4, "The Lobster Claw": 2}}'::jsonb, '{"title": {"The Lobster Claw": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f50', 'ABC 30m', 13, date '1948-07-22', 'day', 'Blue Streak Across the Border', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-07-22": 6}, "title": {"Blue Steak Across the Border": 4, "Search For The Teakwood Chest": 2}}'::jsonb, '{"title": {"Search For The Teakwood Chest": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f51', 'ABC 30m', 14, date '1948-08-03', 'day', 'Disaster Walks Underground', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-08-03": 6}, "title": {"Disaster Walks Underground": 4, "Blue Streak Across The Border": 2}}'::jsonb, '{"title": {"Blue Streak Across The Border": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f52', 'ABC 30m', 15, date '1948-08-17', 'day', 'Destruction on Wheels', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-08-17": 6}, "title": {"Destruction on Wheels": 4, "Disaster Walks Underground": 2}}'::jsonb, '{"title": {"Disaster Walks Underground": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f53', 'ABC 30m', 16, date '1948-08-23', 'day', 'Mystery Under Roaring River', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-08-23": 6}, "title": {"Mystery Under Roaring River": 4, "Destruction On Wheels": 2}}'::jsonb, '{"title": {"Destruction On Wheels": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f54', 'ABC 30m', 17, date '1948-08-31', 'day', 'Man Hunt in Skull Creek Valley', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-08-31": 6}, "title": {"Man Hunt in Skull Creek Valley": 4, "Mystery Under Roaring River": 2}}'::jsonb, '{"title": {"Mystery Under Roaring River": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f55', 'ABC 30m', 18, date '1948-09-07', 'day', 'Peril on the Highline', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-09-07": 6}, "title": {"Peril on the Highline": 4, "Manhunt In Skull Valley": 2}}'::jsonb, '{"title": {"Manhunt In Skull Valley": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f56', 'ABC 30m', 19, date '1948-09-13', 'day', 'Medical Mission to Devil''s Mesa', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-09-13": 6}, "title": {"Medical Mission to Devil''s Mesa": 4, "Peril On The Highline": 2}}'::jsonb, '{"title": {"Peril On The Highline": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f57', 'ABC 30m', 20, date '1948-09-17', 'day', 'The Man with the Bamboo Cane', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-09-17": 6}, "title": {"The Man with the Bamboo Cane": 4, "Medical Mission To Devil''s Mesa": 2}}'::jsonb, '{"title": {"Medical Mission To Devil''s Mesa": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f58', 'ABC 30m', 21, date '1948-09-23', 'day', 'The Clue', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-09-23": 6}, "title": {"The Clue": 4, "The Man With The Bamboo Cane": 2}}'::jsonb, '{"title": {"The Man With The Bamboo Cane": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f59', 'ABC 30m', 22, date '1948-09-30', 'day', 'Meeting at Midnight', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-09-30": 6}, "title": {"Meeting at Midnight": 4, "The Clue": 2}}'::jsonb, '{"title": {"The Clue": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f60', 'ABC 30m', 23, date '1948-10-07', 'day', 'Disaster Canyon', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-10-07": 6}, "title": {"Disaster Canyon": 4, "Meeting At Midnight": 2}}'::jsonb, '{"title": {"Meeting At Midnight": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f61', 'ABC 30m', 24, date '1948-10-19', 'day', 'The Post Card Heiress', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-10-19": 6}, "title": {"The Post Card Heiress": 4, "Disaster Canyon": 2}}'::jsonb, '{"title": {"Disaster Canyon": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f62', 'ABC 30m', 25, date '1948-10-25', 'day', 'Nine Perilous Flights', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-10-25": 6}, "title": {"Nine Perilous Flights": 4, "The Post Card Heiress": 2}}'::jsonb, '{"title": {"The Post Card Heiress": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f63', 'ABC 30m', 26, date '1948-11-01', 'day', 'The Final Clue', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-11-01": 6}, "title": {"The Final Clue": 4, "Nine Perilous Flights": 2}}'::jsonb, '{"title": {"Nine Perilous Flights": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f64', 'ABC 30m', 27, date '1948-11-22', 'day', 'The Dead Ringer', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-11-22": 6}, "title": {"The Dead Ringer": 4, "The Final Clue": 2}}'::jsonb, '{"title": {"The Final Clue": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f65', 'ABC 30m', 28, date '1948-11-30', 'day', 'Battle at Sawmill', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-11-30": 6}, "title": {"Battle at Sawmill": 4, "The Dead Ringer": 2}}'::jsonb, '{"title": {"The Dead Ringer": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f66', 'ABC 30m', 29, date '1948-12-06', 'day', 'The Riddle of the Lost Loot', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-12-06": 6}, "title": {"The Riddle of the Lost Loot": 4, "Battle At Sawmill": 2}}'::jsonb, '{"title": {"Battle At Sawmill": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f67', 'ABC 30m', 30, date '1948-12-14', 'day', 'Ambush in Miracle Pass', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-12-14": 6}, "title": {"Ambush in Miracle Pass": 4, "The Riddle Of The Lost Loot": 2}}'::jsonb, '{"title": {"The Riddle Of The Lost Loot": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f68', 'ABC 30m', 31, date '1948-12-20', 'day', 'The Battle of the Twenty Ton Cats', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-12-20": 6}, "title": {"The Battle of the Twenty Ton Cats": 4, "Ambush In Miracle Pass": 2}}'::jsonb, '{"title": {"Ambush In Miracle Pass": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f69', 'ABC 30m', 32, date '1948-12-28', 'day', 'The Evidence in Wax', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1948-12-28": 6}, "title": {"The Evidence in Wax": 4, "The Battle Of The Twenty Ton Cats": 2}}'::jsonb, '{"title": {"The Battle Of The Twenty Ton Cats": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f70', 'ABC 30m', 33, date '1949-01-03', 'day', 'The Listener', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-01-03": 6}, "title": {"The Listener": 4, "The Evidence In Wax": 2}}'::jsonb, '{"title": {"The Evidence In Wax": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f71', 'ABC 30m', 34, date '1949-01-11', 'day', 'Attack with the Silent Gun', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-01-11": 6}, "title": {"Attack with the Silent Gun": 4, "The Listener": 2}}'::jsonb, '{"title": {"The Listener": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f72', 'ABC 30m', 35, date '1949-01-21', 'day', 'Nine Secret Steps', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-01-21": 4, "1949-01-24": 2}, "title": {"Nine Secret Steps": 6}}'::jsonb, '{"air_date": {"1949-01-24": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f73', 'ABC 30m', 37, date '1949-01-24', 'day', 'The Tree House People', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-01-24": 4, "1949-01-31": 2}, "title": {"The Tree House People": 6}}'::jsonb, '{"air_date": {"1949-01-31": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f74', 'ABC 30m', 38, date '1949-01-31', 'day', 'The Fires of Ogalar', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-01-31": 4, "1949-02-07": 2}, "title": {"The Fires of Ogalar": 6}}'::jsonb, '{"air_date": {"1949-02-07": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f75', 'ABC 30m', 39, date '1949-02-07', 'day', 'The Laughing Bandit', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-02-07": 4, "1949-02-14": 2}, "title": {"The Laughing Bandit": 6}}'::jsonb, '{"air_date": {"1949-02-14": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f76', 'ABC 30m', 40, date '1949-02-14', 'day', 'The Tiger Clawed Gang', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-02-14": 4, "1949-02-22": 2}, "title": {"The Tiger Clawed Gang": 6}}'::jsonb, '{"air_date": {"1949-02-22": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f77', 'ABC 30m', 41, date '1949-02-22', 'day', 'Showdown in Phantom Canyon', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-02-22": 4, "1949-03-08": 2}, "title": {"Showdown in Phantom Canyon": 6}}'::jsonb, '{"air_date": {"1949-03-08": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f78', 'ABC 30m', 42, date '1949-03-08', 'day', 'The Comet Racer', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-03-08": 4, "1949-03-15": 2}, "title": {"The Comet Racer": 6}}'::jsonb, '{"air_date": {"1949-03-15": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f79', 'ABC 30m', 43, date '1949-03-15', 'day', 'The Weaver''s Ghost', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-03-15": 4}, "title": {"The Weaver''s Ghost": 4}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('network-logs:umd-box5-f80', 'ABC 30m', 44, date '1949-03-24', 'day', 'The Four Point Star', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-03-24": 6}, "title": {"The Four Point Star": 4, "The Weavers Ghost": 2}}'::jsonb, '{"title": {"The Weavers Ghost": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f81', 'ABC 30m', 45, date '1949-03-31', 'day', 'Peril on the Border', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-03-31": 6}, "title": {"Peril on the Border": 4, "The Four Point Star": 2}}'::jsonb, '{"title": {"The Four Point Star": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f82', 'ABC 30m', 46, date '1949-04-08', 'day', 'The Man From Shark Tooth Key', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-04-08": 6}, "title": {"The Man From Shark Tooth Key": 4, "Peril On The Border": 2}}'::jsonb, '{"title": {"Peril On The Border": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f83', 'ABC 30m', 47, date '1949-04-15', 'day', 'The Leap for Life', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-04-15": 6}, "title": {"The Leap for Life": 4, "The Man From SharkTooth Key": 2}}'::jsonb, '{"title": {"The Man From SharkTooth Key": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f84', 'ABC 30m', 48, date '1949-04-22', 'day', 'The Whistling Thief', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-04-22": 6}, "title": {"The Whistling Theif": 4, "The Leap  For Life": 2}}'::jsonb, '{"title": {"The Leap  For Life": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f85', 'ABC 30m', 49, date '1949-04-28', 'day', 'Fire Under Water', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-04-28": 6}, "title": {"Fire Under Water": 4, "The Whistling Theif": 2}}'::jsonb, '{"title": {"The Whistling Theif": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f86', 'ABC 30m', 50, date '1949-05-16', 'day', 'My Memory Forgets', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-05-16": 6}, "title": {"My Memory Forgerts": 4, "Fire Under Water": 2}}'::jsonb, '{"title": {"Fire Under Water": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f87', 'ABC 30m', 51, date '1949-05-24', 'day', 'The Phantom Highjacker', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-05-24": 6}, "title": {"The Phantom Highjacker": 4, "My Memory Forgets": 2}}'::jsonb, '{"title": {"My Memory Forgets": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f88', 'ABC 30m', 52, date '1949-06-16', 'day', 'The Highline Flyer', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-06-16": 6}, "title": {"The Highline Flyer": 4, "The Phantom Highjacker": 2}}'::jsonb, '{"title": {"The Phantom Highjacker": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f89', 'ABC 30m', 53, date '1949-07-26', 'day', 'Peril Rides the Cattle Train', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-07-26": 6}, "title": {"Peril Rides the Cattle Train": 4, "The Highline Flyer": 2}}'::jsonb, '{"title": {"The Highline Flyer": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f90', 'ABC 30m', 54, date '1949-08-04', 'day', 'The Mystery Clouds', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-08-04": 6}, "title": {"The Mystery Clouds": 4, "Peril Rides The Cattle Train": 2}}'::jsonb, '{"title": {"Peril Rides The Cattle Train": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f91', 'ABC 30m', 55, date '1949-08-11', 'day', 'The Puzzle in a Blue Envelope', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-08-11": 6}, "title": {"The Puzzle in a Blue Envelope": 4, "The Mystery Clouds": 2}}'::jsonb, '{"title": {"The Mystery Clouds": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f92', 'ABC 30m', 56, date '1949-08-23', 'day', 'The Whip', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-08-23": 6}, "title": {"The Whip": 4, "The Puzzle In A Blue Envelope": 2}}'::jsonb, '{"title": {"The Puzzle In A Blue Envelope": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f93', 'ABC 30m', 57, date '1949-08-30', 'day', 'The Night Raiders', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1949-08-30": 6}, "title": {"The Night Raiders": 4, "The Whip": 2}}'::jsonb, '{"title": {"The Whip": ["otrr"]}}'::jsonb, 'contested'),
  ('network-logs:umd-box5-f94', 'ABC 30m', 58, date '1950-05-31', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1950-05-31": 6}, "title": {"The Night Raiders": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:52932', 'Mutual 30m', 59, date '1951-04-12', 'day', 'The Lady Sheriff', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-04-12": 6}, "title": {"The Lady Sheriff": 6}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:64555', 'Mutual 30m', 60, date '1951-04-17', 'day', 'The Mark Of El Diablo', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1951-04-17": 6}, "title": {"The Mark Of El Diablo": 6}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('network-logs:umd-box5-f42', null, 61, null, null, 'The Battle for Oil', null, '{"status": "agreed"}'::jsonb, '{"air_date": {}, "title": {"The Battle for Oil": 6}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:63687', null, 62, null, null, 'The Black Circle', true, '{"status": "contested"}'::jsonb, '{"air_date": {}, "title": {"The Black Circle": 2, "The Black Circle (2)": 2}}'::jsonb, '{"title": {"The Black Circle (2)": ["otrr"]}}'::jsonb, 'contested');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from sky_king_re r join sky_king_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'sky-king' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join sky_king_ep x on x.key = t.episode_key
            where s.slug = 'sky-king' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists sky_king_map;
create temp table sky_king_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'sky-king' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from sky_king_ep x join sky_king_map m on m.key = x.key cross join crv.show s
 where s.slug = 'sky-king' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists sky_king_alt;
create temp table sky_king_alt (key text, title text) on commit drop;
insert into sky_king_alt values
  ('goldindex:17630', 'Army of Blue Men'),
  ('goldindex:24881', 'The Stolen Pearls'),
  ('goldindex:24882', 'Capture of the Pearl Thief');
insert into crv.episode_title (episode_id, title, title_type_id, notes)
select m.episode_id, a.title, 1, 'Title used by another source (research vote).' from sky_king_alt a join sky_king_map m on m.key = a.key
 where not exists (select 1 from crv.episode_title t where t.episode_id = m.episode_id and lower(t.title) = lower(a.title))
   and not exists (select 1 from crv.episode e where e.episode_id = m.episode_id and lower(e.title) = lower(a.title));
drop table if exists sky_king_np;
create temp table sky_king_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into sky_king_np values
  ('Beryl Vaughn', 'Beryl', null, 'Vaughn', null),
  ('Sidney Renthal', 'Sidney', null, 'Renthal', null),
  ('Dick Stenger', 'Dick', null, 'Stenger', null),
  ('Cliff Soubier', 'Cliff', null, 'Soubier', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the Sky King research log (V0117).'
  from sky_king_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists sky_king_npid;
create temp table sky_king_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from sky_king_np n;
drop table if exists sky_king_cr;
create temp table sky_king_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into sky_king_cr values
  ('goldindex:24880', 4750, 'announcer', 1, '{}'::text[]),
  ('goldindex:24882', 4750, 'announcer', 1, '{}'::text[]),
  ('goldindex:10946', 4750, 'announcer', 1, '{}'::text[]),
  ('goldindex:10946', 3380, 'actor', 2, '{}'::text[]),
  ('goldindex:10946', (select person_id from sky_king_npid where full_name = 'Beryl Vaughn'), 'actor', 3, '{}'::text[]),
  ('goldindex:10946', 14135, 'actor', 4, '{}'::text[]),
  ('goldindex:24881', 4750, 'announcer', 1, '{}'::text[]),
  ('goldindex:13287', 4750, 'announcer', 1, '{}'::text[]),
  ('goldindex:52932', 3273, 'actor', 1, '{}'::text[]),
  ('goldindex:52932', 2252, 'writer', 2, '{}'::text[]),
  ('goldindex:52932', 4750, 'actor', 3, '{}'::text[]),
  ('goldindex:52932', (select person_id from sky_king_npid where full_name = 'Sidney Renthal'), 'writer', 4, '{}'::text[]),
  ('goldindex:52932', 13838, 'actor', 5, '{}'::text[]),
  ('goldindex:52932', (select person_id from sky_king_npid where full_name = 'Beryl Vaughn'), 'actor', 6, '{}'::text[]),
  ('goldindex:52932', (select person_id from sky_king_npid where full_name = 'Dick Stenger'), 'writer', 7, '{}'::text[]),
  ('goldindex:64555', 4750, 'announcer', 1, '{}'::text[]),
  ('goldindex:64555', 13838, 'actor', 2, '{}'::text[]),
  ('goldindex:64555', 3273, 'actor', 3, '{}'::text[]),
  ('goldindex:64555', (select person_id from sky_king_npid where full_name = 'Beryl Vaughn'), 'actor', 4, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from sky_king_cr c join sky_king_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists sky_king_ch;
create temp table sky_king_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from sky_king_cr c join sky_king_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from sky_king_ch x cross join crv.show s where s.slug = 'sky-king'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'sky-king' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from sky_king_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from sky_king_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists sky_king_sc;
create temp table sky_king_sc (person_id bigint, role text, notes text) on commit drop;
insert into sky_king_sc values
  (13959, 'actor', 'As Schuyler (Sky) King'),
  (14135, 'actor', 'As Schuyler (Sky) King, Schuyler, Sky King; in 1 logged episode (1947)'),
  (13838, 'actor', 'As Sky King, Schuyler (Sky) King; in 2 logged episodes (1951)'),
  (11554, 'actor', 'As Schuyler (Sky) King, Sky King'),
  ((select person_id from sky_king_npid where full_name = 'Beryl Vaughn'), 'actor', 'As Penny; in 3 logged episodes (1947–1951)'),
  (3273, 'actor', 'As Clipper; in 2 logged episodes (1951)'),
  (3380, 'actor', 'As Clipper; in 1 logged episode (1947)'),
  (4750, 'announcer', 'In 6 logged episodes (1947–1951)'),
  (2252, 'writer', 'In 1 logged episode (1951)'),
  (4750, 'actor', 'In 1 logged episode (1951)'),
  ((select person_id from sky_king_npid where full_name = 'Sidney Renthal'), 'writer', 'In 1 logged episode (1951)'),
  ((select person_id from sky_king_npid where full_name = 'Dick Stenger'), 'writer', 'In 1 logged episode (1951)'),
  (14885, 'actor', 'As Penny'),
  (3158, 'writer', null),
  (13756, 'writer', null),
  ((select person_id from sky_king_npid where full_name = 'Cliff Soubier'), 'actor', 'As Sky King''s foreman'),
  (2018, 'writer', null),
  (393, 'writer', null);
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from sky_king_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'sky-king' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join sky_king_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from sky_king_ep x join sky_king_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists sky_king_rv;
create temp table sky_king_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into sky_king_rv values
  (null, 'title differs', 'OTRR''s 1948-50 Sky King titles are the UMD Library of American Broadcasting script folders (Box 5) in folder order, but each paired with the next folder''s date (shifted by one: UMD Vanishing Pearls 1947-08-22 / OTRR 1948-06-10, UMD''s Mesa Blanca date ... UMD Night Raiders 1949-08-30 / OTRR 1950-05-31). 48 contested titles and dates (1948-06-10 to 1949-08-30) follow from this one shift. Take UMD every time?', 'UMD title and date loaded for every folder, OTRR values kept as dissent. Follow-ons: OTRR-only row ''Attack With The Silent Gun'' 1949-01-21 merged into UMD folder 71 (1949-01-11, same title); UMD catalogue typos fixed from OTRR''s spelling of the same titles (''Blue Steak'' -> Blue Streak Across the Border, ''My Memory Forgerts'' -> My Memory Forgets) and ''The Whistling Theif'' (both sources) -> The Whistling Thief', 'UMD (dated script catalogue, weight 4); OTRR dates (log, weight 2, shifted copy)'),
  ('network-logs:umd-box5-f94', 'title differs', '1950-05-31: UMD has an untitled Sky King script; OTRR titles it ''The Night Raiders'', which UMD dates 1949-08-30 (the shift). Title of 1950-05-31?', 'untitled', 'untitled (UMD); The Night Raiders (OTRR, shifted)'),
  (null, 'not this show', 'OTRR ''Danger On The Roaring River'' (no date) is the Sinclair Minstrels script of 1935-02-25 (UMD Box 5 folder 41). Drop from the Sky King log?', 'left out (otrr:otrr-60 excluded)', 'drop; keep as an undated Sky King episode'),
  (null, 'not this show', 'RadioGOLDINdex 88410 (under Sky King, ABC net, undated, no title): ''River of Fire'', Jim and Barney to be sacrificed to the sun god, henchman of Dr. Shade. No Sky King character named. Is it Sky King?', 'left out (goldindex:88410 excluded) until a second source places it', 'leave out; load as an undated Sky King episode; it belongs to another serial'),
  ('network-logs:umd-box5-f42', 'airdate unknown', 'UMD folder 42 ''Sky King -- The Battle for Oil'' has only the collection dates (1925-1991); OTRR lists it undated too. Keep as an undated episode?', 'kept, undated and unnumbered', 'keep undated; drop'),
  (null, 'uncertain credit', 'Penny: Beryl Vaughn (Dunning, RadioGOLDINdex), Beryl Vaughan (Wikipedia), Beryle Vaughn (oldtimeradiodownloads), Bev Younger (Jack French). Who, and which spelling?', 'new person Beryl Vaughn, with Vaughan/Beryle Vaughn as misspellings of her (no alias); Bev Younger kept apart and mapped to Beverly Younger on file (14885, Chicago actress in Ma Perkins and Kitty Keene), also credited as Penny', 'Beryl Vaughn only; both (cast change); Bev Younger only (Jack French)'),
  (null, 'uncertain credit', 'Sky: Jack Lester, Roy Engel, Earl Nightingale, John Reed King ''variously'' (Dunning). Order and dates of the changes are in no saved source except Wikipedia ''beginning with Roy Engel''. Dates?', 'all four credited as Sky with no dates', 'no dates; dates from a further source'),
  (null, 'run', 'Mutual run: Dunning 1950-09-12 to 1954-06-03; oldtimeradiodownloads 1950-09-12 to 1953-06-11 and 1953-09-14 to 1954-06-03 (a summer break). Split the Mutual run?', 'one Mutual run (Dunning)', 'one run (Dunning); two runs (oldtimeradiodownloads)'),
  ('goldindex:24880', 'title differs', '1947-06-30 serial chapter: ''Prince Aron-Sibi'' or ''Prince Aron Zibi''? (RadioGOLDINdex plot spells the prince Arenzebebe.)', 'Prince Aron-Sibi (Haendiges)', 'Prince Aron-Sibi (Haendiges); Prince Aron Zibi (OTRR)'),
  ('goldindex:17630', 'title differs', '1947-07-14 serial chapter: ''In The Land Of The Diamond Scarab'' or ''Army of Blue Men''?', 'In The Land Of The Diamond Scarab; Army of Blue Men (also your file name) as an alternate title', 'In The Land Of The Diamond Scarab (RadioGOLDINdex); Land Of The Diamond Scarab (Haendiges); Army of Blue Men (OTRR)'),
  ('goldindex:24881', 'title differs', '1947-07-23 serial chapter: ''The Snodgrass Pearles'' or ''The Stolen Pearls''?', 'The Snodgrass Pearls (Haendiges, ''Pearles'' read as a typo); The Stolen Pearls as an alternate title', 'The Snodgrass Pearles (Haendiges); The Stolen Pearls (OTRR)'),
  ('goldindex:24882', 'title differs', '1947-07-31 serial chapter: ''The Pearl Necklace'' or ''Capture of the Pearl Thief''?', 'The Pearl Necklace; Capture of the Pearl Thief (also your file name) as an alternate title', 'The Pearl Necklace (Haendiges); Capture of the Pearl Thief (OTRR)'),
  ('goldindex:63687', 'title differs', 'Undated ''The Black Circle'' (RadioGOLDINdex, your file) vs OTRR ''The Black Circle (2)'', dated 5x/xx/xx. Is this part 2 of a story, and is it from the Mutual years?', 'The Black Circle, undated and unnumbered, no run', 'The Black Circle; The Black Circle (2), Mutual 30m'),
  (null, 'person name', 'Clipper: ''Jack Bivens'' (Dunning, RadioGOLDINdex, Jack French, oldtimeradiodownloads) was mapped to Jack Bivans on file (3273, Chuck in Captain Midnight); only Wikipedia writes Bivans. Should the record be spelled Bivens?', 'mapped to 3273 Jack Bivans, record unchanged, no alias', 'keep Bivans; rename to Jack Bivens'),
  (null, 'possible duplicate person', 'Co-creator ''Wilfred Gibbs Moore'' (Wikipedia) / ''Willfred G. Moore'' (Jack French) was mapped to Bill Moore on file (13756, writer of The Air Adventures of Jimmy Allen; Dunning p.33 names the Jimmie Allen creators ''Bob Burtt and Bill Moore'', who went on to Captain Midnight). Same person? Robert M. Burtt / Robert Morris Burtt were mapped to Robert Burtt (3158).', 'mapped to 13756 Bill Moore (no alias, record unchanged)', 'same person (rename to Wilfred G. Moore, alias Bill Moore?); new person Wilfred Gibbs Moore'),
  ('goldindex:52932', 'uncertain credit', 'RadioGOLDINdex 52932 (1951-04-12, The Lady Sheriff) lists Mike Wallace with no role tag, so he loads as an actor there; on the other records he is the announcer. Announcer only?', 'loaded as listed (actor credit on 52932); the loader maps roles per role string, not per record', 'change to announcer; keep actor'),
  ('goldindex:63687', 'scope', '''The Black Circle'': RadioGOLDINdex''s plot (Marseilles) names no Sky King character - the reason ''River of Fire'' (88410) was left out. OTRR and your file back it. Is it Sky King?', 'Loaded as an undated Sky King episode.', 'keep | remove');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: Sky King', v.category, null, v.taken, v.options, v.question
  from sky_king_rv v cross join crv.show s left join sky_king_map m on m.key = v.key
 where s.slug = 'sky-king'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: Sky King');
do $$ declare missing int; begin
  select count(*) into missing from sky_king_ep x where not exists (select 1 from sky_king_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0117: % episodes did not load', missing; end if;
  select count(*) into missing from sky_king_cr c join sky_king_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0117: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'sky-king', 'V0117 episode log loaded');

commit;
