-- V0125: Afloat with Henry Morgan episode log, cast and crew (from crv.research)
--
-- 52 episodes (52 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- archive-org-haendiges, goldindex, haendiges, otrdownloads, radioarchives, walter.
-- 0 rows left out, 0 merged (crv.research shows/afloat-with-henry-morgan/load.json gives each reason).
-- 51 episode credits, 0 new people, 10 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. One 52-chapter Australian transcription serial (George Edwards; written by
--   Warren Barry), every chapter surviving, numbered by the serial's own chapter numbers (Haendiges, on which
--   RadioGOLDINdex, RadioArchives and the file names agree). The production year is contested with no default:
--   1932 (Haendiges; Walter's files and the archive.org file names copy it), 1933 'generally thought' (OTRR
--   certified set, a separate family), 1947 (RadioArchives with Ian Grieve; RadioGOLDINdex's Australian airing of
--   #1 on 1947-05-12). No year has a clear vote (1932 and 1933 are one log vote each; 1947 has the
--   reference-backed liner notes and Goldin's airing), so every chapter loads with its year unknown (released
--   null) and the year is ONE review item; Trove listings would settle it. Titles are the descriptive titles of
--   Haendiges (heaviest: log weight 2 against RadioArchives 1), with Haendiges' typos corrected in #46 (Tortured,
--   for); RadioArchives' different wordings load as alternate titles, its spelling-only differences do not.
--   Maurice Francis and Nell Sterling (OTRR 'we believe') are kept out: the loader cannot mark a credit uncertain
--   (review). The South African version on archive.org is out of scope (review).
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'afloat-with-henry-morgan' and is_active) then raise exception 'V0125: show afloat-with-henry-morgan not found'; end if; end $$;

drop table if exists afloat_with_henry_morgan_src;
create temp table afloat_with_henry_morgan_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into afloat_with_henry_morgan_src values
  ('archive-org-haendiges', 'Internet Archive uploads whose file names copy a Jerry Haendiges log: Afloat with Henry Morgan', 4, 'https://archive.org/'),
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): Afloat with Henry Morgan', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): Afloat with Henry Morgan', 4, 'https://www.otrsite.com/logs/'),
  ('otrdownloads', 'oldtimeradiodownloads.com (RadioGOLDINdex notes): Afloat with Henry Morgan', 4, 'https://www.oldtimeradiodownloads.com/'),
  ('otrr', 'Old Time Radio Researchers (OTRR) logs and certified sets: Afloat with Henry Morgan', 4, 'https://www.otrr.org/'),
  ('radioarchives', 'RadioArchives.com retail sets and liner notes: Afloat with Henry Morgan', 4, 'https://www.radioarchives.com/'),
  ('walter', 'Walter''s collection (D:\OTR): Afloat with Henry Morgan', 3, null);
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/afloat-with-henry-morgan).'
  from afloat_with_henry_morgan_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists afloat_with_henry_morgan_ep;
