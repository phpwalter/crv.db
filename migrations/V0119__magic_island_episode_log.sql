-- V0119: Magic Island episode log, cast and crew (from crv.research)
--
-- 130 episodes (130 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- goldindex, haendiges, otrr-magic-island.
-- 0 rows left out, 0 merged (crv.research shows/magic-island/load.json gives each reason).
-- 56 episode credits, 0 new people, 2 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. No fact is contested: OTRR's titles are a copy of Haendiges (same family,
--   new_sources.tsv), RadioGOLDINdex has numbers and plots but no titles. All 130 chapters carry only the year
--   1936 (Haendiges), so broadcast order must follow the Haendiges/OTRR chapter number (1-130), which
--   RadioGOLDINdex's numbers 1-128 agree with; log.tsv's seq column is NOT in chapter order (the 2 Haendiges-only
--   chapters 129-130 come first). Survival is as RadioGOLDINdex has it (128 chapters); #129 and #130 are left
--   unknown although Wikipedia says the whole series survives.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'magic-island' and is_active) then raise exception 'V0119: show magic-island not found'; end if; end $$;

drop table if exists magic_island_src;
create temp table magic_island_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into magic_island_src values
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): Magic Island', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): Magic Island', 4, 'https://www.otrsite.com/logs/'),
  ('otrr-magic-island', 'otrr-magic-island: Magic Island', 4, null),
  ('wikipedia', 'Wikipedia: Magic Island', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/magic-island).'
  from magic_island_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists magic_island_ep;
