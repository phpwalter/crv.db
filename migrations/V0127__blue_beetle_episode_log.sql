-- V0127: The Blue Beetle episode log, cast and crew (from crv.research)
--
-- 48 episodes (48 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- archive-org-goldin, goldindex, haendiges, otrdownloads, walter.
-- 0 rows left out, 0 merged (crv.research shows/blue-beetle/load.json gives each reason).
-- 12 episode credits, 2 new people, 16 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. 48 transcribed chapters, two to a story, released two a day on Wednesdays
--   and Fridays 1940-05-15 to 1940-09-13 (Haendiges and RadioGOLDINdex agree on every date; RadioGOLDINdex: Fox
--   Features syndication). Syndicated, so chapters load with release year 1940 and are numbered 1-48 in date and
--   chapter order. All 48 survive (RadioGOLDINdex, Haendiges, the file sets, Walter's files). Titles: every
--   contested title is a RadioGOLDINdex-Haendiges tie at equal weight; the stated default keeps RadioGOLDINdex's
--   (log) reading. The two real wording conflicts (#1-2 'Smashing Dope Ring' vs Haendiges 'Origin' / 'Smashing the
--   Spy Ring'; #7-8 Dynamite 'Ring' vs 'Gang') load the other wording as alternate titles and go to Walter; the
--   eight spelling-only differences (Part 1 vs 1, Ghosts/Hills vs Ghost/Hill, Pirate's vs Pirates, Dr. vs Doctor)
--   keep RadioGOLDINdex's form with no alternates. The two otrdownloads rows dated 1940-05-15 are both copies of
--   the same two-chapter file and stay cited on #1 and #2. Charles Nicholas (RadioGOLDINdex, otrdownloads) and
--   Charles Wojtkoski (Wikipedia) both load as author of the original character; Jean Grombach (producer on the
--   first group, RadioGOLDINdex) is a new person (not on file).
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'blue-beetle' and is_active) then raise exception 'V0127: show blue-beetle not found'; end if; end $$;

drop table if exists blue_beetle_src;
create temp table blue_beetle_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into blue_beetle_src values
  ('archive-org-goldin', 'Internet Archive uploads whose file names copy RadioGOLDINdex (titles, numbers or dates): The Blue Beetle', 4, 'https://archive.org/'),
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): The Blue Beetle', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): The Blue Beetle', 4, 'https://www.otrsite.com/logs/'),
  ('otrdownloads', 'oldtimeradiodownloads.com (RadioGOLDINdex notes): The Blue Beetle', 4, 'https://www.oldtimeradiodownloads.com/'),
  ('otrr', 'Old Time Radio Researchers (OTRR) logs and certified sets: The Blue Beetle', 4, 'https://www.otrr.org/'),
  ('walter', 'Walter''s collection (D:\OTR): The Blue Beetle', 3, null),
  ('wikipedia', 'Wikipedia: The Blue Beetle', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/blue-beetle).'
  from blue_beetle_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists blue_beetle_ep;
create temp table blue_beetle_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into blue_beetle_ep values
  ('goldindex:40332', 1, 'Smashing Dope Ring', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40332 haendiges:ep1 otrdownloads:p1-02 archive-org-goldin:ia-1 walter:walter-01'),
  ('goldindex:40333', 2, 'Smashing Dope Ring', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40333 haendiges:ep2 otrdownloads:p1-01 archive-org-goldin:ia-2 walter:walter-02'),
  ('goldindex:40334', 3, 'Sabotage and Liquidation Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40334 haendiges:ep3 otrdownloads:p1-03 archive-org-goldin:ia-3 walter:walter-03'),
  ('goldindex:40335', 4, 'Sabotage and Liquidation Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40335 haendiges:ep4 archive-org-goldin:ia-4 walter:walter-04'),
  ('goldindex:40336', 5, 'Murder For Profit Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40336 haendiges:ep5 otrdownloads:p1-04 archive-org-goldin:ia-5 walter:walter-05'),
  ('goldindex:40337', 6, 'Murder For Profit Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40337 haendiges:ep6 archive-org-goldin:ia-6'),
  ('goldindex:40338', 7, 'Blasting The Dynamite Ring Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40338 haendiges:ep7 otrdownloads:p1-05 archive-org-goldin:ia-7 walter:walter-06'),
  ('goldindex:40339', 8, 'Blasting The Dynamite Ring Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40339 haendiges:ep8 archive-org-goldin:ia-8'),
  ('goldindex:40340', 9, 'The Invisible Ghost Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40340 haendiges:ep9 otrdownloads:p1-06 archive-org-goldin:ia-9 walter:walter-07'),
  ('goldindex:40341', 10, 'The Invisible Ghost Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40341 haendiges:ep10 archive-org-goldin:ia-10'),
  ('goldindex:40342', 11, 'Death Rides On Horseback Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40342 haendiges:ep11 otrdownloads:p1-07 archive-org-goldin:ia-11 walter:walter-08'),
  ('goldindex:40343', 12, 'Death Rides On Horseback Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40343 haendiges:ep12 archive-org-goldin:ia-12'),
  ('goldindex:40344', 13, 'Death Strikes From The East Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40344 haendiges:ep13 otrdownloads:p1-08 archive-org-goldin:ia-13 walter:walter-09'),
  ('goldindex:40345', 14, 'Death Strikes From The East Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40345 haendiges:ep14 archive-org-goldin:ia-14'),
  ('goldindex:40346', 15, 'The Sea Serpent Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40346 haendiges:ep15 otrdownloads:p1-09 archive-org-goldin:ia-15 walter:walter-10'),
  ('goldindex:40347', 16, 'The Sea Serpent Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40347 haendiges:ep16 archive-org-goldin:ia-16'),
  ('goldindex:40348', 17, 'The Frame Up Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40348 haendiges:ep17 otrdownloads:p1-10 archive-org-goldin:ia-17 walter:walter-11'),
  ('goldindex:40349', 18, 'The Frame Up Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40349 haendiges:ep18 archive-org-goldin:ia-18'),
  ('goldindex:40350', 19, 'Spirits Don''t Talk Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40350 haendiges:ep19 otrdownloads:p1-11 archive-org-goldin:ia-19 walter:walter-12'),
  ('goldindex:40351', 20, 'Spirits Don''t Talk Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40351 haendiges:ep20 archive-org-goldin:ia-20'),
  ('goldindex:40359', 21, 'Thoroughbreds Always Come Through Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40359 haendiges:ep21 otrdownloads:p1-12 archive-org-goldin:ia-21 walter:walter-13'),
  ('goldindex:40360', 22, 'Thoroughbreds Always Come Through Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40360 haendiges:ep22 archive-org-goldin:ia-22'),
  ('goldindex:40361', 23, 'Smashing The Arson Ring Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40361 haendiges:ep23 otrdownloads:p1-13 archive-org-goldin:ia-23 walter:walter-14'),
  ('goldindex:40362', 24, 'Smashing The Arson Ring Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40362 haendiges:ep24 archive-org-goldin:ia-24'),
  ('goldindex:40363', 25, 'Rounding Up The Payroll Bandits Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40363 haendiges:ep25 otrdownloads:p1-14 archive-org-goldin:ia-25 walter:walter-15'),
  ('goldindex:40364', 26, 'Rounding Up The Payroll Bandits Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40364 haendiges:ep26 archive-org-goldin:ia-26 walter:walter-16'),
  ('goldindex:40365', 27, 'Crime Incorporated Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40365 haendiges:ep27 otrdownloads:p1-15 archive-org-goldin:ia-27 walter:walter-17'),
  ('goldindex:40366', 28, 'Crime Incorporated Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40366 haendiges:ep28 archive-org-goldin:ia-28 walter:walter-18'),
  ('goldindex:40352', 29, 'Saved By A Hair Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40352 haendiges:ep29 otrdownloads:p1-16 archive-org-goldin:ia-29 walter:walter-19'),
  ('goldindex:40353', 30, 'Saved By A Hair Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40353 haendiges:ep30 archive-org-goldin:ia-30 walter:walter-20'),
  ('goldindex:5921', 31, 'Finesse In Diamonds Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:5921 haendiges:ep31 otrdownloads:p1-17 archive-org-goldin:ia-31 walter:walter-21'),
  ('goldindex:40354', 32, 'Finesse In Diamonds Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40354 haendiges:ep32 archive-org-goldin:ia-32 walter:walter-22'),
  ('goldindex:40355', 33, 'Sabotage Incorporated Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40355 haendiges:ep33 otrdownloads:p1-18 archive-org-goldin:ia-33 walter:walter-23'),
  ('goldindex:40356', 34, 'Sabotage Incorporated Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40356 haendiges:ep34 archive-org-goldin:ia-34 walter:walter-24'),
  ('goldindex:40357', 35, 'Smashing The Restaurant Racket Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40357 haendiges:ep35 otrdownloads:p1-19 archive-org-goldin:ia-35 walter:walter-25'),
  ('goldindex:40358', 36, 'Smashing The Restaurant Racket Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40358 haendiges:ep36 archive-org-goldin:ia-36 walter:walter-26'),
  ('goldindex:40367', 37, 'Two Rackets In One Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40367 haendiges:ep37 otrdownloads:p1-20 archive-org-goldin:ia-37 walter:walter-27'),
  ('goldindex:40368', 38, 'Two Rackets In One Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40368 haendiges:ep38 archive-org-goldin:ia-38 walter:walter-28'),
  ('goldindex:40369', 39, 'The Underworld Goes Underground Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40369 haendiges:ep39 otrdownloads:p1-21 archive-org-goldin:ia-39 walter:walter-29'),
  ('goldindex:40370', 40, 'The Underworld Goes Underground Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40370 haendiges:ep40 archive-org-goldin:ia-40 walter:walter-30'),
  ('goldindex:40371', 41, 'The Dancing Ghosts Of Rocky Hills Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40371 haendiges:ep41 otrdownloads:p1-22 archive-org-goldin:ia-41 walter:walter-31'),
  ('goldindex:40372', 42, 'The Dancing Ghosts Of Rocky Hills Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40372 haendiges:ep42 archive-org-goldin:ia-42 walter:walter-32'),
  ('goldindex:40373', 43, 'The Whale Of Pirate''s Folly Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40373 haendiges:ep43 otrdownloads:p1-23 archive-org-goldin:ia-43 walter:walter-33'),
  ('goldindex:40374', 44, 'The Whale Of Pirate''s Folly Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40374 haendiges:ep44 archive-org-goldin:ia-44 walter:walter-34'),
  ('goldindex:40478', 45, 'The Asylum Of Dr. Drear Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40478 haendiges:ep45 otrdownloads:p1-24 archive-org-goldin:ia-45 walter:walter-35'),
  ('goldindex:40479', 46, 'The Asylum Of Dr. Drear Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'contested', 'goldindex:40479 haendiges:ep46 archive-org-goldin:ia-46 walter:walter-36'),
  ('goldindex:40480', 47, 'The Jewel Mystery Of Channel Island Part 1', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40480 haendiges:ep47 otrdownloads:p1-25 archive-org-goldin:ia-47 walter:walter-37'),
  ('goldindex:40481', 48, 'The Jewel Mystery Of Channel Island Part 2', date '1940-01-01', 'year', 1, true, true, null, '1940 Fox Features syndication', null, 'agreed', 'goldindex:40481 haendiges:ep48 archive-org-goldin:ia-48 walter:walter-38');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "1940 Fox Features syndication", "from": "1940-05-01", "to": "1940-12-31", "notes": "48 chapters of about 13 minutes, two chapters to a story, two chapters a day on Wednesdays and Fridays, 1940-05-15 to 1940-09-13 (Haendiges, RadioGOLDINdex: Fox Features syndication; Wikipedia: CBS). Frank Lovejoy in the title role at first (Wikipedia: four episodes; otrdownloads: thirteen; RadioGOLDINdex credits him on 10)."}]',
       'shows/blue-beetle/dossier.md', 7, 'Based on the Fox Comics character created by Charles Nicholas (RadioGOLDINdex ''creator''; Wikipedia credits Charles Wojtkoski).'
  from crv.show s where s.slug = 'blue-beetle' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'blue-beetle' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists blue_beetle_re;
create temp table blue_beetle_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into blue_beetle_re values
  ('goldindex:40332', '1940 Fox Features syndication', 1, date '1940-05-15', 'day', 'Smashing Dope Ring', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-05-15": 4}, "title": {"Smashing Dope Ring": 2, "Origin": 2}}'::jsonb, '{"title": {"Origin": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40333', '1940 Fox Features syndication', 2, date '1940-05-15', 'day', 'Smashing Dope Ring', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-05-15": 4}, "title": {"Smashing Dope Ring": 2, "Smashing the Spy Ring": 2}}'::jsonb, '{"title": {"Smashing the Spy Ring": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40334', '1940 Fox Features syndication', 3, date '1940-05-17', 'day', 'Sabotage and Liquidation Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-05-17": 4}, "title": {"Sabotage and Liquidation Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40335', '1940 Fox Features syndication', 4, date '1940-05-17', 'day', 'Sabotage and Liquidation Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-05-17": 4}, "title": {"Sabotage and Liquidation Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40336', '1940 Fox Features syndication', 5, date '1940-05-22', 'day', 'Murder For Profit Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-05-22": 4}, "title": {"Murder For Profit Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40337', '1940 Fox Features syndication', 6, date '1940-05-22', 'day', 'Murder For Profit Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-05-22": 4}, "title": {"Murder For Profit Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40338', '1940 Fox Features syndication', 7, date '1940-05-24', 'day', 'Blasting The Dynamite Ring Part 1', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-05-24": 4}, "title": {"Blasting The Dynamite Ring Part 1": 2, "Blasting the Dynamite Gang Part 1": 2}}'::jsonb, '{"title": {"Blasting the Dynamite Gang Part 1": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40339', '1940 Fox Features syndication', 8, date '1940-05-24', 'day', 'Blasting The Dynamite Ring Part 2', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-05-24": 4}, "title": {"Blasting The Dynamite Ring Part 2": 2, "Blasting the Dynamite Gang Part 2": 2}}'::jsonb, '{"title": {"Blasting the Dynamite Gang Part 2": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40340', '1940 Fox Features syndication', 9, date '1940-05-29', 'day', 'The Invisible Ghost Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-05-29": 4}, "title": {"The Invisible Ghost Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40341', '1940 Fox Features syndication', 10, date '1940-05-29', 'day', 'The Invisible Ghost Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-05-29": 4}, "title": {"The Invisible Ghost Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40342', '1940 Fox Features syndication', 11, date '1940-05-31', 'day', 'Death Rides On Horseback Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-05-31": 4}, "title": {"Death Rides On Horseback Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40343', '1940 Fox Features syndication', 12, date '1940-05-31', 'day', 'Death Rides On Horseback Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-05-31": 4}, "title": {"Death Rides On Horseback Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40344', '1940 Fox Features syndication', 13, date '1940-06-05', 'day', 'Death Strikes From The East Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-05": 4}, "title": {"Death Strikes From The East Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40345', '1940 Fox Features syndication', 14, date '1940-06-05', 'day', 'Death Strikes From The East Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-05": 4}, "title": {"Death Strikes From The East Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40346', '1940 Fox Features syndication', 15, date '1940-06-07', 'day', 'The Sea Serpent Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-07": 4}, "title": {"The Sea Serpent Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40347', '1940 Fox Features syndication', 16, date '1940-06-07', 'day', 'The Sea Serpent Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-07": 4}, "title": {"The Sea Serpent Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40348', '1940 Fox Features syndication', 17, date '1940-06-12', 'day', 'The Frame Up Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-12": 4}, "title": {"The Frame Up Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40349', '1940 Fox Features syndication', 18, date '1940-06-12', 'day', 'The Frame Up Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-12": 4}, "title": {"The Frame Up Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40350', '1940 Fox Features syndication', 19, date '1940-06-14', 'day', 'Spirits Don''t Talk Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-14": 4}, "title": {"Spirits Don''t Talk Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40351', '1940 Fox Features syndication', 20, date '1940-06-14', 'day', 'Spirits Don''t Talk Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-14": 4}, "title": {"Spirits Don''t Talk Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40359', '1940 Fox Features syndication', 21, date '1940-06-19', 'day', 'Thoroughbreds Always Come Through Part 1', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-06-19": 4}, "title": {"Thoroughbreds Always Come Through Part 1": 2, "Thoroughbreds Always Come Through 1": 2}}'::jsonb, '{"title": {"Thoroughbreds Always Come Through 1": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40360', '1940 Fox Features syndication', 22, date '1940-06-19', 'day', 'Thoroughbreds Always Come Through Part 2', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-06-19": 4}, "title": {"Thoroughbreds Always Come Through Part 2": 2, "Thoroughbreds Always Come Through 2": 2}}'::jsonb, '{"title": {"Thoroughbreds Always Come Through 2": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40361', '1940 Fox Features syndication', 23, date '1940-06-21', 'day', 'Smashing The Arson Ring Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-21": 4}, "title": {"Smashing The Arson Ring Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40362', '1940 Fox Features syndication', 24, date '1940-06-21', 'day', 'Smashing The Arson Ring Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-21": 4}, "title": {"Smashing The Arson Ring Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40363', '1940 Fox Features syndication', 25, date '1940-06-26', 'day', 'Rounding Up The Payroll Bandits Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-26": 4}, "title": {"Rounding Up The Payroll Bandits Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40364', '1940 Fox Features syndication', 26, date '1940-06-28', 'day', 'Rounding Up The Payroll Bandits Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-06-28": 4}, "title": {"Rounding Up The Payroll Bandits Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40365', '1940 Fox Features syndication', 27, date '1940-07-03', 'day', 'Crime Incorporated Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-03": 4}, "title": {"Crime Incorporated Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40366', '1940 Fox Features syndication', 28, date '1940-07-05', 'day', 'Crime Incorporated Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-05": 4}, "title": {"Crime Incorporated Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40352', '1940 Fox Features syndication', 29, date '1940-07-10', 'day', 'Saved By A Hair Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-10": 4}, "title": {"Saved By A Hair Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40353', '1940 Fox Features syndication', 30, date '1940-07-12', 'day', 'Saved By A Hair Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-12": 4}, "title": {"Saved By A Hair Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:5921', '1940 Fox Features syndication', 31, date '1940-07-17', 'day', 'Finesse In Diamonds Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-17": 4}, "title": {"Finesse In Diamonds Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40354', '1940 Fox Features syndication', 32, date '1940-07-19', 'day', 'Finesse In Diamonds Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-19": 4}, "title": {"Finesse In Diamonds Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40355', '1940 Fox Features syndication', 33, date '1940-07-24', 'day', 'Sabotage Incorporated Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-24": 4}, "title": {"Sabotage Incorporated Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40356', '1940 Fox Features syndication', 34, date '1940-07-26', 'day', 'Sabotage Incorporated Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-26": 4}, "title": {"Sabotage Incorporated Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40357', '1940 Fox Features syndication', 35, date '1940-07-31', 'day', 'Smashing The Restaurant Racket Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-07-31": 4}, "title": {"Smashing The Restaurant Racket Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40358', '1940 Fox Features syndication', 36, date '1940-08-02', 'day', 'Smashing The Restaurant Racket Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-08-02": 4}, "title": {"Smashing The Restaurant Racket Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40367', '1940 Fox Features syndication', 37, date '1940-08-07', 'day', 'Two Rackets In One Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-08-07": 4}, "title": {"Two Rackets In One Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40368', '1940 Fox Features syndication', 38, date '1940-08-09', 'day', 'Two Rackets In One Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-08-09": 4}, "title": {"Two Rackets In One Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40369', '1940 Fox Features syndication', 39, date '1940-08-14', 'day', 'The Underworld Goes Underground Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-08-14": 4}, "title": {"The Underworld Goes Underground Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40370', '1940 Fox Features syndication', 40, date '1940-08-16', 'day', 'The Underworld Goes Underground Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-08-16": 4}, "title": {"The Underworld Goes Underground Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40371', '1940 Fox Features syndication', 41, date '1940-08-21', 'day', 'The Dancing Ghosts Of Rocky Hills Part 1', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-08-21": 4}, "title": {"The Dancing Ghosts Of Rocky Hills Part 1": 2, "Dancing Ghost of Rocky Hill Part 1": 2}}'::jsonb, '{"title": {"Dancing Ghost of Rocky Hill Part 1": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40372', '1940 Fox Features syndication', 42, date '1940-08-23', 'day', 'The Dancing Ghosts Of Rocky Hills Part 2', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-08-23": 4}, "title": {"The Dancing Ghosts Of Rocky Hills Part 2": 2, "Dancing Ghost of Rocky Hill Part 2": 2}}'::jsonb, '{"title": {"Dancing Ghost of Rocky Hill Part 2": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40373', '1940 Fox Features syndication', 43, date '1940-08-28', 'day', 'The Whale Of Pirate''s Folly Part 1', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-08-28": 4}, "title": {"The Whale Of Pirate''s Folly Part 1": 2, "Whale of Pirates Folly Part 1": 2}}'::jsonb, '{"title": {"Whale of Pirates Folly Part 1": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40374', '1940 Fox Features syndication', 44, date '1940-08-30', 'day', 'The Whale Of Pirate''s Folly Part 2', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-08-30": 4}, "title": {"The Whale Of Pirate''s Folly Part 2": 2, "Whale of Pirates Folly Part 2": 2}}'::jsonb, '{"title": {"Whale of Pirates Folly Part 2": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40478', '1940 Fox Features syndication', 45, date '1940-09-04', 'day', 'The Asylum Of Dr. Drear Part 1', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-09-04": 4}, "title": {"The Asylum Of Dr. Drear Part 1": 2, "Asylum of Doctor Drear Part 1": 2}}'::jsonb, '{"title": {"Asylum of Doctor Drear Part 1": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40479', '1940 Fox Features syndication', 46, date '1940-09-06', 'day', 'The Asylum Of Dr. Drear Part 2', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1940-09-06": 4}, "title": {"The Asylum Of Dr. Drear Part 2": 2, "Asylum of Doctor Drear Part 2": 2}}'::jsonb, '{"title": {"Asylum of Doctor Drear Part 2": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:40480', '1940 Fox Features syndication', 47, date '1940-09-11', 'day', 'The Jewel Mystery Of Channel Island Part 1', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-09-11": 4}, "title": {"The Jewel Mystery Of Channel Island Part 1": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:40481', '1940 Fox Features syndication', 48, date '1940-09-13', 'day', 'The Jewel Mystery Of Channel Island Part 2', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1940-09-13": 4}, "title": {"The Jewel Mystery Of Channel Island Part 2": 4}}'::jsonb, '{}'::jsonb, 'agreed');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from blue_beetle_re r join blue_beetle_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'blue-beetle' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join blue_beetle_ep x on x.key = t.episode_key
            where s.slug = 'blue-beetle' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists blue_beetle_map;
create temp table blue_beetle_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'blue-beetle' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from blue_beetle_ep x join blue_beetle_map m on m.key = x.key cross join crv.show s
 where s.slug = 'blue-beetle' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists blue_beetle_alt;
create temp table blue_beetle_alt (key text, title text) on commit drop;
insert into blue_beetle_alt values
  ('goldindex:40332', 'Origin'),
  ('goldindex:40333', 'Smashing the Spy Ring'),
  ('goldindex:40338', 'Blasting the Dynamite Gang Part 1'),
  ('goldindex:40339', 'Blasting the Dynamite Gang Part 2');
insert into crv.episode_title (episode_id, title, title_type_id, notes)
select m.episode_id, a.title, 1, 'Title used by another source (research vote).' from blue_beetle_alt a join blue_beetle_map m on m.key = a.key
 where not exists (select 1 from crv.episode_title t where t.episode_id = m.episode_id and lower(t.title) = lower(a.title))
   and not exists (select 1 from crv.episode e where e.episode_id = m.episode_id and lower(e.title) = lower(a.title));
drop table if exists blue_beetle_np;
create temp table blue_beetle_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into blue_beetle_np values
  ('Jean Grombach', 'Jean', null, 'Grombach', null),
  ('Charles Wojtkoski', 'Charles', null, 'Wojtkoski', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the The Blue Beetle research log (V0127).'
  from blue_beetle_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists blue_beetle_npid;
create temp table blue_beetle_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from blue_beetle_np n;
drop table if exists blue_beetle_cr;
create temp table blue_beetle_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into blue_beetle_cr values
  ('goldindex:40341', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40334', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40340', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40337', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40336', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40338', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40332', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40332', (select person_id from blue_beetle_npid where full_name = 'Jean Grombach'), 'producer', 2, '{}'::text[]),
  ('goldindex:40332', 14782, 'author', 3, '{}'::text[]),
  ('goldindex:40333', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40335', 317, 'actor', 1, '{}'::text[]),
  ('goldindex:40339', 317, 'actor', 1, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from blue_beetle_cr c join blue_beetle_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists blue_beetle_ch;
create temp table blue_beetle_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from blue_beetle_cr c join blue_beetle_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from blue_beetle_ch x cross join crv.show s where s.slug = 'blue-beetle'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'blue-beetle' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from blue_beetle_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from blue_beetle_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists blue_beetle_sc;
create temp table blue_beetle_sc (person_id bigint, role text, notes text) on commit drop;
insert into blue_beetle_sc values
  (317, 'actor', 'As The Blue Beetle, Dan Garrett, Dan Garret / Blue Beetle; in 10 logged episodes (1940)'),
  ((select person_id from blue_beetle_npid where full_name = 'Jean Grombach'), 'producer', 'In 1 logged episode (1940)'),
  (14782, 'author', 'In 1 logged episode (1940)'),
  ((select person_id from blue_beetle_npid where full_name = 'Charles Wojtkoski'), 'author', null);
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from blue_beetle_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'blue-beetle' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join blue_beetle_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from blue_beetle_ep x join blue_beetle_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists blue_beetle_rv;
create temp table blue_beetle_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into blue_beetle_rv values
  ('goldindex:40332', 'title differs', '#1 (1940-05-15): RadioGOLDINdex ''Smashing Dope Ring'' (the same title for #1 and #2; its synopsis: ''the origin story'', a dope peddler) or Haendiges ''Origin'' (archive.org OTRR singles ''Origin Story''; Walter''s file ''Opium Gang-First Sho'')?', 'Smashing Dope Ring (tie, log reading kept); Origin loaded as an alternate title', 'Smashing Dope Ring (RadioGOLDINdex, weight 2); Origin (Haendiges, weight 2); drug ring (otrdownloads)'),
  ('goldindex:40333', 'title differs', '#2 (1940-05-15): RadioGOLDINdex ''Smashing Dope Ring'' (its synopsis: the Commissioner''s daughter kidnapped by the dope ring) or Haendiges ''Smashing the Spy Ring'' (also archive.org OTRR singles)? otrdownloads'' two 05-15 rows (''drug ring'', ''smashing the drug ring'') are both copies of the 05-15 two-chapter file, cited on #1 and #2.', 'Smashing Dope Ring (tie, log reading kept); Smashing the Spy Ring loaded as an alternate title', 'Smashing Dope Ring (RadioGOLDINdex); Smashing the Spy Ring (Haendiges); smashing the drug ring (otrdownloads); Origin and Drug Ring (Walter''s file)'),
  ('goldindex:40338', 'title differs', '#7 (1940-05-24): ''Blasting The Dynamite Ring Part 1'' (RadioGOLDINdex) or ''Blasting the Dynamite Gang Part 1'' (Haendiges; otrdownloads and Walter''s file also say Gang)?', 'Blasting The Dynamite Ring Part 1 (tie, log reading kept); the Gang wording loaded as an alternate title', 'Blasting The Dynamite Ring (RadioGOLDINdex, weight 2); Blasting the Dynamite Gang (Haendiges, weight 2)'),
  ('goldindex:40339', 'title differs', '#8 (1940-05-24): ''Blasting The Dynamite Ring Part 2'' or ''Blasting the Dynamite Gang Part 2''?', 'Blasting The Dynamite Ring Part 2; Gang wording as an alternate title', 'Blasting The Dynamite Ring Part 2 (RadioGOLDINdex); Blasting the Dynamite Gang Part 2 (Haendiges)'),
  ('goldindex:40359', 'title differs', '#21: ''Thoroughbreds Always Come Through Part 1'' or Haendiges ''... Come Through 1''?', 'Thoroughbreds Always Come Through Part 1 (spelling only, no alternate)', 'Thoroughbreds Always Come Through Part 1 (RadioGOLDINdex); Thoroughbreds Always Come Through 1 (Haendiges)'),
  ('goldindex:40360', 'title differs', '#22: ''Thoroughbreds Always Come Through Part 2'' or ''... Come Through 2''?', 'Thoroughbreds Always Come Through Part 2 (spelling only)', 'Thoroughbreds Always Come Through Part 2 (RadioGOLDINdex); Thoroughbreds Always Come Through 2 (Haendiges)'),
  ('goldindex:40371', 'title differs', '#41: ''The Dancing Ghosts Of Rocky Hills Part 1'' or ''Dancing Ghost of Rocky Hill Part 1''?', 'The Dancing Ghosts Of Rocky Hills Part 1 (spelling only)', 'The Dancing Ghosts Of Rocky Hills Part 1 (RadioGOLDINdex); Dancing Ghost of Rocky Hill Part 1 (Haendiges)'),
  ('goldindex:40372', 'title differs', '#42: ''The Dancing Ghosts Of Rocky Hills Part 2'' or ''Dancing Ghost of Rocky Hill Part 2''?', 'The Dancing Ghosts Of Rocky Hills Part 2 (spelling only)', 'The Dancing Ghosts Of Rocky Hills Part 2 (RadioGOLDINdex); Dancing Ghost of Rocky Hill Part 2 (Haendiges)'),
  ('goldindex:40373', 'title differs', '#43: ''The Whale Of Pirate''s Folly Part 1'' or ''Whale of Pirates Folly Part 1''?', 'The Whale Of Pirate''s Folly Part 1 (spelling only)', 'The Whale Of Pirate''s Folly Part 1 (RadioGOLDINdex); Whale of Pirates Folly Part 1 (Haendiges)'),
  ('goldindex:40374', 'title differs', '#44: ''The Whale Of Pirate''s Folly Part 2'' or ''Whale of Pirates Folly Part 2''?', 'The Whale Of Pirate''s Folly Part 2 (spelling only)', 'The Whale Of Pirate''s Folly Part 2 (RadioGOLDINdex); Whale of Pirates Folly Part 2 (Haendiges)'),
  ('goldindex:40478', 'title differs', '#45: ''The Asylum Of Dr. Drear Part 1'' or ''Asylum of Doctor Drear Part 1''?', 'The Asylum Of Dr. Drear Part 1 (spelling only)', 'The Asylum Of Dr. Drear Part 1 (RadioGOLDINdex); Asylum of Doctor Drear Part 1 (Haendiges)'),
  ('goldindex:40479', 'title differs', '#46: ''The Asylum Of Dr. Drear Part 2'' or ''Asylum of Doctor Drear Part 2''?', 'The Asylum Of Dr. Drear Part 2 (spelling only)', 'The Asylum Of Dr. Drear Part 2 (RadioGOLDINdex); Asylum of Doctor Drear Part 2 (Haendiges)'),
  (null, 'run', 'Distribution: Haendiges and RadioGOLDINdex say syndicated (Fox Features), Wikipedia calls it a CBS serial (May 15 - September 13, 1940), OTRR (from Terrace) says ''1938, CBS, 30m, Syndicated''. WBRY Waterbury listings show local half-hours (two chapters) in June-July and still in October 1940. Syndication or CBS?', 'syndicated: release year 1940 for all 48, release dates kept in the research log; OTRR''s 1938 not used', 'syndicated (Haendiges, RadioGOLDINdex); CBS network run (Wikipedia, OTRR)'),
  (null, 'uncertain credit', 'Frank Lovejoy in the title role: Wikipedia (citing Irving) says he left after four episodes; RadioGOLDINdex credits him on #1-10 (''the first ten (or 13) episodes''); otrdownloads says the first 13. RadioGOLDINdex also credits Paul Ford (14781) on #1-10, but its note says only ''the Police Commissioner sounds like Paul Ford''. Keep both as listed?', 'Not credited on episodes (identified by ear only); the existing show credit is left as it is', 'keep; Lovejoy on #1-4 only; drop Paul Ford (identified by ear)'),
  (null, 'uncertain credit', 'Creator of the comic character: RadioGOLDINdex and otrdownloads say Charles Nicholas (14782); Wikipedia says comics historians credit Charles Wojtkoski (and that Charles Nicholas Cuidera also claimed it). Both loaded as author. Right, or is ''Charles Nicholas'' a pen name of one of them?', 'both as author (original character); Charles Wojtkoski new person', 'both; Wojtkoski only; Nicholas only'),
  ('goldindex:40332', 'title', '#1 and #2 both load as ''Smashing Dope Ring'' (RadioGOLDINdex''s title on both). #1''s plot is ''the origin story'' and Haendiges, the OTRR singles and your file call it ''Origin''.', '''Smashing Dope Ring'' with ''Origin'' as alternate', 'keep | #1 = ''Origin''');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: The Blue Beetle', v.category, null, v.taken, v.options, v.question
  from blue_beetle_rv v cross join crv.show s left join blue_beetle_map m on m.key = v.key
 where s.slug = 'blue-beetle'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: The Blue Beetle');
do $$ declare missing int; begin
  select count(*) into missing from blue_beetle_ep x where not exists (select 1 from blue_beetle_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0127: % episodes did not load', missing; end if;
  select count(*) into missing from blue_beetle_cr c join blue_beetle_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0127: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'blue-beetle', 'V0127 episode log loaded');

commit;
