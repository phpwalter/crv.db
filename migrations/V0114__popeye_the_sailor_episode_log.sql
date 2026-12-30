-- V0114: Popeye the Sailor episode log, cast and crew (from crv.research)
--
-- 167 episodes (156 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- goldindex, haendiges, newspaper-listings, otrdownloads, walter.
-- 0 rows left out, 7 merged (crv.research shows/popeye-the-sailor/load.json gives each reason).
-- 32 episode credits, 1 new people, 7 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. No fact is contested by vote: Haendiges' dated log (78 + 78 broadcasts)
--   stands alone for dates and titles, RadioGOLDINdex and otrdownloads add plots and undated recordings. Undated
--   recordings were lined up with Haendiges' year-only titled recordings by plot and title (zoo, Robin Hood, land
--   of the giants, breaks up with Olive) and merged. Haendiges' capitals are given normal case, and plain typing
--   slips in its titles are corrected (Trolly, Beanstock, Polution, Pharoh, Villan, Dual). The 1935-36 broadcasts
--   Haendiges lists as 'Title Unknown' load untitled. The 1938 Popsicle run has no log and loads no episodes.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'popeye-the-sailor' and is_active) then raise exception 'V0114: show popeye-the-sailor not found'; end if; end $$;

drop table if exists popeye_the_sailor_src;
create temp table popeye_the_sailor_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into popeye_the_sailor_src values
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): Popeye the Sailor', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): Popeye the Sailor', 4, 'https://www.otrsite.com/logs/'),
  ('newspaper-listings', 'Newspaper radio listings (any paper): Popeye the Sailor', 6, 'https://www.loc.gov/collections/chronicling-america/'),
  ('otrdownloads', 'oldtimeradiodownloads.com (RadioGOLDINdex notes): Popeye the Sailor', 4, 'https://www.oldtimeradiodownloads.com/'),
  ('walter', 'Walter''s collection (D:\OTR): Popeye the Sailor', 3, null),
  ('wikipedia', 'Wikipedia: Popeye the Sailor', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/popeye-the-sailor).'
  from popeye_the_sailor_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists popeye_the_sailor_ep;