create temp table magic_island_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into magic_island_ep values
  ('goldindex:25327', 1, 'Jerry Hall''s Proposal', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25327 haendiges:hg-1 otrr-magic-island:otrr-1'),
  ('goldindex:25328', 2, 'Leaving L.A. For Strange Magic Island In South Seas', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25328 haendiges:hg-2 otrr-magic-island:otrr-2'),
  ('goldindex:25329', 3, 'Strange Windstorm', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25329 haendiges:hg-3 otrr-magic-island:otrr-3'),
  ('goldindex:25330', 4, 'Strange Bank Of Fog', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25330 haendiges:hg-4 otrr-magic-island:otrr-4'),
  ('goldindex:25331', 5, 'Tex Bradford Prepares His Straightascope', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25331 haendiges:hg-5 otrr-magic-island:otrr-5'),
  ('goldindex:25332', 6, 'Island In The Viewer', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25332 haendiges:hg-6 otrr-magic-island:otrr-6'),
  ('goldindex:25333', 7, 'Pulled By A Magnetic Force', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25333 haendiges:hg-7 otrr-magic-island:otrr-7'),
  ('goldindex:25334', 8, 'Joan Is Found On Euclidia', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25334 haendiges:hg-8 otrr-magic-island:otrr-8'),
  ('goldindex:25335', 9, 'G-47 Uses His Ray Gun', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25335 haendiges:hg-9 otrr-magic-island:otrr-9'),
  ('goldindex:25336', 10, 'False Radio Message', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25336 haendiges:hg-10 otrr-magic-island:otrr-10'),
  ('goldindex:25337', 11, 'Island Secrets', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25337 haendiges:hg-11 otrr-magic-island:otrr-11'),
  ('goldindex:25338', 12, 'Last Radio Message From Magic Island', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25338 haendiges:hg-12 otrr-magic-island:otrr-12'),
  ('goldindex:25339', 13, 'Joan Stays On The Yacht', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25339 haendiges:hg-13 otrr-magic-island:otrr-13'),
  ('goldindex:25340', 14, 'The Cloth Factory On The Island', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25340 haendiges:hg-14 otrr-magic-island:otrr-14'),
  ('goldindex:25341', 15, 'Staged Escape Attempt', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25341 haendiges:hg-15 otrr-magic-island:otrr-15'),
  ('goldindex:25342', 16, 'Soundproof Seaweed Cloth', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25342 haendiges:hg-16 otrr-magic-island:otrr-16'),
  ('goldindex:25343', 17, 'Homing Pidgeon', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25343 haendiges:hg-17 otrr-magic-island:otrr-17'),
  ('goldindex:25344', 18, 'Pidgeons Released', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25344 haendiges:hg-18 otrr-magic-island:otrr-18'),
  ('goldindex:25345', 19, 'The Secret Formula', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25345 haendiges:hg-19 otrr-magic-island:otrr-19'),
  ('goldindex:25346', 20, 'G-47 Has The Pidgeon & Formula', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25346 haendiges:hg-20 otrr-magic-island:otrr-20'),
  ('goldindex:25347', 21, 'A Different Formula', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25347 haendiges:hg-21 otrr-magic-island:otrr-21'),
  ('goldindex:25348', 22, 'Trapped In An Elevator', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25348 haendiges:hg-22 otrr-magic-island:otrr-22'),
  ('goldindex:25349', 23, 'Elevator Escape', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25349 haendiges:hg-23 otrr-magic-island:otrr-23'),
  ('goldindex:25350', 24, 'Stolen Oxygen Tank', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25350 haendiges:hg-24 otrr-magic-island:otrr-24'),
  ('goldindex:25351', 25, 'Battleships Approach', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25351 haendiges:hg-25 otrr-magic-island:otrr-25'),
  ('goldindex:25352', 26, 'Magic Island Prepares To Submerge', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:25352 haendiges:hg-26 otrr-magic-island:otrr-26'),
  ('goldindex:47997', 27, 'Radio Signals Within The Island', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:47997 haendiges:hg-27 otrr-magic-island:otrr-27'),
  ('goldindex:47998', 28, 'Joan & Jerry Board The Submarine', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:47998 haendiges:hg-28 otrr-magic-island:otrr-28'),
  ('goldindex:47999', 29, 'A Woman Commander', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:47999 haendiges:hg-29 otrr-magic-island:otrr-29'),
  ('goldindex:48000', 30, 'Message To Johnson', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48000 haendiges:hg-30 otrr-magic-island:otrr-30'),
  ('goldindex:3162', 31, 'Joan & Jerry Ray Gunned', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3162 haendiges:hg-31 otrr-magic-island:otrr-31'),
  ('goldindex:3163', 32, 'Submarine Heads For Johnson''s Ship', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3163 haendiges:hg-32 otrr-magic-island:otrr-32'),
  ('goldindex:48001', 33, 'Submarine Surfaces To Meet Johnson''s Ship', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48001 haendiges:hg-33 otrr-magic-island:otrr-33'),
  ('goldindex:48002', 34, 'Johnson Speeds Away', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48002 haendiges:hg-34 otrr-magic-island:otrr-34'),
  ('goldindex:48003', 35, 'Tex Contacts Johnson', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48003 haendiges:hg-35 otrr-magic-island:otrr-35'),
  ('goldindex:48004', 36, 'Johnson''s Ship Runs Out Of Fuel', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48004 haendiges:hg-36 otrr-magic-island:otrr-36'),
  ('goldindex:48005', 37, 'Gregory''s Yacht Is Pulled Out Into The Light', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48005 haendiges:hg-37 otrr-magic-island:otrr-37'),
  ('goldindex:48006', 38, 'Commander Talks To Johnson', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48006 haendiges:hg-38 otrr-magic-island:otrr-38'),
  ('goldindex:48007', 39, 'Everyone Arrives', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48007 haendiges:hg-39 otrr-magic-island:otrr-39'),
  ('goldindex:48008', 40, 'Mcleod Poses As Johnson', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48008 haendiges:hg-40 otrr-magic-island:otrr-40'),
  ('goldindex:48009', 41, 'Help From The Sub Commander', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48009 haendiges:hg-41 otrr-magic-island:otrr-41'),
  ('goldindex:48010', 42, 'The Gas Is Released', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48010 haendiges:hg-42 otrr-magic-island:otrr-42'),
  ('goldindex:48011', 43, 'Jerry & Joan Escape', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48011 haendiges:hg-43 otrr-magic-island:otrr-43'),
  ('goldindex:48012', 44, 'Transferring Oil', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48012 haendiges:hg-44 otrr-magic-island:otrr-44'),
  ('goldindex:48013', 45, 'Escape Attempt Tonight', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48013 haendiges:hg-45 otrr-magic-island:otrr-45'),
  ('goldindex:48014', 46, 'Power Shutdown Plan', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48014 haendiges:hg-46 otrr-magic-island:otrr-46'),
  ('goldindex:48015', 47, 'Joan Fires At Jerry', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48015 haendiges:hg-47 otrr-magic-island:otrr-47'),
  ('goldindex:48016', 48, 'Escape From Guard', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48016 haendiges:hg-48 otrr-magic-island:otrr-48'),
  ('goldindex:48735', 49, 'Ready To Throw Switches', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48735 haendiges:hg-49 otrr-magic-island:otrr-49'),
  ('goldindex:3388', 50, 'The Alarm Sound', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3388 haendiges:hg-50 otrr-magic-island:otrr-50'),
  ('goldindex:3389', 51, 'Swim For The Boat', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3389 haendiges:hg-51 otrr-magic-island:otrr-51'),
  ('goldindex:3390', 52, 'Island Sinks And A Successful Escape', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3390 haendiges:hg-52 otrr-magic-island:otrr-52'),
  ('goldindex:3391', 53, 'Lighted Buoys Mark The Route', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3391 haendiges:hg-53 otrr-magic-island:otrr-53'),
  ('goldindex:3392', 54, 'Out Of Fuel', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3392 haendiges:hg-54 otrr-magic-island:otrr-54'),
  ('goldindex:3393', 55, 'Magic Island Sub Catches Up', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3393 haendiges:hg-55 otrr-magic-island:otrr-55'),
  ('goldindex:3394', 56, 'Sub Tows The Yacht Back To Magic Island', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:3394 haendiges:hg-56 otrr-magic-island:otrr-56'),
  ('goldindex:2363', 57, 'Two Guards Knocked Out', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:2363 haendiges:hg-57 otrr-magic-island:otrr-57'),
  ('goldindex:2364', 58, 'In A Chamber 90'' Underground', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:2364 haendiges:hg-58 otrr-magic-island:otrr-58'),
  ('goldindex:5436', 59, 'Island Gets Ready To Move', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:5436 haendiges:hg-59 otrr-magic-island:otrr-59'),
  ('goldindex:48726', 60, 'Chamber Filling With Water', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48726 haendiges:hg-60 otrr-magic-island:otrr-60'),
  ('goldindex:48302', 61, 'Tex Is Ray Gunned', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48302 haendiges:hg-61 otrr-magic-island:otrr-61'),
  ('goldindex:48303', 62, 'Safe For Three Days', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48303 haendiges:hg-62 otrr-magic-island:otrr-62'),
  ('goldindex:48304', 63, 'Keystone Notes', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48304 haendiges:hg-63 otrr-magic-island:otrr-63'),
  ('goldindex:48305', 64, 'Locked In Rooms', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48305 haendiges:hg-64 otrr-magic-island:otrr-64'),
  ('goldindex:48306', 65, 'Reunited', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48306 haendiges:hg-65 otrr-magic-island:otrr-65'),
  ('goldindex:48307', 66, 'Stealing A Sub', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48307 haendiges:hg-66 otrr-magic-island:otrr-66'),
  ('goldindex:48308', 67, 'The Warning Signal', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48308 haendiges:hg-67 otrr-magic-island:otrr-67'),
  ('goldindex:48382', 68, '90 Second Intervals', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48382 haendiges:hg-68 otrr-magic-island:otrr-68'),
  ('goldindex:48383', 69, 'Attacked From The Air', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48383 haendiges:hg-69 otrr-magic-island:otrr-69'),
  ('goldindex:48384', 70, 'Sub Dives To 9,000''', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48384 haendiges:hg-70 otrr-magic-island:otrr-70'),
  ('goldindex:48385', 71, '10 Seconds For The Combination', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48385 haendiges:hg-71 otrr-magic-island:otrr-71'),
  ('goldindex:48386', 72, 'Protection Around The Sub', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48386 haendiges:hg-72 otrr-magic-island:otrr-72'),
  ('goldindex:48490', 73, 'Stern Section Dumped Off', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48490 haendiges:hg-73 otrr-magic-island:otrr-73'),
  ('goldindex:48493', 74, 'Getting Seasick', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48493 haendiges:hg-74 otrr-magic-island:otrr-74'),
  ('goldindex:48494', 75, 'Another Sub Follows', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48494 haendiges:hg-75 otrr-magic-island:otrr-75'),
  ('goldindex:48495', 76, 'Tex Tries The Radio', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48495 haendiges:hg-76 otrr-magic-island:otrr-76'),
  ('goldindex:48496', 77, 'Coded Message. Keynotes Hit Sub', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48496 haendiges:hg-77 otrr-magic-island:otrr-77'),
  ('goldindex:48497', 78, 'Sailboat Pickup', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48497 haendiges:hg-78 otrr-magic-island:otrr-78'),
  ('goldindex:48498', 79, 'Sprayed With A Chemcial', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48498 haendiges:hg-79 otrr-magic-island:otrr-79'),
  ('goldindex:48499', 80, 'Rescued By Oil Tanker', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48499 haendiges:hg-80 otrr-magic-island:otrr-80'),
  ('goldindex:48500', 81, 'Joan & Jerry Stay Behind', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48500 haendiges:hg-81 otrr-magic-island:otrr-81'),
  ('goldindex:48501', 82, 'Jerry Shows L.A. To Joan', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48501 haendiges:hg-82 otrr-magic-island:otrr-82'),
  ('goldindex:48502', 83, 'Someone''s In The House', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48502 haendiges:hg-83 otrr-magic-island:otrr-83'),
  ('goldindex:48503', 84, 'Smelling Smoke Alarms Everyone', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48503 haendiges:hg-84 otrr-magic-island:otrr-84'),
  ('goldindex:48504', 85, 'Planning The Return', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48504 haendiges:hg-85 otrr-magic-island:otrr-85'),
  ('goldindex:48505', 86, 'Joan Is Afraid', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48505 haendiges:hg-86 otrr-magic-island:otrr-86'),
  ('goldindex:48506', 87, 'Sailing For The Magic Island', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48506 haendiges:hg-87 otrr-magic-island:otrr-87'),
  ('goldindex:48507', 88, 'Joan Questions The Crew', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48507 haendiges:hg-88 otrr-magic-island:otrr-88'),
  ('goldindex:48508', 89, 'A Large Bad Storm Causes Problems', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48508 haendiges:hg-89 otrr-magic-island:otrr-89'),
  ('goldindex:48509', 90, 'Engineer Peterson Is Taken Prisoner', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48509 haendiges:hg-90 otrr-magic-island:otrr-90'),
  ('goldindex:48510', 91, 'Ship Arrives At The Magic Island', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48510 haendiges:hg-91 otrr-magic-island:otrr-91'),
  ('goldindex:48511', 92, 'The Descent Into Modern Atlantis', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48511 haendiges:hg-92 otrr-magic-island:otrr-92'),
  ('goldindex:48512', 93, 'Everyone Disappears', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48512 haendiges:hg-93 otrr-magic-island:otrr-93'),
  ('goldindex:48513', 94, 'Questioned By G-47', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48513 haendiges:hg-94 otrr-magic-island:otrr-94'),
  ('goldindex:48514', 95, 'A Beautiful Apartment', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48514 haendiges:hg-95 otrr-magic-island:otrr-95'),
  ('goldindex:48515', 96, 'The City Is Discovered', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48515 haendiges:hg-96 otrr-magic-island:otrr-96'),
  ('goldindex:49079', 97, '13 Large Cave Rooms', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49079 haendiges:hg-97 otrr-magic-island:otrr-97'),
  ('goldindex:49080', 98, 'The Old Skipper Found Caring For Animals', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49080 haendiges:hg-98 otrr-magic-island:otrr-98'),
  ('goldindex:49081', 99, 'Meeting Master Builder', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49081 haendiges:hg-99 otrr-magic-island:otrr-99'),
  ('goldindex:49082', 100, 'Artificial Volanco Eruption', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49082 haendiges:hg-100 otrr-magic-island:otrr-100'),
  ('goldindex:49083', 101, 'Ships Moved Away', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49083 haendiges:hg-101 otrr-magic-island:otrr-101'),
  ('goldindex:49084', 102, 'Comparing Notes', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49084 haendiges:hg-102 otrr-magic-island:otrr-102'),
  ('goldindex:49085', 103, 'The Pigeons', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49085 haendiges:hg-103 otrr-magic-island:otrr-103'),
  ('goldindex:49086', 104, 'Talk About Future Plans', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49086 haendiges:hg-104 otrr-magic-island:otrr-104'),
  ('goldindex:49087', 105, 'Jerry & Tex Disappear', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49087 haendiges:hg-105 otrr-magic-island:otrr-105'),
  ('goldindex:49088', 106, 'Listening To Radio Broadcast', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49088 haendiges:hg-106 otrr-magic-island:otrr-106'),
  ('goldindex:49089', 107, 'Aboard A Test Rocket Plane', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49089 haendiges:hg-107 otrr-magic-island:otrr-107'),
  ('goldindex:49090', 108, 'A Test Flight', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49090 haendiges:hg-108 otrr-magic-island:otrr-108'),
  ('goldindex:49091', 109, 'Instruments Have Failed', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49091 haendiges:hg-109 otrr-magic-island:otrr-109'),
  ('goldindex:49092', 110, 'Rocket Plane Down In The Water', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49092 haendiges:hg-110 otrr-magic-island:otrr-110'),
  ('goldindex:49093', 111, 'All Four Are Rescued', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49093 haendiges:hg-111 otrr-magic-island:otrr-111'),
  ('goldindex:49094', 112, 'Elaine Has A New Home', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49094 haendiges:hg-112 otrr-magic-island:otrr-112'),
  ('goldindex:49095', 113, 'An Airlock Is Discovered', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49095 haendiges:hg-113 otrr-magic-island:otrr-113'),
  ('goldindex:49096', 114, 'Making Escape Plans', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49096 haendiges:hg-114 otrr-magic-island:otrr-114'),
  ('goldindex:49097', 115, 'A Keystone Note Demonstration', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49097 haendiges:hg-115 otrr-magic-island:otrr-115'),
  ('goldindex:49098', 116, 'Tex Is Suspicious Of Elaine', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49098 haendiges:hg-116 otrr-magic-island:otrr-116'),
  ('goldindex:49099', 117, 'Daring Escape Attempt', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49099 haendiges:hg-117 otrr-magic-island:otrr-117'),
  ('goldindex:49100', 118, 'Landing On Lake Hollywood', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49100 haendiges:hg-118 otrr-magic-island:otrr-118'),
  ('goldindex:49101', 119, 'A Second Return Is Planned', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49101 haendiges:hg-119 otrr-magic-island:otrr-119'),
  ('goldindex:49102', 120, 'Tex Takes Off With Elaine And Is Seen', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:49102 haendiges:hg-120 otrr-magic-island:otrr-120'),
  ('goldindex:48727', 121, 'Stopping Reporters Story', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48727 haendiges:hg-121 otrr-magic-island:otrr-121'),
  ('goldindex:48728', 122, 'Tex & Elaine Control Euclidia', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48728 haendiges:hg-122 otrr-magic-island:otrr-122'),
  ('goldindex:48729', 123, 'Motor Almost Dead', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48729 haendiges:hg-123 otrr-magic-island:otrr-123'),
  ('goldindex:48730', 124, 'Island Being Raised', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48730 haendiges:hg-124 otrr-magic-island:otrr-124'),
  ('goldindex:48731', 125, 'They Are Sinking', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48731 haendiges:hg-125 otrr-magic-island:otrr-125'),
  ('goldindex:48803', 126, 'On A Life Raft', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48803 haendiges:hg-126 otrr-magic-island:otrr-126'),
  ('goldindex:48804', 127, 'G-47 Surrenders', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48804 haendiges:hg-127 otrr-magic-island:otrr-127'),
  ('goldindex:48805', 128, 'G-47 Has Disappeared', date '1936-01-01', 'year', 1, true, false, null, null, null, 'agreed', 'goldindex:48805 haendiges:hg-128 otrr-magic-island:otrr-128'),
  ('haendiges:hg-129', 129, 'G-47 Is A Professor', date '1936-01-01', 'year', 1, null, true, null, 'syndicated serial', null, 'single-source', 'haendiges:hg-129 otrr-magic-island:otrr-129'),
  ('haendiges:hg-130', 130, 'Enrolling In College', date '1936-01-01', 'year', 1, null, true, null, 'syndicated serial', null, 'single-source', 'haendiges:hg-130 otrr-magic-island:otrr-130');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Children'), 'loaded', '[{"label": "syndicated serial", "from": "1935-01-01", "to": "1949-12-31", "notes": "130 transcribed 15-minute chapters; first presented on KNX Hollywood 1935 (Wikipedia), placed in syndication by Atlas Radio Corp. 1937, listed in syndication trade papers into the 1940s. No national network run; stations started on their own dates. Haendiges dates all episodes 1936, OTRR says 1936. Dates are loose."}]',
       'shows/magic-island/dossier.md', 4, 'Producer-writer-announcer Perry (Percy C.) Crandall died Jan 1939 (Wikipedia).'
  from crv.show s where s.slug = 'magic-island' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'magic-island' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists magic_island_re;
create temp table magic_island_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into magic_island_re values
  ('goldindex:25327', null, 3, date '1936-01-01', 'year', 'Jerry Hall''s Proposal', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Jerry Hall''s Proposal": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25328', null, 4, date '1936-01-01', 'year', 'Leaving L.A. For Strange Magic Island In South Seas', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Leaving L.A. For Strange Magic Island In South Seas": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25329', null, 5, date '1936-01-01', 'year', 'Strange Windstorm', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Strange Windstorm": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25330', null, 6, date '1936-01-01', 'year', 'Strange Bank Of Fog', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Strange Bank Of Fog": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25331', null, 7, date '1936-01-01', 'year', 'Tex Bradford Prepares His Straightascope', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Tex Bradford Prepares His Straightascope": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25332', null, 8, date '1936-01-01', 'year', 'Island In The Viewer', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Island In The Viewer": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25333', null, 9, date '1936-01-01', 'year', 'Pulled By A Magnetic Force', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Pulled By A Magnetic Force": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25334', null, 10, date '1936-01-01', 'year', 'Joan Is Found On Euclidia', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Joan Is Found On Euclidia": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25335', null, 11, date '1936-01-01', 'year', 'G-47 Uses His Ray Gun', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"G-47 Uses His Ray Gun": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25336', null, 12, date '1936-01-01', 'year', 'False Radio Message', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"False Radio Message": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25337', null, 13, date '1936-01-01', 'year', 'Island Secrets', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Island Secrets": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25338', null, 14, date '1936-01-01', 'year', 'Last Radio Message From Magic Island', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Last Radio Message From Magic Island": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25339', null, 15, date '1936-01-01', 'year', 'Joan Stays On The Yacht', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Joan Stays On The Yacht": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25340', null, 16, date '1936-01-01', 'year', 'The Cloth Factory On The Island', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The Cloth Factory On The Island": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25341', null, 17, date '1936-01-01', 'year', 'Staged Escape Attempt', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Staged Escape Attempt": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25342', null, 18, date '1936-01-01', 'year', 'Soundproof Seaweed Cloth', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Soundproof Seaweed Cloth": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25343', null, 19, date '1936-01-01', 'year', 'Homing Pidgeon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Homing Pidgeon": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25344', null, 20, date '1936-01-01', 'year', 'Pidgeons Released', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Pidgeons Released": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25345', null, 21, date '1936-01-01', 'year', 'The Secret Formula', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The Secret Formula": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25346', null, 22, date '1936-01-01', 'year', 'G-47 Has The Pidgeon & Formula', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"G-47 Has The Pidgeon & Formula": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25347', null, 23, date '1936-01-01', 'year', 'A Different Formula', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"A Different Formula": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25348', null, 24, date '1936-01-01', 'year', 'Trapped In An Elevator', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Trapped In An Elevator": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25349', null, 25, date '1936-01-01', 'year', 'Elevator Escape', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Elevator Escape": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25350', null, 26, date '1936-01-01', 'year', 'Stolen Oxygen Tank', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Stolen Oxygen Tank": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25351', null, 27, date '1936-01-01', 'year', 'Battleships Approach', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Battleships Approach": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:25352', null, 28, date '1936-01-01', 'year', 'Magic Island Prepares To Submerge', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Magic Island Prepares To Submerge": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:47997', null, 29, date '1936-01-01', 'year', 'Radio Signals Within The Island', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Radio Signals Within The Island": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:47998', null, 30, date '1936-01-01', 'year', 'Joan & Jerry Board The Submarine', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Joan & Jerry Board The Submarine": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:47999', null, 31, date '1936-01-01', 'year', 'A Woman Commander', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"A Woman Commander": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48000', null, 32, date '1936-01-01', 'year', 'Message To Johnson', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Message To Johnson": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3162', null, 33, date '1936-01-01', 'year', 'Joan & Jerry Ray Gunned', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Joan & Jerry Ray Gunned": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3163', null, 34, date '1936-01-01', 'year', 'Submarine Heads For Johnson''s Ship', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Submarine Heads For Johnson''s Ship": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48001', null, 35, date '1936-01-01', 'year', 'Submarine Surfaces To Meet Johnson''s Ship', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Submarine Surfaces To Meet Johnson''s Ship": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48002', null, 36, date '1936-01-01', 'year', 'Johnson Speeds Away', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Johnson Speeds Away": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48003', null, 37, date '1936-01-01', 'year', 'Tex Contacts Johnson', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Tex Contacts Johnson": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48004', null, 38, date '1936-01-01', 'year', 'Johnson''s Ship Runs Out Of Fuel', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Johnson''s Ship Runs Out Of Fuel": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48005', null, 39, date '1936-01-01', 'year', 'Gregory''s Yacht Is Pulled Out Into The Light', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Gregory''s Yacht Is Pulled Out Into The Light": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48006', null, 40, date '1936-01-01', 'year', 'Commander Talks To Johnson', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Commander Talks To Johnson": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48007', null, 41, date '1936-01-01', 'year', 'Everyone Arrives', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Everyone Arrives": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48008', null, 42, date '1936-01-01', 'year', 'Mcleod Poses As Johnson', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Mcleod Poses As Johnson": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48009', null, 43, date '1936-01-01', 'year', 'Help From The Sub Commander', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Help From The Sub Commander": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48010', null, 44, date '1936-01-01', 'year', 'The Gas Is Released', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The Gas Is Released": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48011', null, 45, date '1936-01-01', 'year', 'Jerry & Joan Escape', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Jerry & Joan Escape": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48012', null, 46, date '1936-01-01', 'year', 'Transferring Oil', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Transferring Oil": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48013', null, 47, date '1936-01-01', 'year', 'Escape Attempt Tonight', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Escape Attempt Tonight": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48014', null, 48, date '1936-01-01', 'year', 'Power Shutdown Plan', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Power Shutdown Plan": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48015', null, 49, date '1936-01-01', 'year', 'Joan Fires At Jerry', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Joan Fires At Jerry": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48016', null, 50, date '1936-01-01', 'year', 'Escape From Guard', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Escape From Guard": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48735', null, 51, date '1936-01-01', 'year', 'Ready To Throw Switches', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Ready To Throw Switches": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3388', null, 52, date '1936-01-01', 'year', 'The Alarm Sound', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The Alarm Sound": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3389', null, 53, date '1936-01-01', 'year', 'Swim For The Boat', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Swim For The Boat": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3390', null, 54, date '1936-01-01', 'year', 'Island Sinks And A Successful Escape', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Island Sinks And A Successful Escape": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3391', null, 55, date '1936-01-01', 'year', 'Lighted Buoys Mark The Route', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Lighted Buoys Mark The Route": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3392', null, 56, date '1936-01-01', 'year', 'Out Of Fuel', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Out Of Fuel": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3393', null, 57, date '1936-01-01', 'year', 'Magic Island Sub Catches Up', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Magic Island Sub Catches Up": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:3394', null, 58, date '1936-01-01', 'year', 'Sub Tows The Yacht Back To Magic Island', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Sub Tows The Yacht Back To Magic Island": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:2363', null, 59, date '1936-01-01', 'year', 'Two Guards Knocked Out', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Two Guards Knocked Out": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:2364', null, 60, date '1936-01-01', 'year', 'In A Chamber 90'' Underground', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"In A Chamber 90'' Underground": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:5436', null, 61, date '1936-01-01', 'year', 'Island Gets Ready To Move', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Island Gets Ready To Move": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48726', null, 62, date '1936-01-01', 'year', 'Chamber Filling With Water', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Chamber Filling With Water": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48302', null, 63, date '1936-01-01', 'year', 'Tex Is Ray Gunned', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Tex Is Ray Gunned": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48303', null, 64, date '1936-01-01', 'year', 'Safe For Three Days', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Safe For Three Days": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48304', null, 65, date '1936-01-01', 'year', 'Keystone Notes', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Keystone Notes": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48305', null, 66, date '1936-01-01', 'year', 'Locked In Rooms', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Locked In Rooms": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48306', null, 67, date '1936-01-01', 'year', 'Reunited', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Reunited": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48307', null, 68, date '1936-01-01', 'year', 'Stealing A Sub', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Stealing A Sub": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48308', null, 69, date '1936-01-01', 'year', 'The Warning Signal', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The Warning Signal": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48382', null, 70, date '1936-01-01', 'year', '90 Second Intervals', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"90 Second Intervals": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48383', null, 71, date '1936-01-01', 'year', 'Attacked From The Air', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Attacked From The Air": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48384', null, 72, date '1936-01-01', 'year', 'Sub Dives To 9,000''', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Sub Dives To 9,000''": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48385', null, 73, date '1936-01-01', 'year', '10 Seconds For The Combination', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"10 Seconds For The Combination": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48386', null, 74, date '1936-01-01', 'year', 'Protection Around The Sub', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Protection Around The Sub": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48490', null, 75, date '1936-01-01', 'year', 'Stern Section Dumped Off', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Stern Section Dumped Off": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48493', null, 76, date '1936-01-01', 'year', 'Getting Seasick', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Getting Seasick": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48494', null, 77, date '1936-01-01', 'year', 'Another Sub Follows', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Another Sub Follows": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48495', null, 78, date '1936-01-01', 'year', 'Tex Tries The Radio', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Tex Tries The Radio": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48496', null, 79, date '1936-01-01', 'year', 'Coded Message. Keynotes Hit Sub', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Coded Message. Keynotes Hit Sub": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48497', null, 80, date '1936-01-01', 'year', 'Sailboat Pickup', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Sailboat Pickup": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48498', null, 81, date '1936-01-01', 'year', 'Sprayed With A Chemcial', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Sprayed With A Chemcial": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48499', null, 82, date '1936-01-01', 'year', 'Rescued By Oil Tanker', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Rescued By Oil Tanker": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48500', null, 83, date '1936-01-01', 'year', 'Joan & Jerry Stay Behind', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Joan & Jerry Stay Behind": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48501', null, 84, date '1936-01-01', 'year', 'Jerry Shows L.A. To Joan', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Jerry Shows L.A. To Joan": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48502', null, 85, date '1936-01-01', 'year', 'Someone''s In The House', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Someone''s In The House": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48503', null, 86, date '1936-01-01', 'year', 'Smelling Smoke Alarms Everyone', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Smelling Smoke Alarms Everyone": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48504', null, 87, date '1936-01-01', 'year', 'Planning The Return', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Planning The Return": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48505', null, 88, date '1936-01-01', 'year', 'Joan Is Afraid', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Joan Is Afraid": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48506', null, 89, date '1936-01-01', 'year', 'Sailing For The Magic Island', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Sailing For The Magic Island": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48507', null, 90, date '1936-01-01', 'year', 'Joan Questions The Crew', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Joan Questions The Crew": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48508', null, 91, date '1936-01-01', 'year', 'A Large Bad Storm Causes Problems', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"A Large Bad Storm Causes Problems": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48509', null, 92, date '1936-01-01', 'year', 'Engineer Peterson Is Taken Prisoner', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Engineer Peterson Is Taken Prisoner": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48510', null, 93, date '1936-01-01', 'year', 'Ship Arrives At The Magic Island', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Ship Arrives At The Magic Island": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48511', null, 94, date '1936-01-01', 'year', 'The Descent Into Modern Atlantis', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The Descent Into Modern Atlantis": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48512', null, 95, date '1936-01-01', 'year', 'Everyone Disappears', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Everyone Disappears": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48513', null, 96, date '1936-01-01', 'year', 'Questioned By G-47', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Questioned By G-47": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48514', null, 97, date '1936-01-01', 'year', 'A Beautiful Apartment', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"A Beautiful Apartment": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48515', null, 98, date '1936-01-01', 'year', 'The City Is Discovered', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The City Is Discovered": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49079', null, 99, date '1936-01-01', 'year', '13 Large Cave Rooms', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"13 Large Cave Rooms": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49080', null, 100, date '1936-01-01', 'year', 'The Old Skipper Found Caring For Animals', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The Old Skipper Found Caring For Animals": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49081', null, 101, date '1936-01-01', 'year', 'Meeting Master Builder', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Meeting Master Builder": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49082', null, 102, date '1936-01-01', 'year', 'Artificial Volanco Eruption', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Artificial Volanco Eruption": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49083', null, 103, date '1936-01-01', 'year', 'Ships Moved Away', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Ships Moved Away": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49084', null, 104, date '1936-01-01', 'year', 'Comparing Notes', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Comparing Notes": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49085', null, 105, date '1936-01-01', 'year', 'The Pigeons', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"The Pigeons": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49086', null, 106, date '1936-01-01', 'year', 'Talk About Future Plans', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Talk About Future Plans": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49087', null, 107, date '1936-01-01', 'year', 'Jerry & Tex Disappear', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Jerry & Tex Disappear": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49088', null, 108, date '1936-01-01', 'year', 'Listening To Radio Broadcast', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Listening To Radio Broadcast": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49089', null, 109, date '1936-01-01', 'year', 'Aboard A Test Rocket Plane', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Aboard A Test Rocket Plane": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49090', null, 110, date '1936-01-01', 'year', 'A Test Flight', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"A Test Flight": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49091', null, 111, date '1936-01-01', 'year', 'Instruments Have Failed', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Instruments Have Failed": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49092', null, 112, date '1936-01-01', 'year', 'Rocket Plane Down In The Water', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Rocket Plane Down In The Water": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49093', null, 113, date '1936-01-01', 'year', 'All Four Are Rescued', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"All Four Are Rescued": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49094', null, 114, date '1936-01-01', 'year', 'Elaine Has A New Home', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Elaine Has A New Home": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49095', null, 115, date '1936-01-01', 'year', 'An Airlock Is Discovered', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"An Airlock Is Discovered": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49096', null, 116, date '1936-01-01', 'year', 'Making Escape Plans', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Making Escape Plans": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49097', null, 117, date '1936-01-01', 'year', 'A Keystone Note Demonstration', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"A Keystone Note Demonstration": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49098', null, 118, date '1936-01-01', 'year', 'Tex Is Suspicious Of Elaine', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Tex Is Suspicious Of Elaine": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49099', null, 119, date '1936-01-01', 'year', 'Daring Escape Attempt', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Daring Escape Attempt": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49100', null, 120, date '1936-01-01', 'year', 'Landing On Lake Hollywood', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Landing On Lake Hollywood": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49101', null, 121, date '1936-01-01', 'year', 'A Second Return Is Planned', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"A Second Return Is Planned": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:49102', null, 122, date '1936-01-01', 'year', 'Tex Takes Off With Elaine And Is Seen', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Tex Takes Off With Elaine And Is Seen": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48727', null, 123, date '1936-01-01', 'year', 'Stopping Reporters Story', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Stopping Reporters Story": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48728', null, 124, date '1936-01-01', 'year', 'Tex & Elaine Control Euclidia', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Tex & Elaine Control Euclidia": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48729', null, 125, date '1936-01-01', 'year', 'Motor Almost Dead', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Motor Almost Dead": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48730', null, 126, date '1936-01-01', 'year', 'Island Being Raised', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Island Being Raised": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48731', null, 127, date '1936-01-01', 'year', 'They Are Sinking', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"They Are Sinking": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48803', null, 128, date '1936-01-01', 'year', 'On A Life Raft', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"On A Life Raft": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48804', null, 129, date '1936-01-01', 'year', 'G-47 Surrenders', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"G-47 Surrenders": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48805', null, 130, date '1936-01-01', 'year', 'G-47 Has Disappeared', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"G-47 Has Disappeared": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:hg-129', 'syndicated serial', 1, date '1936-01-01', 'year', 'G-47 Is A Professor', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"G-47 Is A Professor": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:hg-130', 'syndicated serial', 2, date '1936-01-01', 'year', 'Enrolling In College', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936": 2}, "title": {"Enrolling In College": 2}}'::jsonb, '{}'::jsonb, 'single-source');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from magic_island_re r join magic_island_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'magic-island' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join magic_island_ep x on x.key = t.episode_key
            where s.slug = 'magic-island' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists magic_island_map;
create temp table magic_island_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'magic-island' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from magic_island_ep x join magic_island_map m on m.key = x.key cross join crv.show s
 where s.slug = 'magic-island' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists magic_island_cr;
create temp table magic_island_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into magic_island_cr values
  ('goldindex:25352', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48803', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25344', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25327', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25331', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25343', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48002', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25342', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48011', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48308', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25335', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25351', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48004', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25346', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48010', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48302', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48012', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48305', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48001', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25347', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48015', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25339', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48303', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48304', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25332', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25338', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48005', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:47997', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:3162', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:47998', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48014', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25329', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:47999', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48307', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25330', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25345', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48006', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48007', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25337', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25340', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25348', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48013', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25349', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48009', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48003', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48008', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:3163', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25336', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25334', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25341', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48000', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25333', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25350', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48016', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:25328', 14102, 'producer', 1, '{}'::text[]),
  ('goldindex:48306', 14102, 'producer', 1, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from magic_island_cr c join magic_island_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists magic_island_ch;
create temp table magic_island_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from magic_island_cr c join magic_island_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from magic_island_ch x cross join crv.show s where s.slug = 'magic-island'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'magic-island' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from magic_island_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from magic_island_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists magic_island_sc;
create temp table magic_island_sc (person_id bigint, role text, notes text) on commit drop;
insert into magic_island_sc values
  (14102, 'producer', 'In 56 logged episodes (1936)'),
  (2653, 'actor', 'As Patricia Gregory'),
  (14134, 'actor', 'As Joan Gregory (Cleostra)'),
  (14187, 'actor', 'As Jerry Hall'),
  (14214, 'actor', 'As Capt. Tex Bradford'),
  (14102, 'writer', null),
  (14102, 'announcer', null),
  (14102, 'actor', 'As cast member (part not named)');
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from magic_island_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'magic-island' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join magic_island_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from magic_island_ep x join magic_island_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists magic_island_rv;
create temp table magic_island_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into magic_island_rv values
  (null, 'person name', 'Wikipedia names the producer-writer-announcer ''Perry (Percy C.) Crandall''; RadioGOLDINdex credits ''P. C. Crandall''. Both were mapped to Perry Crandall (14102). Should the record be Percy C. Crandall with Perry as an alias?', 'both mapped to 14102 Perry Crandall, record unchanged', 'keep Perry Crandall; rename to Percy C. Crandall, alias Perry Crandall (Wikipedia)'),
  (null, 'survival', 'RadioGOLDINdex holds 128 of the 130 chapters (all but #129 ''G-47 Is A Professor'' and #130 ''Enrolling In College''); Wikipedia says all chapters survive and you have no files. Mark #129 and #130 as surviving?', '128 surviving, 2 unknown', 'leave unknown; mark all 130 surviving (Wikipedia)');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: Magic Island', v.category, null, v.taken, v.options, v.question
  from magic_island_rv v cross join crv.show s left join magic_island_map m on m.key = v.key
 where s.slug = 'magic-island'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: Magic Island');
do $$ declare missing int; begin
  select count(*) into missing from magic_island_ep x where not exists (select 1 from magic_island_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0119: % episodes did not load', missing; end if;
  select count(*) into missing from magic_island_cr c join magic_island_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0119: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'magic-island', 'V0119 episode log loaded');

commit;