create temp table afloat_with_henry_morgan_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into afloat_with_henry_morgan_ep values
  ('goldindex:23945', 1, 'Morgan Accused of Stealing an Aztec Necklace', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:23945 haendiges:ep1 otrdownloads:p1-12 archive-org-haendiges:ia-1 radioarchives:ra-1 walter:walter-1'),
  ('goldindex:23946', 2, 'Kitty, Taken by the Necklace, Wants It', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:23946 haendiges:ep2 otrdownloads:p1-06 archive-org-haendiges:ia-2 radioarchives:ra-2 walter:walter-2'),
  ('goldindex:30704', 3, 'Morgan Offered a Deal by the Governor', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30704 haendiges:ep3 otrdownloads:p1-03 archive-org-haendiges:ia-3 radioarchives:ra-3 walter:walter-3'),
  ('goldindex:30705', 4, 'Morgan Starts to Assemble His Fleet', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30705 haendiges:ep4 otrdownloads:p1-10 archive-org-haendiges:ia-4 radioarchives:ra-4 walter:walter-4'),
  ('goldindex:60170', 5, 'Longboat Rescued at Sea by Henry Morgan', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60170 haendiges:ep5 otrdownloads:p1-05 archive-org-haendiges:ia-5 radioarchives:ra-5 walter:walter-5'),
  ('goldindex:60171', 6, 'Jeffrey Hunter Apologizes to Kitty', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60171 haendiges:ep6 otrdownloads:p1-02 archive-org-haendiges:ia-6 radioarchives:ra-6 walter:walter-6'),
  ('goldindex:30706', 7, 'Diatz Discovers Jeffrey & Kitty Together', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30706 haendiges:ep7 otrdownloads:p1-07 archive-org-haendiges:ia-7 radioarchives:ra-7 walter:walter-7'),
  ('goldindex:30707', 8, 'Morgan Guarantees His Future Safety', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30707 haendiges:ep8 otrdownloads:p1-01 archive-org-haendiges:ia-8 radioarchives:ra-8 walter:walter-8'),
  ('goldindex:30708', 9, 'Kitty Professes Her Love to Jeffrey', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30708 haendiges:ep9 otrdownloads:p1-04 archive-org-haendiges:ia-9 radioarchives:ra-9 walter:walter-9'),
  ('goldindex:30709', 10, 'Jeffrey Learns of Kitty''s Whipping', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30709 haendiges:ep10 otrdownloads:p1-08 archive-org-haendiges:ia-10 radioarchives:ra-10 walter:walter-10'),
  ('goldindex:30710', 11, 'Morgan Confides About Necklace to Jeffrey', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30710 haendiges:ep11 otrdownloads:p1-09 archive-org-haendiges:ia-11 radioarchives:ra-11 walter:walter-11'),
  ('goldindex:30711', 12, 'Dolores and Diatz Plot Against Morgan', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30711 haendiges:ep12 otrdownloads:p1-11 archive-org-haendiges:ia-12 radioarchives:ra-12 walter:walter-12'),
  ('goldindex:30712', 13, 'Dolores Starts Her Seduction of Jeffrey', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30712 haendiges:ep13 otrdownloads:p1-16 archive-org-haendiges:ia-13 radioarchives:ra-13 walter:walter-13'),
  ('goldindex:30713', 14, 'Dolores and Diatz Search Morgan''s Cabin', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30713 haendiges:ep14 otrdownloads:p1-24 archive-org-haendiges:ia-14 radioarchives:ra-14 walter:walter-14'),
  ('goldindex:30714', 15, 'Dolores Lies to Jeffrey About Being Caught', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30714 haendiges:ep15 otrdownloads:p1-22 archive-org-haendiges:ia-15 radioarchives:ra-15 walter:walter-15'),
  ('goldindex:30715', 16, 'Jeffrey Confides in Dolores About His Trip', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30715 haendiges:ep16 otrdownloads:p2-25 archive-org-haendiges:ia-16 radioarchives:ra-16 walter:walter-16'),
  ('goldindex:60392', 17, 'Diatz Plants Seeds of Doubt with Kitty', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60392 haendiges:ep17 otrdownloads:p2-14 archive-org-haendiges:ia-17 radioarchives:ra-17 walter:walter-17'),
  ('goldindex:60393', 18, 'Morgan Reveals Where the Raid Will Be', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60393 haendiges:ep18 otrdownloads:p2-23 archive-org-haendiges:ia-18 radioarchives:ra-18 walter:walter-18'),
  ('goldindex:60394', 19, 'The Secret of Jeffrey''s Past Is Revealed', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60394 haendiges:ep19 otrdownloads:p2-13 archive-org-haendiges:ia-19 radioarchives:ra-19 walter:walter-19'),
  ('goldindex:60395', 20, 'Kitty Tells Diatz About Jeffrey''s Past', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60395 haendiges:ep20 otrdownloads:p2-09 archive-org-haendiges:ia-20 radioarchives:ra-20 walter:walter-20'),
  ('goldindex:60396', 21, 'Diatz and Dolores Find Morgan''s Necklace', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60396 haendiges:ep21 otrdownloads:p2-16 archive-org-haendiges:ia-21 radioarchives:ra-21 walter:walter-21'),
  ('goldindex:60397', 22, 'Plans to Trap Dolores', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60397 haendiges:ep22 otrdownloads:p2-04 archive-org-haendiges:ia-22 radioarchives:ra-22 walter:walter-22'),
  ('goldindex:60398', 23, 'Jeffrey Arrested, Kitty Has Necklace', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60398 haendiges:ep23 otrdownloads:p2-18 archive-org-haendiges:ia-23 radioarchives:ra-23 walter:walter-23'),
  ('haendiges:ep24', 24, 'Diatz Has Control of Necklace & Dolores', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'haendiges:ep24 otrdownloads:p2-05 archive-org-haendiges:ia-24 radioarchives:ra-24 walter:walter-24'),
  ('goldindex:60399', 25, 'Dolores Escapes', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60399 haendiges:ep25 otrdownloads:p2-19 archive-org-haendiges:ia-25 radioarchives:ra-25 walter:walter-25'),
  ('goldindex:60400', 26, 'The Hunt for Dolores', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60400 haendiges:ep26 otrdownloads:p1-18 archive-org-haendiges:ia-26 radioarchives:ra-26 walter:walter-26'),
  ('goldindex:30716', 27, 'Diatz & Dolores Plot Escape to Cuba', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30716 haendiges:ep27 otrdownloads:p2-20 archive-org-haendiges:ia-27 radioarchives:ra-27 walter:walter-27'),
  ('goldindex:30717', 28, 'Kitty Left in the Care of Dolores', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30717 haendiges:ep28 otrdownloads:p1-20 archive-org-haendiges:ia-28 radioarchives:ra-28 walter:walter-28'),
  ('goldindex:30718', 29, 'Prisoner Jeffrey Heading for Work in the Swamp', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30718 haendiges:ep29 otrdownloads:p1-25 archive-org-haendiges:ia-29 radioarchives:ra-29 walter:walter-29'),
  ('goldindex:30719', 30, 'Jeffrey Saves Another Prisoner Named Hero', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30719 haendiges:ep30 otrdownloads:p1-14 archive-org-haendiges:ia-30 radioarchives:ra-30 walter:walter-30'),
  ('goldindex:30720', 31, 'Jeffrey and Hero Plan Their Escape', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30720 haendiges:ep31 otrdownloads:p2-06 archive-org-haendiges:ia-31 radioarchives:ra-31 walter:walter-31'),
  ('goldindex:30721', 32, 'Morgan Sets Sail as Storm Approaches', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30721 haendiges:ep32 otrdownloads:p1-23 archive-org-haendiges:ia-32 radioarchives:ra-32 walter:walter-32'),
  ('goldindex:60401', 33, 'Hero Saves Jeffrey During the Escape', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60401 haendiges:ep33 otrdownloads:p1-17 archive-org-haendiges:ia-33 radioarchives:ra-33 walter:walter-33'),
  ('goldindex:60402', 34, 'Diatz in Hiding with Kitty & Dolores', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60402 haendiges:ep34 otrdownloads:p3-01 archive-org-haendiges:ia-34 radioarchives:ra-34 walter:walter-34'),
  ('goldindex:30722', 35, 'Jeffrey & Hero Mistaken for Intruders', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30722 haendiges:ep35 otrdownloads:p1-13 archive-org-haendiges:ia-35 radioarchives:ra-35 walter:walter-35'),
  ('goldindex:30723', 36, 'Jeffrey Explains His Background to Sir Morgan', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30723 haendiges:ep36 otrdownloads:p2-17 archive-org-haendiges:ia-36 radioarchives:ra-36 walter:walter-36'),
  ('goldindex:30724', 37, 'Jeffrey Reveals His Wronged Conviction', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30724 haendiges:ep37 otrdownloads:p2-01 archive-org-haendiges:ia-37 radioarchives:ra-37 walter:walter-37'),
  ('goldindex:30725', 38, 'Jeffrey & Hero Given Their Freedom', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30725 haendiges:ep38 otrdownloads:p2-15 archive-org-haendiges:ia-38 radioarchives:ra-38 walter:walter-38'),
  ('goldindex:23947', 39, 'Jeffrey Searches for Morgan', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:23947 haendiges:ep39 otrdownloads:p2-02 archive-org-haendiges:ia-39 radioarchives:ra-39 walter:walter-39'),
  ('goldindex:23948', 40, 'Jeffrey Imprisoned Aboard Ship by Morgan', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:23948 haendiges:ep40 otrdownloads:p1-21 archive-org-haendiges:ia-40 radioarchives:ra-40 walter:walter-40'),
  ('goldindex:60403', 41, 'Morgan Attacks and Sacks a Town, Santa Pora', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60403 haendiges:ep41 otrdownloads:p2-12 archive-org-haendiges:ia-41 radioarchives:ra-41 walter:walter-41'),
  ('goldindex:60404', 42, 'Morgan Releases Jeffrey and Hero', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60404 haendiges:ep42 otrdownloads:p2-07 archive-org-haendiges:ia-42 radioarchives:ra-42 walter:walter-42'),
  ('goldindex:30726', 43, 'Jeffrey Sets Sail for Havana, Cuba', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30726 haendiges:ep43 otrdownloads:p1-19 archive-org-haendiges:ia-43 radioarchives:ra-43 walter:walter-43'),
  ('goldindex:30727', 44, 'Jeffrey and Dolores Meet Again', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30727 haendiges:ep44 otrdownloads:p2-10 archive-org-haendiges:ia-44 radioarchives:ra-44 walter:walter-44'),
  ('goldindex:30728', 45, 'Jeffrey Under Diatz Control and Torture', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30728 haendiges:ep45 otrdownloads:p2-22 archive-org-haendiges:ia-45 radioarchives:ra-45 walter:walter-45'),
  ('goldindex:30729', 46, 'Jeffrey Is Tortured by Diatz for Information', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30729 haendiges:ep46 otrdownloads:p2-08 archive-org-haendiges:ia-46 radioarchives:ra-46 walter:walter-46'),
  ('goldindex:60405', 47, 'Jeffrey & Kitty to Be Sold at Slave Market', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60405 haendiges:ep47 otrdownloads:p3-02 archive-org-haendiges:ia-47 radioarchives:ra-47 walter:walter-47'),
  ('goldindex:60406', 48, 'Escape and Flee the Slave Market', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60406 haendiges:ep48 otrdownloads:p2-03 archive-org-haendiges:ia-48 radioarchives:ra-48 walter:walter-48'),
  ('goldindex:60407', 49, 'Diatz Threatens Dolores', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60407 haendiges:ep49 otrdownloads:p2-11 archive-org-haendiges:ia-49 radioarchives:ra-49 walter:walter-49'),
  ('goldindex:60408', 50, 'Antoinette and Kitty Argue Over Jeffrey', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:60408 haendiges:ep50 otrdownloads:p2-21 archive-org-haendiges:ia-50 radioarchives:ra-50 walter:walter-50'),
  ('goldindex:30730', 51, 'Captain Morgan Returns and Is Arrested', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30730 haendiges:ep51 otrdownloads:p1-15 archive-org-haendiges:ia-51 radioarchives:ra-51 walter:walter-51'),
  ('goldindex:30731', 52, 'Morgan Freed - and the Series Ends', null, null, 1, true, true, null, 'Australian transcription serial', null, 'contested', 'goldindex:30731 haendiges:ep52 otrdownloads:p2-24 archive-org-haendiges:ia-52 radioarchives:ra-52 walter:walter-52');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "Australian transcription serial", "from": "1930-01-01", "to": "1960-12-31", "notes": "52-episode Australian serial about the buccaneer Sir Henry Morgan, produced by and starring George Edwards (Haendiges); ''The George Edwards Players'', written by Warren Barry, Australian syndication on Columbia transcriptions (RadioGOLDINdex). Year unsettled: 1932 (Haendiges, Walter''s files, OTRR file names), 1933 ''generally thought'' (OTRR set), 1947 (RadioArchives with Ian Grieve; RadioGOLDINdex: episode 1 heard in Australia 1947-05-12). A South African version exists on archive.org (not in this log). Not the American comedian Henry Morgan (The Henry Morgan Show, a different show)."}]',
       'shows/afloat-with-henry-morgan/dossier.md', 7, 'Undated serial: episodes line up on chapter number and title. RadioGOLDINdex search ''Henry Morgan'' returns the comedian''s shows, not this one.'
  from crv.show s where s.slug = 'afloat-with-henry-morgan' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'afloat-with-henry-morgan' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists afloat_with_henry_morgan_re;
create temp table afloat_with_henry_morgan_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into afloat_with_henry_morgan_re values
  ('goldindex:23945', 'Australian transcription serial', 1, null, null, 'Morgan Accused of Stealing an Aztec Necklace', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Accused of Stealing an Aztec Necklace": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:23946', 'Australian transcription serial', 2, null, null, 'Kitty, Taken by the Necklace, Wants It', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Kitty, Taken by the Necklace, Wants It": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30704', 'Australian transcription serial', 3, null, null, 'Morgan Offered a Deal by the Governor', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Offered a Deal by the Governor": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30705', 'Australian transcription serial', 4, null, null, 'Morgan Starts to Assemble His Fleet', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Starts to Assemble His Fleet": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60170', 'Australian transcription serial', 5, null, null, 'Longboat Rescued at Sea by Henry Morgan', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Longboat Rescued at Sea by Henry Morgan": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60171', 'Australian transcription serial', 6, null, null, 'Jeffrey Hunter Apologizes to Kitty', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Hunter Apologizes to Kitty": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30706', 'Australian transcription serial', 7, null, null, 'Diatz Discovers Jeffrey & Kitty Together', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Diatz Discovers Jeffrey & Kitty Together": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30707', 'Australian transcription serial', 8, null, null, 'Morgan Guarantees His Future Safety', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Guarantees His Future Safety": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30708', 'Australian transcription serial', 9, null, null, 'Kitty Professes Her Love to Jeffrey', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Kitty Professes Her Love to Jeffrey": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30709', 'Australian transcription serial', 10, null, null, 'Jeffrey Learns of Kitty''s Whipping', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Learns of Kitty''s Whipping": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30710', 'Australian transcription serial', 11, null, null, 'Morgan Confides About Necklace to Jeffrey', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Confides About Necklace to Jeffrey": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30711', 'Australian transcription serial', 12, null, null, 'Dolores and Diatz Plot Against Morgan', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Dolores and Diatz Plot Against Morgan": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30712', 'Australian transcription serial', 13, null, null, 'Dolores Starts Her Seduction of Jeffrey', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Dolores Starts Her Seduction of Jeffrey": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30713', 'Australian transcription serial', 14, null, null, 'Dolores and Diatz Search Morgan''s Cabin', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Dolores and Diatz Search Morgan''s Cabin": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30714', 'Australian transcription serial', 15, null, null, 'Dolores Lies to Jeffrey About Being Caught', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Dolores Lies to Jeffrey About Being Caught": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30715', 'Australian transcription serial', 16, null, null, 'Jeffrey Confides in Dolores About His Trip', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Confides in Dolores About His Trip": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60392', 'Australian transcription serial', 17, null, null, 'Diatz Plants Seeds of Doubt with Kitty', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Diatz Plants Seeds of Doubt with Kitty": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60393', 'Australian transcription serial', 18, null, null, 'Morgan Reveals Where the Raid Will Be', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Reveals Where the Raid Will Be": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60394', 'Australian transcription serial', 19, null, null, 'The Secret of Jeffrey''s Past Is Revealed', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"The Secret of Jeffrey''s Past Is Revealed": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60395', 'Australian transcription serial', 20, null, null, 'Kitty Tells Diatz About Jeffrey''s Past', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Kitty Tells Diatz About Jeffrey''s Past": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60396', 'Australian transcription serial', 21, null, null, 'Diatz and Dolores Find Morgan''s Necklace', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Diatz and Dolores Find Morgan''s Necklace": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60397', 'Australian transcription serial', 22, null, null, 'Plans to Trap Dolores', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Plans to Trap Dolores": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60398', 'Australian transcription serial', 23, null, null, 'Jeffrey Arrested, Kitty Has Necklace', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Arrested, Kitty Has Necklace": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('haendiges:ep24', 'Australian transcription serial', 24, null, null, 'Diatz Has Control of Necklace & Dolores', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Diatz Has Control of Necklace & Dolores": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60399', 'Australian transcription serial', 25, null, null, 'Dolores Escapes', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Dolores Escapes": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60400', 'Australian transcription serial', 26, null, null, 'The Hunt for Dolores', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"The Hunt for Dolores": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30716', 'Australian transcription serial', 27, null, null, 'Diatz & Dolores Plot Escape to Cuba', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Diatz & Dolores Plot Escape to Cuba": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30717', 'Australian transcription serial', 28, null, null, 'Kitty Left in the Care of Dolores', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Kitty Left in the Care of Dolores": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30718', 'Australian transcription serial', 29, null, null, 'Prisoner Jeffrey Heading for Work in the Swamp', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Prisoner Jeffrey Heading for Work in the Swamp": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30719', 'Australian transcription serial', 30, null, null, 'Jeffrey Saves Another Prisoner Named Hero', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Saves Another Prisoner Named Hero": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30720', 'Australian transcription serial', 31, null, null, 'Jeffrey and Hero Plan Their Escape', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey and Hero Plan Their Escape": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30721', 'Australian transcription serial', 32, null, null, 'Morgan Sets Sail as Storm Approaches', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Sets Sail as Storm Approaches": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60401', 'Australian transcription serial', 33, null, null, 'Hero Saves Jeffrey During the Escape', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Hero Saves Jeffrey During the Escape": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60402', 'Australian transcription serial', 34, null, null, 'Diatz in Hiding with Kitty & Dolores', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Diatz in Hiding with Kitty & Dolores": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30722', 'Australian transcription serial', 35, null, null, 'Jeffrey & Hero Mistaken for Intruders', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey & Hero Mistaken for Intruders": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30723', 'Australian transcription serial', 36, null, null, 'Jeffrey Explains His Background to Sir Morgan', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Explains His Background to Sir Morgan": 2, "Jeffrey Explains his Background to Sir Thomas Motford": 1}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}, "title": {"Jeffrey Explains his Background to Sir Thomas Motford": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30724', 'Australian transcription serial', 37, null, null, 'Jeffrey Reveals His Wronged Conviction', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Reveals His Wronged Conviction": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30725', 'Australian transcription serial', 38, null, null, 'Jeffrey & Hero Given Their Freedom', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey & Hero Given Their Freedom": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:23947', 'Australian transcription serial', 39, null, null, 'Jeffrey Searches for Morgan', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Searches for Morgan": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:23948', 'Australian transcription serial', 40, null, null, 'Jeffrey Imprisoned Aboard Ship by Morgan', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Imprisoned Aboard Ship by Morgan": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60403', 'Australian transcription serial', 41, null, null, 'Morgan Attacks and Sacks a Town, Santa Pora', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Attacks and Sacks a Town, Santa Pora": 2, "Morgan Attacks and Sacks Santa Pora": 1}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}, "title": {"Morgan Attacks and Sacks Santa Pora": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60404', 'Australian transcription serial', 42, null, null, 'Morgan Releases Jeffrey and Hero', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Releases Jeffrey and Hero": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30726', 'Australian transcription serial', 43, null, null, 'Jeffrey Sets Sail for Havana, Cuba', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Sets Sail for Havana, Cuba": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30727', 'Australian transcription serial', 44, null, null, 'Jeffrey and Dolores Meet Again', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey and Dolores Meet Again": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30728', 'Australian transcription serial', 45, null, null, 'Jeffrey Under Diatz Control and Torture', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Under Diatz Control and Torture": 2, "Jeffrey is under Diatz Control": 1}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}, "title": {"Jeffrey is under Diatz Control": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30729', 'Australian transcription serial', 46, null, null, 'Jeffrey Is Tortured by Diatz for Information', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey Is Tortued by Diatz Foor Information": 2, "Jeffrey is Tortured by Diatz for Information": 1}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}, "title": {"Jeffrey is Tortured by Diatz for Information": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60405', 'Australian transcription serial', 47, null, null, 'Jeffrey & Kitty to Be Sold at Slave Market', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Jeffrey & Kitty to Be Sold at Slave Market": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60406', 'Australian transcription serial', 48, null, null, 'Escape and Flee the Slave Market', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Escape and Flee the Slave Market": 2, "Escapes the Slave Market": 1}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}, "title": {"Escapes the Slave Market": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60407', 'Australian transcription serial', 49, null, null, 'Diatz Threatens Dolores', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Diatz Threatens Dolores": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:60408', 'Australian transcription serial', 50, null, null, 'Antoinette and Kitty Argue Over Jeffrey', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Antoinette and Kitty Argue Over Jeffrey": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30730', 'Australian transcription serial', 51, null, null, 'Captain Morgan Returns and Is Arrested', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Captain Morgan Returns and Is Arrested": 3}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}}'::jsonb, 'contested'),
  ('goldindex:30731', 'Australian transcription serial', 52, null, null, 'Morgan Freed - and the Series Ends', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1932-01-01": 2, "1947-01-01": 1}, "title": {"Morgan Freed - and the Series Ends": 2, "Morgan is Freed and the Series concludes": 1}}'::jsonb, '{"air_date": {"1947-01-01": ["radioarchives"]}, "title": {"Morgan is Freed and the Series concludes": ["radioarchives"]}}'::jsonb, 'contested');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from afloat_with_henry_morgan_re r join afloat_with_henry_morgan_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'afloat-with-henry-morgan' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join afloat_with_henry_morgan_ep x on x.key = t.episode_key
            where s.slug = 'afloat-with-henry-morgan' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists afloat_with_henry_morgan_map;
create temp table afloat_with_henry_morgan_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'afloat-with-henry-morgan' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from afloat_with_henry_morgan_ep x join afloat_with_henry_morgan_map m on m.key = x.key cross join crv.show s
 where s.slug = 'afloat-with-henry-morgan' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists afloat_with_henry_morgan_alt;
create temp table afloat_with_henry_morgan_alt (key text, title text) on commit drop;
insert into afloat_with_henry_morgan_alt values
  ('goldindex:30723', 'Jeffrey Explains his Background to Sir Thomas Motford'),
  ('goldindex:60403', 'Morgan Attacks and Sacks Santa Pora'),
  ('goldindex:30728', 'Jeffrey is under Diatz Control'),
  ('goldindex:60406', 'Escapes the Slave Market'),
  ('goldindex:30731', 'Morgan is Freed and the Series concludes');
insert into crv.episode_title (episode_id, title, title_type_id, notes)
select m.episode_id, a.title, 1, 'Title used by another source (research vote).' from afloat_with_henry_morgan_alt a join afloat_with_henry_morgan_map m on m.key = a.key
 where not exists (select 1 from crv.episode_title t where t.episode_id = m.episode_id and lower(t.title) = lower(a.title))
   and not exists (select 1 from crv.episode e where e.episode_id = m.episode_id and lower(e.title) = lower(a.title));
drop table if exists afloat_with_henry_morgan_cr;
create temp table afloat_with_henry_morgan_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into afloat_with_henry_morgan_cr values
  ('goldindex:60401', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30714', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60397', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30711', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30718', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30720', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30727', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60398', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30730', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:23945', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30716', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60171', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60396', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30704', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60400', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:23947', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30713', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30721', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30709', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60392', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60403', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60404', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30724', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30712', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30708', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30719', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60393', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30723', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30705', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60399', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:23948', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60394', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60408', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30728', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60405', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30706', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30707', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30725', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30722', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60407', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30731', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30710', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30715', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60395', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30729', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30717', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60170', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:23946', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:30726', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60402', 14754, 'writer', 1, '{}'::text[]),
  ('goldindex:60406', 14754, 'writer', 1, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from afloat_with_henry_morgan_cr c join afloat_with_henry_morgan_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists afloat_with_henry_morgan_ch;
create temp table afloat_with_henry_morgan_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from afloat_with_henry_morgan_cr c join afloat_with_henry_morgan_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from afloat_with_henry_morgan_ch x cross join crv.show s where s.slug = 'afloat-with-henry-morgan'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'afloat-with-henry-morgan' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from afloat_with_henry_morgan_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from afloat_with_henry_morgan_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists afloat_with_henry_morgan_sc;
create temp table afloat_with_henry_morgan_sc (person_id bigint, role text, notes text) on commit drop;
insert into afloat_with_henry_morgan_sc values
  (14754, 'writer', 'In 51 logged episodes'),
  (14755, 'producer', null),
  (14755, 'actor', null);
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from afloat_with_henry_morgan_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'afloat-with-henry-morgan' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join afloat_with_henry_morgan_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from afloat_with_henry_morgan_ep x join afloat_with_henry_morgan_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists afloat_with_henry_morgan_rv;
create temp table afloat_with_henry_morgan_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into afloat_with_henry_morgan_rv values
  (null, 'release year', 'Production year of the serial: Haendiges, Walter''s files and the OTRR/archive.org file names say 1932; the OTRR certified set says ''it is generally thought - 1933'' (from OTRCat, the Australian Dictionary of Biography and Ian Grieve); RadioArchives RA212/RA213 (liner notes prepared with Australian radio historian Ian Grieve) gives 1947 for every chapter; RadioGOLDINdex says episode 1 was heard in Australia on 1947-05-12. Which year? (Trove newspaper listings would settle it.) (OTRR''s 1933 is not counted in log.tsv''s vote; counted, 1932 and 1933 tie.)', 'year left unknown for all 52 chapters (released null); chapters numbered 1-52 by the serial''s own chapter numbers', '1932 (Haendiges; file names copy it); 1933 (OTRR, ''generally thought''); 1947 (RadioArchives / Ian Grieve; RadioGOLDINdex Australian airing 1947-05-12)'),
  ('goldindex:30723', 'title differs', '#36: ''Jeffrey Explains His Background to Sir Morgan'' (Haendiges) or ''... to Sir Thomas Motford'' (RadioArchives)?', 'Jeffrey Explains His Background to Sir Morgan; RadioArchives'' wording as an alternate title', 'Jeffrey Explains His Background to Sir Morgan (Haendiges, weight 2); Jeffrey Explains his Background to Sir Thomas Motford (RadioArchives, weight 1)'),
  ('goldindex:60403', 'title differs', '#41: ''Morgan Attacks and Sacks a Town, Santa Pora'' or ''Morgan Attacks and Sacks Santa Pora''?', 'Morgan Attacks and Sacks a Town, Santa Pora (Haendiges); RadioArchives'' wording as an alternate title', 'Morgan Attacks and Sacks a Town, Santa Pora (Haendiges); Morgan Attacks and Sacks Santa Pora (RadioArchives)'),
  ('goldindex:30728', 'title differs', '#45: ''Jeffrey Under Diatz Control and Torture'' or ''Jeffrey is under Diatz Control''?', 'Jeffrey Under Diatz Control and Torture (Haendiges); RadioArchives'' wording as an alternate title', 'Jeffrey Under Diatz Control and Torture (Haendiges); Jeffrey is under Diatz Control (RadioArchives)'),
  ('goldindex:30729', 'title differs', '#46: Haendiges ''Jeffrey Is Tortued by Diatz Foor Information'' (typos) or RadioArchives ''Jeffrey is Tortured by Diatz for Information''?', 'Jeffrey Is Tortured by Diatz for Information (Haendiges'' wording, typos corrected; no alternate)', 'Jeffrey Is Tortued by Diatz Foor Information (Haendiges); Jeffrey is Tortured by Diatz for Information (RadioArchives)'),
  ('goldindex:60406', 'title differs', '#48: ''Escape and Flee the Slave Market'' or ''Escapes the Slave Market''?', 'Escape and Flee the Slave Market (Haendiges); RadioArchives'' wording as an alternate title', 'Escape and Flee the Slave Market (Haendiges); Escapes the Slave Market (RadioArchives)'),
  ('goldindex:30731', 'title differs', '#52: ''Morgan Freed - and the Series Ends'' or ''Morgan is Freed and the Series concludes''?', 'Morgan Freed - and the Series Ends (Haendiges); RadioArchives'' wording as an alternate title', 'Morgan Freed - and the Series Ends (Haendiges); Morgan is Freed and the Series concludes (RadioArchives)'),
  (null, 'uncertain credit', 'Maurice Francis and Nell Sterling come only from OTRR''s ''We believe that Maurice Francis ... and Nell Sterling ... were also featured''. Load them as cast? (Neither is on file in crv.person.)', 'not loaded (no person created) until a second source names them', 'load as cast; leave out'),
  (null, 'scope', 'archive.org has ''Afloat With Henry Morgan (Sth African Version)'', 52 chapters (item chapter-01_202102, ''South African Radio Show Collection No 23''). A separate South African production (other-country version) or the same transcriptions aired in South Africa?', 'not in this log (out of scope until known)', 'separate production (own run); same transcriptions (airings only)'),
  (null, 'character name', 'The villain is ''Diatz'' in Haendiges and RadioArchives titles but ''Diaz'' in RadioGOLDINdex synopses. Which spelling?', 'titles keep Diatz; no characters loaded', 'Diatz (Haendiges, RadioArchives); Diaz (RadioGOLDINdex)');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: Afloat with Henry Morgan', v.category, null, v.taken, v.options, v.question
  from afloat_with_henry_morgan_rv v cross join crv.show s left join afloat_with_henry_morgan_map m on m.key = v.key
 where s.slug = 'afloat-with-henry-morgan'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: Afloat with Henry Morgan');
do $$ declare missing int; begin
  select count(*) into missing from afloat_with_henry_morgan_ep x where not exists (select 1 from afloat_with_henry_morgan_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0125: % episodes did not load', missing; end if;
  select count(*) into missing from afloat_with_henry_morgan_cr c join afloat_with_henry_morgan_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0125: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'afloat-with-henry-morgan', 'V0125 episode log loaded');

commit;