create temp table popeye_the_sailor_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into popeye_the_sailor_ep values
  ('haendiges:undated-156', null, 'At the Zoo', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:undated-156 walter:walter-At_The_Zoo goldindex:52413 otrdownloads:popeye-and-gang-at-the-zoo-1936-xx-xx'),
  ('haendiges:undated-157', null, 'Breaks Up with Olive Oyl', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:undated-157 otrdownloads:popeye-breaks-up-with-olive-1936-xx-xx'),
  ('haendiges:undated-158', null, 'Jack and the Beanstalk', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:undated-158'),
  ('haendiges:undated-159', null, 'Pollution Solution Formula', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:undated-159'),
  ('haendiges:undated-160', null, 'A Race to the Moon', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'agreed', 'haendiges:undated-160 otrdownloads:a-race-to-the-moon-1936-xx-xx walter:walter-A_Race_To_The_Moon'),
  ('haendiges:undated-161', null, 'The River Queen', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'agreed', 'haendiges:undated-161 otrdownloads:the-river-queen-1936-xx-xx walter:walter-The_River_Queen'),
  ('haendiges:undated-162', null, 'Robin Hood', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:undated-162 goldindex:52415 otrdownloads:popeye-the-sailor-36-xx-xx-popeye-meets-robin-hood walter:walter-Popeye_Meets_Robin_Hood'),
  ('haendiges:undated-163', null, 'Lost Penny', date '1935-01-01', 'year', 2, true, false, null, '1935-36 NBC Red (Wheatena)', 'Audition (Haendiges, 1935).', 'single-source', 'haendiges:undated-163'),
  ('haendiges:undated-164', null, 'Sweetpea Is Missing at the Circus', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:undated-164 walter:walter-Sweetpea_Is_Missing_At_The_Circus'),
  ('haendiges:undated-165', null, 'Wimpy & Matey Are in the Land of the Giants', date '1935-01-01', 'year', 1, true, false, null, '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:undated-165 goldindex:52414 otrdownloads:popeye-the-sailor-36-xx-xx-popeye-meets-the-giant walter:walter-Popeye_Meets_The_Giant'),
  ('goldindex:52103', 1, 'Popeye vs. the Trolley', date '1935-09-10', 'day', 1, true, false, date '1935-09-10', '1935-36 NBC Red (Wheatena)', null, 'agreed', 'goldindex:52103 haendiges:1-1935-09-10'),
  ('haendiges:2-1935-09-12', 2, null, date '1935-09-12', 'day', 1, null, false, date '1935-09-12', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:2-1935-09-12'),
  ('haendiges:3-1935-09-14', 3, null, date '1935-09-14', 'day', 1, null, false, date '1935-09-14', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:3-1935-09-14'),
  ('haendiges:4-1935-09-17', 4, null, date '1935-09-17', 'day', 1, null, false, date '1935-09-17', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:4-1935-09-17'),
  ('haendiges:5-1935-09-19', 5, null, date '1935-09-19', 'day', 1, null, false, date '1935-09-19', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:5-1935-09-19'),
  ('haendiges:6-1935-09-21', 6, null, date '1935-09-21', 'day', 1, null, false, date '1935-09-21', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:6-1935-09-21'),
  ('haendiges:7-1935-09-24', 7, null, date '1935-09-24', 'day', 1, null, false, date '1935-09-24', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:7-1935-09-24'),
  ('haendiges:8-1935-09-26', 8, null, date '1935-09-26', 'day', 1, null, false, date '1935-09-26', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:8-1935-09-26'),
  ('haendiges:9-1935-09-28', 9, null, date '1935-09-28', 'day', 1, null, false, date '1935-09-28', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:9-1935-09-28'),
  ('haendiges:10-1935-10-01', 10, null, date '1935-10-01', 'day', 1, null, false, date '1935-10-01', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:10-1935-10-01'),
  ('haendiges:11-1935-10-03', 11, null, date '1935-10-03', 'day', 1, null, false, date '1935-10-03', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:11-1935-10-03'),
  ('haendiges:12-1935-10-05', 12, null, date '1935-10-05', 'day', 1, null, false, date '1935-10-05', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:12-1935-10-05'),
  ('haendiges:13-1935-10-08', 13, null, date '1935-10-08', 'day', 1, null, false, date '1935-10-08', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:13-1935-10-08'),
  ('haendiges:14-1935-10-10', 14, null, date '1935-10-10', 'day', 1, null, false, date '1935-10-10', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:14-1935-10-10'),
  ('haendiges:15-1935-10-12', 15, null, date '1935-10-12', 'day', 1, null, false, date '1935-10-12', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:15-1935-10-12'),
  ('haendiges:16-1935-10-15', 16, null, date '1935-10-15', 'day', 1, null, false, date '1935-10-15', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:16-1935-10-15'),
  ('haendiges:17-1935-10-17', 17, null, date '1935-10-17', 'day', 1, null, false, date '1935-10-17', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:17-1935-10-17'),
  ('haendiges:18-1935-10-19', 18, null, date '1935-10-19', 'day', 1, null, false, date '1935-10-19', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:18-1935-10-19'),
  ('haendiges:19-1935-10-22', 19, null, date '1935-10-22', 'day', 1, null, false, date '1935-10-22', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:19-1935-10-22'),
  ('haendiges:20-1935-10-24', 20, null, date '1935-10-24', 'day', 1, null, false, date '1935-10-24', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:20-1935-10-24'),
  ('haendiges:21-1935-10-26', 21, null, date '1935-10-26', 'day', 1, null, false, date '1935-10-26', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:21-1935-10-26'),
  ('haendiges:22-1935-10-29', 22, null, date '1935-10-29', 'day', 1, null, false, date '1935-10-29', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:22-1935-10-29'),
  ('haendiges:23-1935-10-31', 23, null, date '1935-10-31', 'day', 1, null, false, date '1935-10-31', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:23-1935-10-31'),
  ('haendiges:24-1935-11-02', 24, null, date '1935-11-02', 'day', 1, null, false, date '1935-11-02', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:24-1935-11-02'),
  ('haendiges:25-1935-11-05', 25, null, date '1935-11-05', 'day', 1, null, false, date '1935-11-05', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:25-1935-11-05'),
  ('haendiges:26-1935-11-07', 26, null, date '1935-11-07', 'day', 1, null, false, date '1935-11-07', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:26-1935-11-07'),
  ('haendiges:27-1935-11-09', 27, null, date '1935-11-09', 'day', 1, null, false, date '1935-11-09', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:27-1935-11-09'),
  ('haendiges:28-1935-11-12', 28, null, date '1935-11-12', 'day', 1, null, false, date '1935-11-12', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:28-1935-11-12'),
  ('haendiges:29-1935-11-14', 29, null, date '1935-11-14', 'day', 1, null, false, date '1935-11-14', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:29-1935-11-14'),
  ('newspaper-listings:1935-11-16-bismarck', 30, null, date '1935-11-16', 'day', 1, null, false, date '1935-11-16', '1935-36 NBC Red (Wheatena)', null, 'agreed', 'newspaper-listings:1935-11-16-bismarck haendiges:30-1935-11-16'),
  ('haendiges:31-1935-11-19', 31, null, date '1935-11-19', 'day', 1, null, false, date '1935-11-19', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:31-1935-11-19'),
  ('haendiges:32-1935-11-21', 32, null, date '1935-11-21', 'day', 1, null, false, date '1935-11-21', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:32-1935-11-21'),
  ('haendiges:33-1935-11-23', 33, null, date '1935-11-23', 'day', 1, null, false, date '1935-11-23', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:33-1935-11-23'),
  ('haendiges:34-1935-11-26', 34, null, date '1935-11-26', 'day', 1, null, false, date '1935-11-26', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:34-1935-11-26'),
  ('haendiges:35-1935-11-28', 35, 'New Outfits', date '1935-11-28', 'day', 1, true, false, date '1935-11-28', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:35-1935-11-28'),
  ('haendiges:36-1935-11-30', 36, null, date '1935-11-30', 'day', 1, null, false, date '1935-11-30', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:36-1935-11-30'),
  ('haendiges:37-1935-12-03', 37, 'Class Cruise Around Manhattan', date '1935-12-03', 'day', 1, true, false, date '1935-12-03', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:37-1935-12-03'),
  ('haendiges:38-1935-12-05', 38, null, date '1935-12-05', 'day', 1, null, false, date '1935-12-05', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:38-1935-12-05'),
  ('haendiges:39-1935-12-07', 39, null, date '1935-12-07', 'day', 1, null, false, date '1935-12-07', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:39-1935-12-07'),
  ('haendiges:40-1935-12-10', 40, null, date '1935-12-10', 'day', 1, null, false, date '1935-12-10', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:40-1935-12-10'),
  ('haendiges:41-1935-12-12', 41, null, date '1935-12-12', 'day', 1, null, false, date '1935-12-12', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:41-1935-12-12'),
  ('haendiges:42-1935-12-14', 42, null, date '1935-12-14', 'day', 1, null, false, date '1935-12-14', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:42-1935-12-14'),
  ('haendiges:43-1935-12-17', 43, null, date '1935-12-17', 'day', 1, null, false, date '1935-12-17', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:43-1935-12-17'),
  ('haendiges:44-1935-12-19', 44, null, date '1935-12-19', 'day', 1, null, false, date '1935-12-19', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:44-1935-12-19'),
  ('haendiges:45-1935-12-21', 45, null, date '1935-12-21', 'day', 1, null, false, date '1935-12-21', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:45-1935-12-21'),
  ('haendiges:46-1935-12-24', 46, null, date '1935-12-24', 'day', 1, null, false, date '1935-12-24', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:46-1935-12-24'),
  ('haendiges:47-1935-12-26', 47, null, date '1935-12-26', 'day', 1, null, false, date '1935-12-26', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:47-1935-12-26'),
  ('haendiges:48-1935-12-28', 48, null, date '1935-12-28', 'day', 1, null, false, date '1935-12-28', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:48-1935-12-28'),
  ('haendiges:49-1935-12-31', 49, null, date '1935-12-31', 'day', 1, null, false, date '1935-12-31', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:49-1935-12-31'),
  ('haendiges:50-1936-01-02', 50, null, date '1936-01-02', 'day', 1, null, false, date '1936-01-02', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:50-1936-01-02'),
  ('haendiges:51-1936-01-04', 51, null, date '1936-01-04', 'day', 1, null, false, date '1936-01-04', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:51-1936-01-04'),
  ('haendiges:52-1936-01-07', 52, null, date '1936-01-07', 'day', 1, null, false, date '1936-01-07', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:52-1936-01-07'),
  ('haendiges:53-1936-01-09', 53, null, date '1936-01-09', 'day', 1, null, false, date '1936-01-09', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:53-1936-01-09'),
  ('haendiges:54-1936-01-11', 54, null, date '1936-01-11', 'day', 1, null, false, date '1936-01-11', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:54-1936-01-11'),
  ('haendiges:55-1936-01-14', 55, null, date '1936-01-14', 'day', 1, null, false, date '1936-01-14', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:55-1936-01-14'),
  ('haendiges:56-1936-01-16', 56, null, date '1936-01-16', 'day', 1, null, false, date '1936-01-16', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:56-1936-01-16'),
  ('haendiges:57-1936-01-18', 57, null, date '1936-01-18', 'day', 1, null, false, date '1936-01-18', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:57-1936-01-18'),
  ('haendiges:58-1936-01-21', 58, null, date '1936-01-21', 'day', 1, null, false, date '1936-01-21', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:58-1936-01-21'),
  ('haendiges:59-1936-01-23', 59, null, date '1936-01-23', 'day', 1, null, false, date '1936-01-23', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:59-1936-01-23'),
  ('haendiges:60-1936-01-25', 60, null, date '1936-01-25', 'day', 1, null, false, date '1936-01-25', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:60-1936-01-25'),
  ('haendiges:61-1936-01-28', 61, null, date '1936-01-28', 'day', 1, null, false, date '1936-01-28', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:61-1936-01-28'),
  ('haendiges:62-1936-01-30', 62, null, date '1936-01-30', 'day', 1, null, false, date '1936-01-30', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:62-1936-01-30'),
  ('haendiges:63-1936-02-01', 63, null, date '1936-02-01', 'day', 1, null, false, date '1936-02-01', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:63-1936-02-01'),
  ('haendiges:64-1936-02-04', 64, null, date '1936-02-04', 'day', 1, null, false, date '1936-02-04', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:64-1936-02-04'),
  ('haendiges:65-1936-02-06', 65, null, date '1936-02-06', 'day', 1, null, false, date '1936-02-06', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:65-1936-02-06'),
  ('haendiges:66-1936-02-08', 66, null, date '1936-02-08', 'day', 1, null, false, date '1936-02-08', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:66-1936-02-08'),
  ('haendiges:67-1936-02-11', 67, null, date '1936-02-11', 'day', 1, null, false, date '1936-02-11', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:67-1936-02-11'),
  ('haendiges:68-1936-02-13', 68, null, date '1936-02-13', 'day', 1, null, false, date '1936-02-13', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:68-1936-02-13'),
  ('haendiges:69-1936-02-15', 69, null, date '1936-02-15', 'day', 1, null, false, date '1936-02-15', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:69-1936-02-15'),
  ('haendiges:70-1936-02-18', 70, null, date '1936-02-18', 'day', 1, null, false, date '1936-02-18', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:70-1936-02-18'),
  ('haendiges:71-1936-02-20', 71, null, date '1936-02-20', 'day', 1, null, false, date '1936-02-20', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:71-1936-02-20'),
  ('haendiges:72-1936-02-22', 72, null, date '1936-02-22', 'day', 1, null, false, date '1936-02-22', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:72-1936-02-22'),
  ('haendiges:73-1936-02-25', 73, null, date '1936-02-25', 'day', 1, null, false, date '1936-02-25', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:73-1936-02-25'),
  ('haendiges:74-1936-02-27', 74, null, date '1936-02-27', 'day', 1, null, false, date '1936-02-27', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:74-1936-02-27'),
  ('haendiges:75-1936-02-29', 75, null, date '1936-02-29', 'day', 1, null, false, date '1936-02-29', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:75-1936-02-29'),
  ('haendiges:76-1936-03-03', 76, null, date '1936-03-03', 'day', 1, null, false, date '1936-03-03', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:76-1936-03-03'),
  ('haendiges:77-1936-03-05', 77, null, date '1936-03-05', 'day', 1, null, false, date '1936-03-05', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:77-1936-03-05'),
  ('haendiges:78-1936-03-07', 78, null, date '1936-03-07', 'day', 1, null, false, date '1936-03-07', '1935-36 NBC Red (Wheatena)', null, 'single-source', 'haendiges:78-1936-03-07'),
  ('haendiges:1-1936-08-31', 79, 'The Heroes Return', date '1936-08-31', 'day', 1, null, false, date '1936-08-31', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:1-1936-08-31'),
  ('haendiges:2-1936-09-02', 80, 'The Auction Sale', date '1936-09-02', 'day', 1, null, false, date '1936-09-02', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:2-1936-09-02'),
  ('haendiges:3-1936-09-04', 81, 'Grand Opening', date '1936-09-04', 'day', 1, null, false, date '1936-09-04', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:3-1936-09-04'),
  ('haendiges:4-1936-09-07', 82, 'Popeye in Africa 1', date '1936-09-07', 'day', 1, null, false, date '1936-09-07', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:4-1936-09-07'),
  ('haendiges:5-1936-09-09', 83, 'Popeye in Africa 2', date '1936-09-09', 'day', 1, null, false, date '1936-09-09', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:5-1936-09-09'),
  ('haendiges:6-1936-09-11', 84, 'Wimpy''s Disgrace', date '1936-09-11', 'day', 1, null, false, date '1936-09-11', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:6-1936-09-11'),
  ('haendiges:7-1936-09-14', 85, 'The Magic Carpet 1', date '1936-09-14', 'day', 1, null, false, date '1936-09-14', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:7-1936-09-14'),
  ('haendiges:8-1936-09-16', 86, 'The Magic Carpet 2', date '1936-09-16', 'day', 1, null, false, date '1936-09-16', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:8-1936-09-16'),
  ('haendiges:9-1936-09-18', 87, 'Popeye in Politics', date '1936-09-18', 'day', 1, null, false, date '1936-09-18', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:9-1936-09-18'),
  ('haendiges:10-1936-09-21', 88, 'Community Sing', date '1936-09-21', 'day', 1, null, false, date '1936-09-21', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:10-1936-09-21'),
  ('haendiges:11-1936-09-23', 89, 'Wimpy Land Slide', date '1936-09-23', 'day', 1, null, false, date '1936-09-23', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:11-1936-09-23'),
  ('haendiges:12-1936-09-25', 90, 'Unhand Me Villain', date '1936-09-25', 'day', 1, null, false, date '1936-09-25', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:12-1936-09-25'),
  ('haendiges:13-1936-09-28', 91, 'Rip Van Popeye 1', date '1936-09-28', 'day', 1, null, false, date '1936-09-28', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:13-1936-09-28'),
  ('haendiges:14-1936-09-30', 92, 'Rip Van Popeye 2', date '1936-09-30', 'day', 1, null, false, date '1936-09-30', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:14-1936-09-30'),
  ('haendiges:15-1936-10-02', 93, 'Rip Van Popeye 3', date '1936-10-02', 'day', 1, null, false, date '1936-10-02', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:15-1936-10-02'),
  ('haendiges:16-1936-10-05', 94, 'Campaign Tactics', date '1936-10-05', 'day', 1, null, false, date '1936-10-05', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:16-1936-10-05'),
  ('haendiges:17-1936-10-07', 95, 'The Complete Anglers', date '1936-10-07', 'day', 1, null, false, date '1936-10-07', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:17-1936-10-07'),
  ('haendiges:18-1936-10-09', 96, 'The Unveiling', date '1936-10-09', 'day', 1, null, false, date '1936-10-09', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:18-1936-10-09'),
  ('haendiges:19-1936-10-12', 97, 'The Living Statue', date '1936-10-12', 'day', 1, null, false, date '1936-10-12', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:19-1936-10-12'),
  ('haendiges:20-1936-10-14', 98, 'The Barbecue', date '1936-10-14', 'day', 1, null, false, date '1936-10-14', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:20-1936-10-14'),
  ('haendiges:21-1936-10-16', 99, 'The Galley Slaves', date '1936-10-16', 'day', 1, null, false, date '1936-10-16', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:21-1936-10-16'),
  ('haendiges:22-1936-10-19', 100, 'The Old Mill', date '1936-10-19', 'day', 1, null, false, date '1936-10-19', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:22-1936-10-19'),
  ('haendiges:23-1936-10-21', 101, 'Popeye Goes Roller Skating', date '1936-10-21', 'day', 1, null, false, date '1936-10-21', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:23-1936-10-21'),
  ('haendiges:24-1936-10-23', 102, 'The Submarine', date '1936-10-23', 'day', 1, null, false, date '1936-10-23', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:24-1936-10-23'),
  ('haendiges:25-1936-10-26', 103, 'Old King Cole', date '1936-10-26', 'day', 1, null, false, date '1936-10-26', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:25-1936-10-26'),
  ('haendiges:26-1936-10-28', 104, 'Rest Cure in Yellowstone', date '1936-10-28', 'day', 1, null, false, date '1936-10-28', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:26-1936-10-28'),
  ('haendiges:27-1936-10-30', 105, 'Popeye''s Halloween Program', date '1936-10-30', 'day', 1, null, false, date '1936-10-30', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:27-1936-10-30'),
  ('haendiges:28-1936-11-02', 106, 'Popeye in India 1', date '1936-11-02', 'day', 1, null, false, date '1936-11-02', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:28-1936-11-02'),
  ('haendiges:29-1936-11-04', 107, 'Popeye in India 2', date '1936-11-04', 'day', 1, null, false, date '1936-11-04', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:29-1936-11-04'),
  ('haendiges:30-1936-11-06', 108, 'Popeye in India 3', date '1936-11-06', 'day', 1, null, false, date '1936-11-06', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:30-1936-11-06'),
  ('haendiges:31-1936-11-09', 109, 'Little Red Riding Hood', date '1936-11-09', 'day', 1, null, false, date '1936-11-09', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:31-1936-11-09'),
  ('haendiges:32-1936-11-11', 110, 'Mountain Land Slide', date '1936-11-11', 'day', 1, null, false, date '1936-11-11', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:32-1936-11-11'),
  ('haendiges:33-1936-11-13', 111, 'Popeye and the Three Bears', date '1936-11-13', 'day', 1, null, false, date '1936-11-13', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:33-1936-11-13'),
  ('haendiges:34-1936-11-16', 112, 'Humpty-Wimpy', date '1936-11-16', 'day', 1, null, false, date '1936-11-16', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:34-1936-11-16'),
  ('haendiges:35-1936-11-18', 113, 'The Curiosity Shop', date '1936-11-18', 'day', 1, null, false, date '1936-11-18', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:35-1936-11-18'),
  ('haendiges:36-1936-11-20', 114, 'Popeye and Delilah', date '1936-11-20', 'day', 1, null, false, date '1936-11-20', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:36-1936-11-20'),
  ('haendiges:37-1936-11-23', 115, 'Popeye at Dancing Class', date '1936-11-23', 'day', 1, null, false, date '1936-11-23', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:37-1936-11-23'),
  ('haendiges:38-1936-11-25', 116, 'The Turkey Talks', date '1936-11-25', 'day', 1, null, false, date '1936-11-25', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:38-1936-11-25'),
  ('haendiges:39-1936-11-27', 117, 'Carmen', date '1936-11-27', 'day', 1, null, false, date '1936-11-27', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:39-1936-11-27'),
  ('haendiges:40-1936-11-30', 118, 'Popeye and Pooka-Hauntess', date '1936-11-30', 'day', 1, null, false, date '1936-11-30', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:40-1936-11-30'),
  ('haendiges:41-1936-12-02', 119, 'Black Diamonds', date '1936-12-02', 'day', 1, null, false, date '1936-12-02', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:41-1936-12-02'),
  ('haendiges:42-1936-12-04', 120, 'Popeye in Toyland', date '1936-12-04', 'day', 1, null, false, date '1936-12-04', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:42-1936-12-04'),
  ('haendiges:43-1936-12-07', 121, 'Rounding the Horn', date '1936-12-07', 'day', 1, null, false, date '1936-12-07', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:43-1936-12-07'),
  ('haendiges:44-1936-12-09', 122, 'Popeye Plays the Piper', date '1936-12-09', 'day', 1, null, false, date '1936-12-09', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:44-1936-12-09'),
  ('haendiges:45-1936-12-11', 123, 'Popeye on Mount Olympus', date '1936-12-11', 'day', 1, null, false, date '1936-12-11', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:45-1936-12-11'),
  ('haendiges:46-1936-12-14', 124, 'Popeye in Porcelain', date '1936-12-14', 'day', 1, null, false, date '1936-12-14', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:46-1936-12-14'),
  ('haendiges:47-1936-12-16', 125, 'Popeye and the Birds', date '1936-12-16', 'day', 1, null, false, date '1936-12-16', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:47-1936-12-16'),
  ('haendiges:48-1936-12-18', 126, 'Popeye and Jack Frost', date '1936-12-18', 'day', 1, null, false, date '1936-12-18', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:48-1936-12-18'),
  ('haendiges:49-1936-12-21', 127, 'Popeye and Old Man Pharaoh', date '1936-12-21', 'day', 1, null, false, date '1936-12-21', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:49-1936-12-21'),
  ('haendiges:50-1936-12-23', 128, 'Popeye and the Organ Grinder', date '1936-12-23', 'day', 1, null, false, date '1936-12-23', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:50-1936-12-23'),
  ('haendiges:51-1936-12-25', 129, 'Christmas Spirit', date '1936-12-25', 'day', 1, null, false, date '1936-12-25', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:51-1936-12-25'),
  ('haendiges:52-1936-12-28', 130, 'Sir Walter Popeye and Ka-Wan Bess', date '1936-12-28', 'day', 1, null, false, date '1936-12-28', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:52-1936-12-28'),
  ('haendiges:53-1936-12-30', 131, 'The Bicycle Marathon', date '1936-12-30', 'day', 1, null, false, date '1936-12-30', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:53-1936-12-30'),
  ('haendiges:54-1937-01-01', 132, 'Popeye and Snow Drop', date '1937-01-01', 'day', 1, null, false, date '1937-01-01', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:54-1937-01-01'),
  ('haendiges:55-1937-01-04', 133, 'Noah''s Ark', date '1937-01-04', 'day', 1, null, false, date '1937-01-04', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:55-1937-01-04'),
  ('haendiges:56-1937-01-06', 134, 'Sunken Treasure', date '1937-01-06', 'day', 1, null, false, date '1937-01-06', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:56-1937-01-06'),
  ('haendiges:57-1937-01-08', 135, 'Calamity Olive and Wild Bill Popeye', date '1937-01-08', 'day', 1, null, false, date '1937-01-08', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:57-1937-01-08'),
  ('haendiges:58-1937-01-11', 136, 'Sir Popeye, the Peerless Knight', date '1937-01-11', 'day', 1, null, false, date '1937-01-11', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:58-1937-01-11'),
  ('haendiges:59-1937-01-13', 137, 'Popeye in the Gymnasium', date '1937-01-13', 'day', 1, null, false, date '1937-01-13', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:59-1937-01-13'),
  ('haendiges:60-1937-01-15', 138, 'Popeye and Alexander the Great', date '1937-01-15', 'day', 1, null, false, date '1937-01-15', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:60-1937-01-15'),
  ('haendiges:61-1937-01-18', 139, 'William Popeye Tell', date '1937-01-18', 'day', 1, null, false, date '1937-01-18', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:61-1937-01-18'),
  ('haendiges:62-1937-01-20', 140, 'Scrap Iron Yard', date '1937-01-20', 'day', 1, null, false, date '1937-01-20', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:62-1937-01-20'),
  ('haendiges:63-1937-01-22', 141, 'Olive Who Lived in a Shoe', date '1937-01-22', 'day', 1, null, false, date '1937-01-22', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:63-1937-01-22'),
  ('haendiges:64-1937-01-25', 142, 'Popeye Makes Rain', date '1937-01-25', 'day', 1, null, false, date '1937-01-25', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:64-1937-01-25'),
  ('haendiges:65-1937-01-27', 143, 'Popeye Fights a Duel', date '1937-01-27', 'day', 1, null, false, date '1937-01-27', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:65-1937-01-27'),
  ('haendiges:66-1937-01-29', 144, 'The Horse Show', date '1937-01-29', 'day', 1, null, false, date '1937-01-29', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:66-1937-01-29'),
  ('haendiges:67-1937-02-01', 145, 'Popeye and Father Time', date '1937-02-01', 'day', 1, null, false, date '1937-02-01', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:67-1937-02-01'),
  ('haendiges:68-1937-02-03', 146, 'Popeye Does a Little Road Building', date '1937-02-03', 'day', 1, null, false, date '1937-02-03', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:68-1937-02-03'),
  ('haendiges:69-1937-02-05', 147, 'The Ainsheenk Marineer', date '1937-02-05', 'day', 1, null, false, date '1937-02-05', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:69-1937-02-05'),
  ('haendiges:70-1937-02-08', 148, 'Wimp, Grand Lama of Tibet', date '1937-02-08', 'day', 1, null, false, date '1937-02-08', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:70-1937-02-08'),
  ('haendiges:71-1937-02-10', 149, 'The Ghost Ship', date '1937-02-10', 'day', 1, null, false, date '1937-02-10', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:71-1937-02-10'),
  ('haendiges:72-1937-02-12', 150, 'Matey Revere', date '1937-02-12', 'day', 1, null, false, date '1937-02-12', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:72-1937-02-12'),
  ('haendiges:73-1937-02-15', 151, 'Matel Hansel and Marjorie Gretel', date '1937-02-15', 'day', 1, null, false, date '1937-02-15', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:73-1937-02-15'),
  ('haendiges:74-1937-02-17', 152, 'Sir Isaac Wimpy Newton', date '1937-02-17', 'day', 1, null, false, date '1937-02-17', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:74-1937-02-17'),
  ('haendiges:75-1937-02-19', 153, 'Popeye Gulliver', date '1937-02-19', 'day', 1, null, false, date '1937-02-19', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:75-1937-02-19'),
  ('haendiges:76-1937-02-22', 154, 'Popeye Romeo and Olive Juliet', date '1937-02-22', 'day', 1, null, false, date '1937-02-22', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:76-1937-02-22'),
  ('haendiges:77-1937-02-24', 155, 'Don Quixote Popeye', date '1937-02-24', 'day', 1, null, false, date '1937-02-24', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:77-1937-02-24'),
  ('haendiges:78-1937-02-24', 156, 'China Clipper', date '1937-02-24', 'day', 1, null, false, date '1937-02-24', '1936-37 WABC/CBS (Wheatena)', null, 'single-source', 'haendiges:78-1937-02-24'),
  ('goldindex:104435', null, null, null, null, 2, true, false, null, null, 'Audition on an Orthacoustic transcription ending with an NBC system cue; Popeye and Olive plan to adopt Skinny (RadioGOLDINdex). Date unknown.', 'single-source', 'goldindex:104435');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Children'), 'loaded', '[{"label": "1935-36 NBC Red (Wheatena)", "from": "1935-09-10", "to": "1936-03-31", "notes": "Tue/Thu/Sat 7:15 pm ET, WEAF/NBC Red, Wheatena sponsor. Two 13-week cycles (second from 1935-12-10); Detmar Poppen then Floyd Buckley as Popeye. Haendiges lists 78 episodes to 1936-03-07; the older Wikipedia text quoted by oldtimeradiodownloads says 87 to 1936-03-28."}, {"label": "1936-37 WABC/CBS (Wheatena)", "from": "1936-08-31", "to": "1937-02-28", "notes": "Mon/Wed/Fri 7:15 pm ET, WABC-Columbia. Floyd Buckley. Haendiges lists 78 episodes with titles, 1936-08-31 to 1937-02-24 (two shows dated 02-24; last ''China Clipper''). Haendiges calls the network ABC/WABC; contemporary newspaper says WABC-Columbia (CBS)."}, {"label": "1938 CBS (Popsicle)", "from": "1938-05-02", "to": "1938-07-29", "notes": "Three nights a week, 6:15 pm, new cast (Don Costello, Jean Roy, Everett Sloane, Jay Jostyn). No episode log found."}]',
       'shows/popeye-the-sailor/dossier.md', 6, 'Walter''s files: D:\OTR\Shows\Comedy\popeye. Replays are airings. Wikipedia (radio series article) has no episode list.'
  from crv.show s where s.slug = 'popeye-the-sailor' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'popeye-the-sailor' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists popeye_the_sailor_re;
create temp table popeye_the_sailor_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into popeye_the_sailor_re values
  ('haendiges:undated-156', '1935-36 NBC Red (Wheatena)', 1, date '1935-01-01', 'year', 'At the Zoo', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"AT THE ZOO": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:undated-157', '1935-36 NBC Red (Wheatena)', 2, date '1935-01-01', 'year', 'Breaks Up with Olive Oyl', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"BREAKS UP WITH OLIVE OYL": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:undated-158', '1935-36 NBC Red (Wheatena)', 3, date '1935-01-01', 'year', 'Jack and the Beanstalk', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"JACK AND THE BEANSTOCK": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:undated-159', '1935-36 NBC Red (Wheatena)', 4, date '1935-01-01', 'year', 'Pollution Solution Formula', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"POLUTION SOLUTION FORMULA": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:undated-160', '1935-36 NBC Red (Wheatena)', 5, date '1935-01-01', 'year', 'A Race to the Moon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"A RACE TO THE MOON": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:undated-161', '1935-36 NBC Red (Wheatena)', 6, date '1935-01-01', 'year', 'The River Queen', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"THE RIVER QUEEN": 4}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:undated-162', '1935-36 NBC Red (Wheatena)', 7, date '1935-01-01', 'year', 'Robin Hood', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"ROBIN HOOD": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:undated-163', '1935-36 NBC Red (Wheatena)', 8, date '1935-01-01', 'year', 'Lost Penny', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"LOST PENNY": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:undated-164', '1935-36 NBC Red (Wheatena)', 9, date '1935-01-01', 'year', 'Sweetpea Is Missing at the Circus', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"SWEETPEA IS MISSING AT THE CIRCUS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:undated-165', '1935-36 NBC Red (Wheatena)', 10, date '1935-01-01', 'year', 'Wimpy & Matey Are in the Land of the Giants', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935": 2}, "title": {"WIMPY & MATEY ARE IN THE LAND OF THE GIANTS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:52103', '1935-36 NBC Red (Wheatena)', 11, date '1935-09-10', 'day', 'Popeye vs. the Trolley', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1935-09-10": 4}, "title": {"POPEYE VS THE TROLLY": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:2-1935-09-12', '1935-36 NBC Red (Wheatena)', 12, date '1935-09-12', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-09-12": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:3-1935-09-14', '1935-36 NBC Red (Wheatena)', 13, date '1935-09-14', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-09-14": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:4-1935-09-17', '1935-36 NBC Red (Wheatena)', 14, date '1935-09-17', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-09-17": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:5-1935-09-19', '1935-36 NBC Red (Wheatena)', 15, date '1935-09-19', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-09-19": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:6-1935-09-21', '1935-36 NBC Red (Wheatena)', 16, date '1935-09-21', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-09-21": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:7-1935-09-24', '1935-36 NBC Red (Wheatena)', 17, date '1935-09-24', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-09-24": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:8-1935-09-26', '1935-36 NBC Red (Wheatena)', 18, date '1935-09-26', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-09-26": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:9-1935-09-28', '1935-36 NBC Red (Wheatena)', 19, date '1935-09-28', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-09-28": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:10-1935-10-01', '1935-36 NBC Red (Wheatena)', 20, date '1935-10-01', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:11-1935-10-03', '1935-36 NBC Red (Wheatena)', 21, date '1935-10-03', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-03": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:12-1935-10-05', '1935-36 NBC Red (Wheatena)', 22, date '1935-10-05', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-05": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:13-1935-10-08', '1935-36 NBC Red (Wheatena)', 23, date '1935-10-08', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-08": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:14-1935-10-10', '1935-36 NBC Red (Wheatena)', 24, date '1935-10-10', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-10": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:15-1935-10-12', '1935-36 NBC Red (Wheatena)', 25, date '1935-10-12', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-12": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:16-1935-10-15', '1935-36 NBC Red (Wheatena)', 26, date '1935-10-15', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-15": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:17-1935-10-17', '1935-36 NBC Red (Wheatena)', 27, date '1935-10-17', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-17": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:18-1935-10-19', '1935-36 NBC Red (Wheatena)', 28, date '1935-10-19', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-19": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:19-1935-10-22', '1935-36 NBC Red (Wheatena)', 29, date '1935-10-22', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-22": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:20-1935-10-24', '1935-36 NBC Red (Wheatena)', 30, date '1935-10-24', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-24": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:21-1935-10-26', '1935-36 NBC Red (Wheatena)', 31, date '1935-10-26', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-26": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:22-1935-10-29', '1935-36 NBC Red (Wheatena)', 32, date '1935-10-29', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-29": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:23-1935-10-31', '1935-36 NBC Red (Wheatena)', 33, date '1935-10-31', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-10-31": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:24-1935-11-02', '1935-36 NBC Red (Wheatena)', 34, date '1935-11-02', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-02": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:25-1935-11-05', '1935-36 NBC Red (Wheatena)', 35, date '1935-11-05', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-05": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:26-1935-11-07', '1935-36 NBC Red (Wheatena)', 36, date '1935-11-07', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-07": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:27-1935-11-09', '1935-36 NBC Red (Wheatena)', 37, date '1935-11-09', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-09": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:28-1935-11-12', '1935-36 NBC Red (Wheatena)', 38, date '1935-11-12', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-12": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:29-1935-11-14', '1935-36 NBC Red (Wheatena)', 39, date '1935-11-14', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-14": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('newspaper-listings:1935-11-16-bismarck', '1935-36 NBC Red (Wheatena)', 40, date '1935-11-16', 'day', null, null, '{"status": "agreed"}'::jsonb, '{"air_date": {"1935-11-16": 6}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:31-1935-11-19', '1935-36 NBC Red (Wheatena)', 41, date '1935-11-19', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-19": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:32-1935-11-21', '1935-36 NBC Red (Wheatena)', 42, date '1935-11-21', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-21": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:33-1935-11-23', '1935-36 NBC Red (Wheatena)', 43, date '1935-11-23', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-23": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:34-1935-11-26', '1935-36 NBC Red (Wheatena)', 44, date '1935-11-26', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-26": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:35-1935-11-28', '1935-36 NBC Red (Wheatena)', 45, date '1935-11-28', 'day', 'New Outfits', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-28": 2}, "title": {"NEW OUTFITS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:36-1935-11-30', '1935-36 NBC Red (Wheatena)', 46, date '1935-11-30', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-11-30": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:37-1935-12-03', '1935-36 NBC Red (Wheatena)', 47, date '1935-12-03', 'day', 'Class Cruise Around Manhattan', true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-03": 2}, "title": {"CLASS CRUISE AROUND MANHATTAN": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:38-1935-12-05', '1935-36 NBC Red (Wheatena)', 48, date '1935-12-05', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-05": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:39-1935-12-07', '1935-36 NBC Red (Wheatena)', 49, date '1935-12-07', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-07": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:40-1935-12-10', '1935-36 NBC Red (Wheatena)', 50, date '1935-12-10', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-10": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:41-1935-12-12', '1935-36 NBC Red (Wheatena)', 51, date '1935-12-12', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-12": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:42-1935-12-14', '1935-36 NBC Red (Wheatena)', 52, date '1935-12-14', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-14": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:43-1935-12-17', '1935-36 NBC Red (Wheatena)', 53, date '1935-12-17', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-17": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:44-1935-12-19', '1935-36 NBC Red (Wheatena)', 54, date '1935-12-19', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-19": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:45-1935-12-21', '1935-36 NBC Red (Wheatena)', 55, date '1935-12-21', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-21": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:46-1935-12-24', '1935-36 NBC Red (Wheatena)', 56, date '1935-12-24', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-24": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:47-1935-12-26', '1935-36 NBC Red (Wheatena)', 57, date '1935-12-26', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-26": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:48-1935-12-28', '1935-36 NBC Red (Wheatena)', 58, date '1935-12-28', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-28": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:49-1935-12-31', '1935-36 NBC Red (Wheatena)', 59, date '1935-12-31', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1935-12-31": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:50-1936-01-02', '1935-36 NBC Red (Wheatena)', 60, date '1936-01-02', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-02": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:51-1936-01-04', '1935-36 NBC Red (Wheatena)', 61, date '1936-01-04', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-04": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:52-1936-01-07', '1935-36 NBC Red (Wheatena)', 62, date '1936-01-07', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-07": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:53-1936-01-09', '1935-36 NBC Red (Wheatena)', 63, date '1936-01-09', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-09": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:54-1936-01-11', '1935-36 NBC Red (Wheatena)', 64, date '1936-01-11', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-11": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:55-1936-01-14', '1935-36 NBC Red (Wheatena)', 65, date '1936-01-14', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-14": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:56-1936-01-16', '1935-36 NBC Red (Wheatena)', 66, date '1936-01-16', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-16": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:57-1936-01-18', '1935-36 NBC Red (Wheatena)', 67, date '1936-01-18', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-18": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:58-1936-01-21', '1935-36 NBC Red (Wheatena)', 68, date '1936-01-21', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-21": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:59-1936-01-23', '1935-36 NBC Red (Wheatena)', 69, date '1936-01-23', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-23": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:60-1936-01-25', '1935-36 NBC Red (Wheatena)', 70, date '1936-01-25', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-25": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:61-1936-01-28', '1935-36 NBC Red (Wheatena)', 71, date '1936-01-28', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-28": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:62-1936-01-30', '1935-36 NBC Red (Wheatena)', 72, date '1936-01-30', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-01-30": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:63-1936-02-01', '1935-36 NBC Red (Wheatena)', 73, date '1936-02-01', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:64-1936-02-04', '1935-36 NBC Red (Wheatena)', 74, date '1936-02-04', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-04": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:65-1936-02-06', '1935-36 NBC Red (Wheatena)', 75, date '1936-02-06', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-06": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:66-1936-02-08', '1935-36 NBC Red (Wheatena)', 76, date '1936-02-08', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-08": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:67-1936-02-11', '1935-36 NBC Red (Wheatena)', 77, date '1936-02-11', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-11": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:68-1936-02-13', '1935-36 NBC Red (Wheatena)', 78, date '1936-02-13', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-13": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:69-1936-02-15', '1935-36 NBC Red (Wheatena)', 79, date '1936-02-15', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-15": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:70-1936-02-18', '1935-36 NBC Red (Wheatena)', 80, date '1936-02-18', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-18": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:71-1936-02-20', '1935-36 NBC Red (Wheatena)', 81, date '1936-02-20', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-20": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:72-1936-02-22', '1935-36 NBC Red (Wheatena)', 82, date '1936-02-22', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-22": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:73-1936-02-25', '1935-36 NBC Red (Wheatena)', 83, date '1936-02-25', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-25": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:74-1936-02-27', '1935-36 NBC Red (Wheatena)', 84, date '1936-02-27', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-27": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:75-1936-02-29', '1935-36 NBC Red (Wheatena)', 85, date '1936-02-29', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-02-29": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:76-1936-03-03', '1935-36 NBC Red (Wheatena)', 86, date '1936-03-03', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-03-03": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:77-1936-03-05', '1935-36 NBC Red (Wheatena)', 87, date '1936-03-05', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-03-05": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:78-1936-03-07', '1935-36 NBC Red (Wheatena)', 88, date '1936-03-07', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-03-07": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:1-1936-08-31', '1936-37 WABC/CBS (Wheatena)', 89, date '1936-08-31', 'day', 'The Heroes Return', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-08-31": 2}, "title": {"THE HEROES RETURN": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:2-1936-09-02', '1936-37 WABC/CBS (Wheatena)', 90, date '1936-09-02', 'day', 'The Auction Sale', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-02": 2}, "title": {"THE AUCTION SALE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:3-1936-09-04', '1936-37 WABC/CBS (Wheatena)', 91, date '1936-09-04', 'day', 'Grand Opening', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-04": 2}, "title": {"GRAND OPENING": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:4-1936-09-07', '1936-37 WABC/CBS (Wheatena)', 92, date '1936-09-07', 'day', 'Popeye in Africa 1', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-07": 2}, "title": {"POPEYE IN AFRICA 1": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:5-1936-09-09', '1936-37 WABC/CBS (Wheatena)', 93, date '1936-09-09', 'day', 'Popeye in Africa 2', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-09": 2}, "title": {"POPEYE IN AFRICA 2": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:6-1936-09-11', '1936-37 WABC/CBS (Wheatena)', 94, date '1936-09-11', 'day', 'Wimpy''s Disgrace', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-11": 2}, "title": {"WIMPY''S DISGRACE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:7-1936-09-14', '1936-37 WABC/CBS (Wheatena)', 95, date '1936-09-14', 'day', 'The Magic Carpet 1', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-14": 2}, "title": {"THE MAGIC CARPET 1": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:8-1936-09-16', '1936-37 WABC/CBS (Wheatena)', 96, date '1936-09-16', 'day', 'The Magic Carpet 2', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-16": 2}, "title": {"THE MAGIC CARPET 2": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:9-1936-09-18', '1936-37 WABC/CBS (Wheatena)', 97, date '1936-09-18', 'day', 'Popeye in Politics', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-18": 2}, "title": {"POPEYE IN POLITICS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:10-1936-09-21', '1936-37 WABC/CBS (Wheatena)', 98, date '1936-09-21', 'day', 'Community Sing', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-21": 2}, "title": {"COMMUNITY SING": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:11-1936-09-23', '1936-37 WABC/CBS (Wheatena)', 99, date '1936-09-23', 'day', 'Wimpy Land Slide', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-23": 2}, "title": {"WIMPY LAND SLIDE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:12-1936-09-25', '1936-37 WABC/CBS (Wheatena)', 100, date '1936-09-25', 'day', 'Unhand Me Villain', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-25": 2}, "title": {"UNHAND ME VILLAN": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:13-1936-09-28', '1936-37 WABC/CBS (Wheatena)', 101, date '1936-09-28', 'day', 'Rip Van Popeye 1', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-28": 2}, "title": {"RIP VAN POPEYE 1": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:14-1936-09-30', '1936-37 WABC/CBS (Wheatena)', 102, date '1936-09-30', 'day', 'Rip Van Popeye 2', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-09-30": 2}, "title": {"RIP VAN POPEYE 2": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:15-1936-10-02', '1936-37 WABC/CBS (Wheatena)', 103, date '1936-10-02', 'day', 'Rip Van Popeye 3', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-02": 2}, "title": {"RIP VAN POPEYE 3": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:16-1936-10-05', '1936-37 WABC/CBS (Wheatena)', 104, date '1936-10-05', 'day', 'Campaign Tactics', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-05": 2}, "title": {"CAMPAIGN TACTICS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:17-1936-10-07', '1936-37 WABC/CBS (Wheatena)', 105, date '1936-10-07', 'day', 'The Complete Anglers', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-07": 2}, "title": {"THE COMPLETE ANGLERS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:18-1936-10-09', '1936-37 WABC/CBS (Wheatena)', 106, date '1936-10-09', 'day', 'The Unveiling', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-09": 2}, "title": {"THE UNVEILING": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:19-1936-10-12', '1936-37 WABC/CBS (Wheatena)', 107, date '1936-10-12', 'day', 'The Living Statue', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-12": 2}, "title": {"THE LIVING STATUE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:20-1936-10-14', '1936-37 WABC/CBS (Wheatena)', 108, date '1936-10-14', 'day', 'The Barbecue', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-14": 2}, "title": {"THE BARBECUE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:21-1936-10-16', '1936-37 WABC/CBS (Wheatena)', 109, date '1936-10-16', 'day', 'The Galley Slaves', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-16": 2}, "title": {"THE GALLEY SLAVES": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:22-1936-10-19', '1936-37 WABC/CBS (Wheatena)', 110, date '1936-10-19', 'day', 'The Old Mill', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-19": 2}, "title": {"THE OLD MILL": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:23-1936-10-21', '1936-37 WABC/CBS (Wheatena)', 111, date '1936-10-21', 'day', 'Popeye Goes Roller Skating', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-21": 2}, "title": {"POPEYE GOES ROLLER SKATING": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:24-1936-10-23', '1936-37 WABC/CBS (Wheatena)', 112, date '1936-10-23', 'day', 'The Submarine', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-23": 2}, "title": {"THE SUBMARINE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:25-1936-10-26', '1936-37 WABC/CBS (Wheatena)', 113, date '1936-10-26', 'day', 'Old King Cole', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-26": 2}, "title": {"OLD KING COLE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:26-1936-10-28', '1936-37 WABC/CBS (Wheatena)', 114, date '1936-10-28', 'day', 'Rest Cure in Yellowstone', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-28": 2}, "title": {"REST CURE IN YELLOWSTONE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:27-1936-10-30', '1936-37 WABC/CBS (Wheatena)', 115, date '1936-10-30', 'day', 'Popeye''s Halloween Program', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-10-30": 2}, "title": {"POPEYE''S HALLOWEEN PROGRAM": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:28-1936-11-02', '1936-37 WABC/CBS (Wheatena)', 116, date '1936-11-02', 'day', 'Popeye in India 1', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-02": 2}, "title": {"POPEYE IN INDIA 1": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:29-1936-11-04', '1936-37 WABC/CBS (Wheatena)', 117, date '1936-11-04', 'day', 'Popeye in India 2', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-04": 2}, "title": {"POPEYE IN INDIA 2": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:30-1936-11-06', '1936-37 WABC/CBS (Wheatena)', 118, date '1936-11-06', 'day', 'Popeye in India 3', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-06": 2}, "title": {"POPEYE IN INDIA 3": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:31-1936-11-09', '1936-37 WABC/CBS (Wheatena)', 119, date '1936-11-09', 'day', 'Little Red Riding Hood', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-09": 2}, "title": {"LITTLE RED RIDING HOOD": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:32-1936-11-11', '1936-37 WABC/CBS (Wheatena)', 120, date '1936-11-11', 'day', 'Mountain Land Slide', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-11": 2}, "title": {"MOUNTAIN LAND SLIDE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:33-1936-11-13', '1936-37 WABC/CBS (Wheatena)', 121, date '1936-11-13', 'day', 'Popeye and the Three Bears', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-13": 2}, "title": {"POPEYE AND THE THREE BEARS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:34-1936-11-16', '1936-37 WABC/CBS (Wheatena)', 122, date '1936-11-16', 'day', 'Humpty-Wimpy', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-16": 2}, "title": {"HUMPTY-WIMPY": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:35-1936-11-18', '1936-37 WABC/CBS (Wheatena)', 123, date '1936-11-18', 'day', 'The Curiosity Shop', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-18": 2}, "title": {"THE CURIOSITY SHOP": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:36-1936-11-20', '1936-37 WABC/CBS (Wheatena)', 124, date '1936-11-20', 'day', 'Popeye and Delilah', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-20": 2}, "title": {"POPEYE AND DELILAH": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:37-1936-11-23', '1936-37 WABC/CBS (Wheatena)', 125, date '1936-11-23', 'day', 'Popeye at Dancing Class', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-23": 2}, "title": {"POPEYE AT DANCING CLASS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:38-1936-11-25', '1936-37 WABC/CBS (Wheatena)', 126, date '1936-11-25', 'day', 'The Turkey Talks', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-25": 2}, "title": {"THE TURKEY TALKS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:39-1936-11-27', '1936-37 WABC/CBS (Wheatena)', 127, date '1936-11-27', 'day', 'Carmen', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-27": 2}, "title": {"CARMEN": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:40-1936-11-30', '1936-37 WABC/CBS (Wheatena)', 128, date '1936-11-30', 'day', 'Popeye and Pooka-Hauntess', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-11-30": 2}, "title": {"POPEYE AND POOKA-HAUNTESS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:41-1936-12-02', '1936-37 WABC/CBS (Wheatena)', 129, date '1936-12-02', 'day', 'Black Diamonds', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-02": 2}, "title": {"BLACK DIAMONDS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:42-1936-12-04', '1936-37 WABC/CBS (Wheatena)', 130, date '1936-12-04', 'day', 'Popeye in Toyland', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-04": 2}, "title": {"POPEYE IN TOYLAND": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:43-1936-12-07', '1936-37 WABC/CBS (Wheatena)', 131, date '1936-12-07', 'day', 'Rounding the Horn', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-07": 2}, "title": {"ROUNDING THE HORN": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:44-1936-12-09', '1936-37 WABC/CBS (Wheatena)', 132, date '1936-12-09', 'day', 'Popeye Plays the Piper', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-09": 2}, "title": {"POPEYE PLAYS THE PIPER": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:45-1936-12-11', '1936-37 WABC/CBS (Wheatena)', 133, date '1936-12-11', 'day', 'Popeye on Mount Olympus', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-11": 2}, "title": {"POPEYE ON MOUNT OLYMPUS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:46-1936-12-14', '1936-37 WABC/CBS (Wheatena)', 134, date '1936-12-14', 'day', 'Popeye in Porcelain', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-14": 2}, "title": {"POPEYE IN PORCELAIN": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:47-1936-12-16', '1936-37 WABC/CBS (Wheatena)', 135, date '1936-12-16', 'day', 'Popeye and the Birds', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-16": 2}, "title": {"POPEYE AND THE BIRDS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:48-1936-12-18', '1936-37 WABC/CBS (Wheatena)', 136, date '1936-12-18', 'day', 'Popeye and Jack Frost', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-18": 2}, "title": {"POPEYE AND JACK FROST": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:49-1936-12-21', '1936-37 WABC/CBS (Wheatena)', 137, date '1936-12-21', 'day', 'Popeye and Old Man Pharaoh', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-21": 2}, "title": {"POPEYE AND OLD MAN PHAROH": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:50-1936-12-23', '1936-37 WABC/CBS (Wheatena)', 138, date '1936-12-23', 'day', 'Popeye and the Organ Grinder', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-23": 2}, "title": {"POPEYE AND THE ORGAN GRINDER": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:51-1936-12-25', '1936-37 WABC/CBS (Wheatena)', 139, date '1936-12-25', 'day', 'Christmas Spirit', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-25": 2}, "title": {"CHRISTMAS SPIRIT": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:52-1936-12-28', '1936-37 WABC/CBS (Wheatena)', 140, date '1936-12-28', 'day', 'Sir Walter Popeye and Ka-Wan Bess', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-28": 2}, "title": {"SIR WALTER POPEYE AND KA-WAN BESS": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:53-1936-12-30', '1936-37 WABC/CBS (Wheatena)', 141, date '1936-12-30', 'day', 'The Bicycle Marathon', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1936-12-30": 2}, "title": {"THE BICYCLE MARATHON": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:54-1937-01-01', '1936-37 WABC/CBS (Wheatena)', 142, date '1937-01-01', 'day', 'Popeye and Snow Drop', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"POPEYE AND SNOW DROP": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:55-1937-01-04', '1936-37 WABC/CBS (Wheatena)', 143, date '1937-01-04', 'day', 'Noah''s Ark', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-04": 2}, "title": {"NOAH''S ARK": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:56-1937-01-06', '1936-37 WABC/CBS (Wheatena)', 144, date '1937-01-06', 'day', 'Sunken Treasure', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-06": 2}, "title": {"SUNKEN TREASURE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:57-1937-01-08', '1936-37 WABC/CBS (Wheatena)', 145, date '1937-01-08', 'day', 'Calamity Olive and Wild Bill Popeye', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-08": 2}, "title": {"CALAMITY OLIVE AND WILD BILL POPEYE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:58-1937-01-11', '1936-37 WABC/CBS (Wheatena)', 146, date '1937-01-11', 'day', 'Sir Popeye, the Peerless Knight', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-11": 2}, "title": {"SIR POPEYE, THE PEERLESS KNIGHT": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:59-1937-01-13', '1936-37 WABC/CBS (Wheatena)', 147, date '1937-01-13', 'day', 'Popeye in the Gymnasium', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-13": 2}, "title": {"POPEYE IN THE GYMNASIUM": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:60-1937-01-15', '1936-37 WABC/CBS (Wheatena)', 148, date '1937-01-15', 'day', 'Popeye and Alexander the Great', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-15": 2}, "title": {"POPEYE AND ALEXANDER THE GREAT": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:61-1937-01-18', '1936-37 WABC/CBS (Wheatena)', 149, date '1937-01-18', 'day', 'William Popeye Tell', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-18": 2}, "title": {"WILLIAM POPEYE TELL": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:62-1937-01-20', '1936-37 WABC/CBS (Wheatena)', 150, date '1937-01-20', 'day', 'Scrap Iron Yard', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-20": 2}, "title": {"SCRAP IRON YARD": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:63-1937-01-22', '1936-37 WABC/CBS (Wheatena)', 151, date '1937-01-22', 'day', 'Olive Who Lived in a Shoe', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-22": 2}, "title": {"OLIVE WHO LIVED IN A SHOE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:64-1937-01-25', '1936-37 WABC/CBS (Wheatena)', 152, date '1937-01-25', 'day', 'Popeye Makes Rain', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-25": 2}, "title": {"POPEYE MAKES RAIN": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:65-1937-01-27', '1936-37 WABC/CBS (Wheatena)', 153, date '1937-01-27', 'day', 'Popeye Fights a Duel', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-27": 2}, "title": {"POPEYE FIGHTS A DUAL": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:66-1937-01-29', '1936-37 WABC/CBS (Wheatena)', 154, date '1937-01-29', 'day', 'The Horse Show', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-01-29": 2}, "title": {"THE HORSE SHOW": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:67-1937-02-01', '1936-37 WABC/CBS (Wheatena)', 155, date '1937-02-01', 'day', 'Popeye and Father Time', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-01": 2}, "title": {"POPEYE AND FATHER TIME": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:68-1937-02-03', '1936-37 WABC/CBS (Wheatena)', 156, date '1937-02-03', 'day', 'Popeye Does a Little Road Building', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-03": 2}, "title": {"POPEYE DOES A LITTLE ROAD BUILDING": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:69-1937-02-05', '1936-37 WABC/CBS (Wheatena)', 157, date '1937-02-05', 'day', 'The Ainsheenk Marineer', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-05": 2}, "title": {"THE AINSHEENK MARINEER": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:70-1937-02-08', '1936-37 WABC/CBS (Wheatena)', 158, date '1937-02-08', 'day', 'Wimp, Grand Lama of Tibet', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-08": 2}, "title": {"WIMP, GRAND LAMA OF TIBET": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:71-1937-02-10', '1936-37 WABC/CBS (Wheatena)', 159, date '1937-02-10', 'day', 'The Ghost Ship', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-10": 2}, "title": {"THE GHOST SHIP": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:72-1937-02-12', '1936-37 WABC/CBS (Wheatena)', 160, date '1937-02-12', 'day', 'Matey Revere', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-12": 2}, "title": {"MATEY REVERE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:73-1937-02-15', '1936-37 WABC/CBS (Wheatena)', 161, date '1937-02-15', 'day', 'Matel Hansel and Marjorie Gretel', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-15": 2}, "title": {"MATEL HANSEL AND MARJORIE GRETEL": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:74-1937-02-17', '1936-37 WABC/CBS (Wheatena)', 162, date '1937-02-17', 'day', 'Sir Isaac Wimpy Newton', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-17": 2}, "title": {"SIR ISAAC WIMPY NEWTON": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:75-1937-02-19', '1936-37 WABC/CBS (Wheatena)', 163, date '1937-02-19', 'day', 'Popeye Gulliver', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-19": 2}, "title": {"POPEYE GULLIVER": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:76-1937-02-22', '1936-37 WABC/CBS (Wheatena)', 164, date '1937-02-22', 'day', 'Popeye Romeo and Olive Juliet', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-22": 2}, "title": {"POPEYE ROMEO AND OLIVE JULIET": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:77-1937-02-24', '1936-37 WABC/CBS (Wheatena)', 165, date '1937-02-24', 'day', 'Don Quixote Popeye', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-24": 2}, "title": {"DON QUIXOTE POPEYE": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:78-1937-02-24', '1936-37 WABC/CBS (Wheatena)', 166, date '1937-02-24', 'day', 'China Clipper', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1937-02-24": 2}, "title": {"CHINA CLIPPER": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:104435', null, 168, null, null, null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from popeye_the_sailor_re r join popeye_the_sailor_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'popeye-the-sailor' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join popeye_the_sailor_ep x on x.key = t.episode_key
            where s.slug = 'popeye-the-sailor' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists popeye_the_sailor_map;
create temp table popeye_the_sailor_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'popeye-the-sailor' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from popeye_the_sailor_ep x join popeye_the_sailor_map m on m.key = x.key cross join crv.show s
 where s.slug = 'popeye-the-sailor' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists popeye_the_sailor_arc;
create temp table popeye_the_sailor_arc (arc_key text, arc_title text, key text, part smallint) on commit drop;
insert into popeye_the_sailor_arc values
  ('research:popeye-the-sailor:arc1', 'Popeye in Africa', 'haendiges:4-1936-09-07', 1),
  ('research:popeye-the-sailor:arc1', 'Popeye in Africa', 'haendiges:5-1936-09-09', 2),
  ('research:popeye-the-sailor:arc2', 'The Magic Carpet', 'haendiges:7-1936-09-14', 1),
  ('research:popeye-the-sailor:arc2', 'The Magic Carpet', 'haendiges:8-1936-09-16', 2),
  ('research:popeye-the-sailor:arc3', 'Rip Van Popeye', 'haendiges:13-1936-09-28', 1),
  ('research:popeye-the-sailor:arc3', 'Rip Van Popeye', 'haendiges:14-1936-09-30', 2),
  ('research:popeye-the-sailor:arc3', 'Rip Van Popeye', 'haendiges:15-1936-10-02', 3),
  ('research:popeye-the-sailor:arc4', 'Popeye in India', 'haendiges:28-1936-11-02', 1),
  ('research:popeye-the-sailor:arc4', 'Popeye in India', 'haendiges:29-1936-11-04', 2),
  ('research:popeye-the-sailor:arc4', 'Popeye in India', 'haendiges:30-1936-11-06', 3);
insert into crv.story_arc (show_id, title, parts_planned, notes)
select s.show_id, a.arc_title, max(a.part), a.arc_key from popeye_the_sailor_arc a cross join crv.show s where s.slug = 'popeye-the-sailor'
   and not exists (select 1 from crv.story_arc x where x.show_id = s.show_id and x.notes = a.arc_key and x.is_active)
 group by s.show_id, a.arc_title, a.arc_key;
update crv.episode e set arc_id = x.arc_id, arc_part = a.part
  from popeye_the_sailor_arc a join popeye_the_sailor_map m on m.key = a.key join crv.show s on s.slug = 'popeye-the-sailor'
  join crv.story_arc x on x.show_id = s.show_id and x.notes = a.arc_key and x.is_active
 where e.episode_id = m.episode_id and e.arc_id is null;
drop table if exists popeye_the_sailor_np;
create temp table popeye_the_sailor_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into popeye_the_sailor_np values
  ('Jean Roy', 'Jean', null, 'Roy', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the Popeye the Sailor research log (V0114).'
  from popeye_the_sailor_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists popeye_the_sailor_npid;
create temp table popeye_the_sailor_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from popeye_the_sailor_np n;
drop table if exists popeye_the_sailor_cr;
create temp table popeye_the_sailor_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into popeye_the_sailor_cr values
  ('goldindex:52103', 3288, 'producer', 1, '{}'::text[]),
  ('goldindex:52103', 4530, 'producer', 2, '{}'::text[]),
  ('goldindex:52103', 15202, 'author', 3, '{}'::text[]),
  ('goldindex:52103', 15199, 'actor', 4, '{}'::text[]),
  ('goldindex:52103', 15200, 'actor', 5, '{}'::text[]),
  ('goldindex:52103', 10591, 'actor', 6, '{}'::text[]),
  ('haendiges:undated-156', 3288, 'producer', 1, '{}'::text[]),
  ('haendiges:undated-156', 4530, 'producer', 2, '{}'::text[]),
  ('haendiges:undated-156', 15202, 'author', 3, '{}'::text[]),
  ('haendiges:undated-156', 15199, 'actor', 4, array['Olive']::text[]),
  ('haendiges:undated-156', 15200, 'actor', 5, array['Wimpy']::text[]),
  ('haendiges:undated-156', 10591, 'actor', 6, array['Matey']::text[]),
  ('goldindex:104435', 13819, 'actor', 1, '{}'::text[]),
  ('goldindex:104435', 15199, 'actor', 2, '{}'::text[]),
  ('goldindex:104435', 15200, 'actor', 3, array['Wimpy']::text[]),
  ('goldindex:104435', 14025, 'announcer', 4, '{}'::text[]),
  ('goldindex:104435', 10591, 'actor', 5, '{}'::text[]),
  ('goldindex:104435', 15202, 'author', 6, '{}'::text[]),
  ('goldindex:104435', 3288, 'producer', 7, '{}'::text[]),
  ('goldindex:104435', 4530, 'producer', 8, '{}'::text[]),
  ('haendiges:undated-162', 3288, 'producer', 1, '{}'::text[]),
  ('haendiges:undated-162', 4530, 'producer', 2, '{}'::text[]),
  ('haendiges:undated-162', 15202, 'author', 3, '{}'::text[]),
  ('haendiges:undated-162', 15199, 'actor', 4, '{}'::text[]),
  ('haendiges:undated-162', 15200, 'actor', 5, '{}'::text[]),
  ('haendiges:undated-162', 10591, 'actor', 6, '{}'::text[]),
  ('haendiges:undated-165', 3288, 'producer', 1, '{}'::text[]),
  ('haendiges:undated-165', 4530, 'producer', 2, '{}'::text[]),
  ('haendiges:undated-165', 15202, 'author', 3, '{}'::text[]),
  ('haendiges:undated-165', 15199, 'actor', 4, '{}'::text[]),
  ('haendiges:undated-165', 15200, 'actor', 5, '{}'::text[]),
  ('haendiges:undated-165', 10591, 'actor', 6, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from popeye_the_sailor_cr c join popeye_the_sailor_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists popeye_the_sailor_ch;
create temp table popeye_the_sailor_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from popeye_the_sailor_cr c join popeye_the_sailor_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from popeye_the_sailor_ch x cross join crv.show s where s.slug = 'popeye-the-sailor'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'popeye-the-sailor' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from popeye_the_sailor_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from popeye_the_sailor_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists popeye_the_sailor_sc;
create temp table popeye_the_sailor_sc (person_id bigint, role text, notes text) on commit drop;
insert into popeye_the_sailor_sc values
  (3288, 'producer', 'In 5 logged episodes (1935)'),
  (4530, 'producer', 'In 5 logged episodes (1935)'),
  (15202, 'author', 'In 5 logged episodes (1935)'),
  (15199, 'actor', 'As Olive Oyl, Olive; in 5 logged episodes (1935)'),
  (15200, 'actor', 'As Wimpy; in 5 logged episodes (1935)'),
  (10591, 'actor', 'As Matey, Sonny, Sonny/Matey; in 5 logged episodes (1935)'),
  (13819, 'actor', 'As Popeye; in 1 logged episode'),
  (14025, 'announcer', 'In 1 logged episode'),
  (15201, 'music', null),
  (9162, 'actor', 'As Popeye'),
  (5317, 'actor', 'As Olive Oyl, Sea Hag'),
  (5334, 'actor', 'As Popeye'),
  ((select person_id from popeye_the_sailor_npid where full_name = 'Jean Roy'), 'actor', 'As Olive Oyl'),
  (1264, 'actor', 'As Wimpy'),
  (3370, 'actor', 'As Captain Dick');
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from popeye_the_sailor_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'popeye-the-sailor' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join popeye_the_sailor_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from popeye_the_sailor_ep x join popeye_the_sailor_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists popeye_the_sailor_rv;
create temp table popeye_the_sailor_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into popeye_the_sailor_rv values
  (null, 'count overstated', 'Haendiges'' nine year-only 1935 recordings (At the Zoo, Robin Hood, River Queen ...) must be among the 78 dated 1935-36 broadcasts it lists as Title Unknown, but nothing says which. They load as separate episodes dated 1935 (year), so run 1 shows up to 87 episodes instead of 78. Leave it so?', 'loaded separately, year 1935', 'leave; place each on a dated broadcast if a listing turns up'),
  ('goldindex:104435', 'possible duplicate', 'Two auditions: Haendiges ''Lost Penny'' (1935) and RadioGOLDINdex 104435 (Skinny''s adoption, NBC cue). Same recording?', 'two unnumbered auditions', 'two auditions; merge'),
  ('haendiges:78-1937-02-24', 'airdate doubtful', 'Haendiges dates both #77 Don Quixote Popeye and #78 China Clipper 1937-02-24. On the Mon/Wed/Fri schedule #78 would be Friday 1937-02-26. Change it?', '1937-02-24 as given', '1937-02-24 (Haendiges); 1937-02-26 (schedule)'),
  (null, 'run length', 'Run 1: Haendiges lists 78 broadcasts ending 1936-03-07; the older Wikipedia text (via otrdownloads) says 87 ending 1936-03-28 and 204 in all. Only Haendiges'' 78 are loaded.', '78 dated broadcasts (Haendiges)', '78 (Haendiges); 87 (old Wikipedia text)'),
  (null, 'person', 'RadioGOLDINdex once credits ''Charles Lamoy'' as Wimpy; everywhere else Wimpy is Charles Lawrence. Mapped to Charles Lawrence (15200). OK?', 'Charles Lamoy -> 15200 Charles Lawrence', 'Charles Lawrence; separate person'),
  (null, 'conflicting credit', 'Olive Oyl in 1936-37: Miriam Wolfe (old Wikipedia text via otrdownloads) or Olive La Moy (newspaper 1936-12-04)? Both are loaded as actors with the part.', 'both credited', 'both; Olive LaMoy only; Miriam Wolfe only'),
  ('haendiges:73-1937-02-15', 'title', 'Haendiges #73 reads ''MATEL HANSEL AND MARJORIE GRETEL''. Is ''Matel'' a slip for ''Matey''?', 'Matel Hansel and Marjorie Gretel (as given)', 'Matel; Matey');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: Popeye the Sailor', v.category, null, v.taken, v.options, v.question
  from popeye_the_sailor_rv v cross join crv.show s left join popeye_the_sailor_map m on m.key = v.key
 where s.slug = 'popeye-the-sailor'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: Popeye the Sailor');
do $$ declare missing int; begin
  select count(*) into missing from popeye_the_sailor_ep x where not exists (select 1 from popeye_the_sailor_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0114: % episodes did not load', missing; end if;
  select count(*) into missing from popeye_the_sailor_cr c join popeye_the_sailor_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0114: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'popeye-the-sailor', 'V0114 episode log loaded');

commit;
