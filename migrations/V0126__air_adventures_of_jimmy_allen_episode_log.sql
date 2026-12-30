-- V0126: The Air Adventures of Jimmy Allen episode log, cast and crew (from crv.research)
--
-- 136 episodes (136 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- archive-org-haendiges, goldindex, haendiges, otrdownloads.
-- 1 rows left out, 1 merged (crv.research shows/air-adventures-of-jimmy-allen/load.json gives each reason).
-- 36 episode credits, 4 new people, 8 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. Two productions, both syndicated (transcriptions sold station by station,
--   never a network), so they get release years, not airdates. The 1933-37 World Broadcasting serial: #417-500
--   load as 1936 (Haendiges, the only family giving a year); #11, 12, 15, 16 (RadioGOLDINdex only, no year in any
--   source) load as 1933, a year inferred from their chapter numbers and the 1933-02-23 first broadcast (review).
--   The 1946-47 Kansas City revival (#1001 up): the scout's default (review) keeps them in the revival and drops
--   Haendiges's 1937; #1001-1004 load as 1946 (the first chapters of a revival first broadcast 1946-10-14),
--   #1039-1130 with the year unknown (1946 or 1947). Episodes are put in order by transcription chapter number
--   within each run (order_by Haendiges's numbers; the four RadioGOLDINdex-only 1930s chapters and #1001-1004 are
--   placed by their year); the loader's episode numbers are 1..N in that order, not the transcription numbers
--   (review). RadioGOLDINdex's two #1089 recordings (61162 audition/sales presentation, 82918 the program alone)
--   are one episode: merged. The file numbered 486 (otrdownloads, archive.org; in neither Haendiges nor
--   RadioGOLDINdex; otrdownloads gives it #482's synopsis) is left out until heard; #487 (Haendiges title) is
--   kept. Names follow the Sky King plan: Bob Burt / Robert M. Burtt -> Robert Burtt 3158, Bill Moore / Wilfred G.
--   Moore -> Bill Moore 13756 (misspellings and name forms, no aliases); Robert Fiske is a new person, not Robert
--   Fisher. Credits RadioGOLDINdex marks uncertain ('(?)', 'possible lead actor') are kept out where they are the
--   only evidence (John Gibson, Murray McLean); John Frank loads (director per Wikipedia; Jimmie Allen per Dunning
--   p.33, already on file), with the 1930s lead on review.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'air-adventures-of-jimmy-allen' and is_active) then raise exception 'V0126: show air-adventures-of-jimmy-allen not found'; end if; end $$;

drop table if exists air_adventures_of_jimmy_allen_src;
create temp table air_adventures_of_jimmy_allen_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into air_adventures_of_jimmy_allen_src values
  ('archive-org-haendiges', 'Internet Archive uploads whose file names copy a Jerry Haendiges log: The Air Adventures of Jimmy Allen', 4, 'https://archive.org/'),
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): The Air Adventures of Jimmy Allen', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): The Air Adventures of Jimmy Allen', 4, 'https://www.otrsite.com/logs/'),
  ('otrdownloads', 'oldtimeradiodownloads.com (RadioGOLDINdex notes): The Air Adventures of Jimmy Allen', 4, 'https://www.oldtimeradiodownloads.com/'),
  ('wikipedia', 'Wikipedia: The Air Adventures of Jimmy Allen', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/air-adventures-of-jimmy-allen).'
  from air_adventures_of_jimmy_allen_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists air_adventures_of_jimmy_allen_ep;
create temp table air_adventures_of_jimmy_allen_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into air_adventures_of_jimmy_allen_ep values
  ('goldindex:17696', 1, null, date '1933-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', 'Release year inferred from the chapter number (serial first broadcast 1933-02-23).', 'single-source', 'goldindex:17696'),
  ('goldindex:17697', 2, null, date '1933-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', 'Release year inferred from the chapter number (serial first broadcast 1933-02-23).', 'single-source', 'goldindex:17697'),
  ('goldindex:17698', 3, null, date '1933-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', 'Release year inferred from the chapter number (serial first broadcast 1933-02-23).', 'single-source', 'goldindex:17698'),
  ('goldindex:17699', 4, null, date '1933-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', 'Release year inferred from the chapter number (serial first broadcast 1933-02-23).', 'single-source', 'goldindex:17699 otrdownloads:p6-04'),
  ('goldindex:48276', 5, 'Jacques Loon Jumps Jimmie', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48276 haendiges:ep417 otrdownloads:p1-01 archive-org-haendiges:ia-417'),
  ('goldindex:48277', 6, 'Flash Lewis Is Rescued', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48277 haendiges:ep418 otrdownloads:p1-02 archive-org-haendiges:ia-418'),
  ('goldindex:48278', 7, 'Jerome Geraque Tells His Story', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48278 haendiges:ep419 otrdownloads:p1-03 archive-org-haendiges:ia-419'),
  ('goldindex:48279', 8, 'Choosing Sides', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48279 haendiges:ep420 otrdownloads:p1-04 archive-org-haendiges:ia-420'),
  ('goldindex:48280', 9, 'The Battle Rages On', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48280 haendiges:ep421 otrdownloads:p1-05 archive-org-haendiges:ia-421'),
  ('goldindex:48281', 10, 'Planning the Escape', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48281 haendiges:ep422 otrdownloads:p1-06 archive-org-haendiges:ia-422'),
  ('goldindex:48282', 11, 'Jimmie Is Still Missing', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48282 haendiges:ep423 otrdownloads:p1-07 archive-org-haendiges:ia-423'),
  ('goldindex:48283', 12, 'Speed and Jimmie Must Win Race', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48283 haendiges:ep424 otrdownloads:p1-08 archive-org-haendiges:ia-424'),
  ('goldindex:48284', 13, 'Speed Explains the Auto-Pilot', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48284 haendiges:ep425 otrdownloads:p1-09 archive-org-haendiges:ia-425'),
  ('goldindex:48285', 14, 'The International Air Race', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48285 haendiges:ep426 otrdownloads:p1-10 archive-org-haendiges:ia-426'),
  ('goldindex:48286', 15, 'The Russian Plane Needs Help', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48286 haendiges:ep439 otrdownloads:p1-11 archive-org-haendiges:ia-439'),
  ('goldindex:48287', 16, 'The Race Continues', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48287 haendiges:ep440 otrdownloads:p1-12 archive-org-haendiges:ia-440'),
  ('goldindex:48288', 17, 'Jimmie''s Plane Runs Out of Gas', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48288 haendiges:ep441 otrdownloads:p1-13 archive-org-haendiges:ia-441'),
  ('goldindex:48289', 18, 'Speed Lands Plane in the Fog', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48289 haendiges:ep442 otrdownloads:p1-14 archive-org-haendiges:ia-442'),
  ('goldindex:48475', 19, 'Chinese Want to Destroy Planes', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48475 haendiges:ep447 otrdownloads:p1-15 archive-org-haendiges:ia-447'),
  ('goldindex:48476', 20, 'Jimmie Awakes and Revives Speed', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48476 haendiges:ep448 otrdownloads:p1-16 archive-org-haendiges:ia-448'),
  ('goldindex:48477', 21, 'The Russians Won, but How?', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48477 haendiges:ep450 otrdownloads:p1-17 archive-org-haendiges:ia-450'),
  ('goldindex:48478', 22, 'Jimmie Is Being Questioned for Murder', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48478 haendiges:ep458 otrdownloads:p1-18 archive-org-haendiges:ia-458'),
  ('goldindex:48479', 23, 'Looking for Clues in Boston', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48479 haendiges:ep459 otrdownloads:p1-19 archive-org-haendiges:ia-459'),
  ('goldindex:48480', 24, 'Police Want Proof of Jimmie''s Innocent', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48480 haendiges:ep464 otrdownloads:p1-20 archive-org-haendiges:ia-464'),
  ('goldindex:48481', 25, 'Daniel Dawson Accuses Jimmie at the Inquest', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48481 haendiges:ep465 otrdownloads:p1-21 archive-org-haendiges:ia-465'),
  ('goldindex:48482', 26, 'Jimmie Is Cleared of Murder Charges', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48482 haendiges:ep468 otrdownloads:p1-22 archive-org-haendiges:ia-468'),
  ('goldindex:48483', 27, 'Recreating the Crime', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48483 haendiges:ep469 otrdownloads:p1-23 archive-org-haendiges:ia-469'),
  ('goldindex:48484', 28, 'Jimmie Escapes from Dawson', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48484 haendiges:ep476 otrdownloads:p1-24 archive-org-haendiges:ia-476'),
  ('goldindex:48485', 29, 'Dawson Held by Jimmie and Speed', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48485 haendiges:ep477 otrdownloads:p1-25 archive-org-haendiges:ia-477'),
  ('goldindex:48486', 30, 'Boys Dress as Seamen', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48486 haendiges:ep482 otrdownloads:p2-01 archive-org-haendiges:ia-482'),
  ('goldindex:48487', 31, 'Waiting for Black Pete', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48487 haendiges:ep483 otrdownloads:p2-02 archive-org-haendiges:ia-483'),
  ('goldindex:48488', 32, 'Stowaways', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'goldindex:48488 haendiges:ep484'),
  ('haendiges:ep487', 33, 'Dick Butterfield Is Ship''s Cook', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'haendiges:ep487 otrdownloads:p2-04 archive-org-haendiges:ia-487'),
  ('haendiges:ep490', 34, 'Butterfield Frees Jimmie and Speed', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'haendiges:ep490 otrdownloads:p2-05 archive-org-haendiges:ia-490'),
  ('haendiges:ep491', 35, 'Cuban Police Arrive', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'haendiges:ep491 otrdownloads:p2-06 archive-org-haendiges:ia-491'),
  ('haendiges:ep492', 36, 'U.S. Consul to the Rescue', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'haendiges:ep492 otrdownloads:p2-07 archive-org-haendiges:ia-492'),
  ('haendiges:ep493', 37, 'Back in the U.S.A.', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'haendiges:ep493 otrdownloads:p5-21'),
  ('haendiges:ep494', 38, 'Going to Mexico', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'haendiges:ep494 otrdownloads:p5-22'),
  ('haendiges:ep495', 39, 'Arriving in Tampico', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'haendiges:ep495 otrdownloads:p5-23'),
  ('haendiges:ep500', 40, 'Returning from Mining Company', date '1936-01-01', 'year', 1, true, true, null, '1933-37 World Broadcasting transcription', null, 'agreed', 'haendiges:ep500 otrdownloads:p5-24'),
  ('goldindex:150', 41, null, date '1946-01-01', 'year', 1, true, true, null, '1946-47 Kansas City revival', 'Survives as an audition and sales presentation (Russell C. Comer Radio Productions).', 'single-source', 'goldindex:150'),
  ('goldindex:64173', 42, null, date '1946-01-01', 'year', 1, true, true, null, '1946-47 Kansas City revival', null, 'single-source', 'goldindex:64173'),
  ('goldindex:64174', 43, null, date '1946-01-01', 'year', 1, true, true, null, '1946-47 Kansas City revival', null, 'single-source', 'goldindex:64174'),
  ('goldindex:64175', 44, null, date '1946-01-01', 'year', 1, true, true, null, '1946-47 Kansas City revival', null, 'single-source', 'goldindex:64175'),
  ('goldindex:82074', 45, 'Reluctance for Solo Flight', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82074 haendiges:ep1039 otrdownloads:p2-08 archive-org-haendiges:ia-1039'),
  ('goldindex:82075', 46, 'Speed Lands Jimmie''s Plane', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82075 haendiges:ep1040 otrdownloads:p2-09 archive-org-haendiges:ia-1040'),
  ('goldindex:82076', 47, 'Sabotage Suspected', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82076 haendiges:ep1041 otrdownloads:p2-10 archive-org-haendiges:ia-1041'),
  ('goldindex:82077', 48, 'Speed to Be Jimmie''s New Instructor', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82077 haendiges:ep1042 otrdownloads:p2-11 archive-org-haendiges:ia-1042'),
  ('goldindex:82078', 49, 'Secret Drawings Stolen', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82078 haendiges:ep1043 otrdownloads:p2-12 archive-org-haendiges:ia-1043'),
  ('goldindex:82079', 50, 'Major Moto Spotted', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82079 haendiges:ep1044 otrdownloads:p2-13 archive-org-haendiges:ia-1044'),
  ('goldindex:82080', 51, 'Strut Breaks During Flight', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82080 haendiges:ep1045 otrdownloads:p2-14 archive-org-haendiges:ia-1045'),
  ('goldindex:82081', 52, 'Looking Over Wreckage', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82081 haendiges:ep1046 otrdownloads:p2-15 archive-org-haendiges:ia-1046'),
  ('goldindex:82082', 53, 'Flash Overhears Meeting Time', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82082 haendiges:ep1047 otrdownloads:p2-16 archive-org-haendiges:ia-1047'),
  ('goldindex:82083', 54, 'Secret Meeting Overheard', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82083 haendiges:ep1048 otrdownloads:p2-17 archive-org-haendiges:ia-1048'),
  ('goldindex:82084', 55, 'Lead Bars Found in Major Moto''s Pockets', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82084 haendiges:ep1049 otrdownloads:p2-18 archive-org-haendiges:ia-1049'),
  ('goldindex:82085', 56, 'Trouble During Test Flight', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82085 haendiges:ep1050 otrdownloads:p2-19 archive-org-haendiges:ia-1050'),
  ('goldindex:82086', 57, 'Lead Weight Found in Wreckage', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82086 haendiges:ep1051 otrdownloads:p2-20 archive-org-haendiges:ia-1051'),
  ('goldindex:82087', 58, 'Near Collision with Major Moto', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82087 haendiges:ep1052 otrdownloads:p2-21 archive-org-haendiges:ia-1052'),
  ('goldindex:82088', 59, 'Stolen Documents Found in Speed''s Possession', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82088 haendiges:ep1053 otrdownloads:p2-22 archive-org-haendiges:ia-1053'),
  ('goldindex:82089', 60, 'Speed Held at Gunpoint', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82089 haendiges:ep1054 otrdownloads:p2-23 archive-org-haendiges:ia-1054'),
  ('goldindex:82090', 61, 'Setting Trap for Thieves', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82090 haendiges:ep1055 otrdownloads:p2-24 archive-org-haendiges:ia-1055'),
  ('goldindex:82091', 62, 'Mason Spotted in the Hanger', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82091 haendiges:ep1056 otrdownloads:p2-25 archive-org-haendiges:ia-1056'),
  ('goldindex:82092', 63, 'Speed Cleared/thieves Caught', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82092 haendiges:ep1057 otrdownloads:p3-01 archive-org-haendiges:ia-1057'),
  ('goldindex:82093', 64, 'Pursuing Major Moto', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82093 haendiges:ep1058 otrdownloads:p3-02 archive-org-haendiges:ia-1058'),
  ('goldindex:82094', 65, 'Major Moto''s Plane Shot Down', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82094 haendiges:ep1059 otrdownloads:p3-03 archive-org-haendiges:ia-1059'),
  ('goldindex:82095', 66, 'Search for Major Moto', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82095 haendiges:ep1060 otrdownloads:p3-04 archive-org-haendiges:ia-1060'),
  ('goldindex:82096', 67, 'Major Moto Captured', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82096 haendiges:ep1061 otrdownloads:p3-05 archive-org-haendiges:ia-1061'),
  ('goldindex:82097', 68, 'Imposter Leaves with Major Moto and Secret Documents', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82097 haendiges:ep1062 otrdownloads:p3-06 archive-org-haendiges:ia-1062'),
  ('goldindex:82098', 69, 'Kidnapped by Moto''s Gang', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82098 haendiges:ep1063 otrdownloads:p3-07 archive-org-haendiges:ia-1063'),
  ('goldindex:82099', 70, 'Moto''s Gang Captured/secret Papers Recovered', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82099 haendiges:ep1064 otrdownloads:p3-08 archive-org-haendiges:ia-1064'),
  ('goldindex:82100', 71, 'Solo Flight', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82100 haendiges:ep1065 otrdownloads:p3-09 archive-org-haendiges:ia-1065'),
  ('goldindex:82101', 72, 'Gangsters to Escape', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82101 haendiges:ep1066 otrdownloads:p3-10 archive-org-haendiges:ia-1066'),
  ('goldindex:82896', 73, 'Dick Needs a Job', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82896 haendiges:ep1067 otrdownloads:p3-11 archive-org-haendiges:ia-1067'),
  ('goldindex:82897', 74, 'Offer to Buy Tract of Land', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82897 haendiges:ep1068 otrdownloads:p3-12 archive-org-haendiges:ia-1068'),
  ('goldindex:82898', 75, 'Mrs. Croft Wants to Sell Land', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82898 haendiges:ep1069 otrdownloads:p3-13 archive-org-haendiges:ia-1069'),
  ('goldindex:82899', 76, 'Signing of Agreement Delayed', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82899 haendiges:ep1070 otrdownloads:p3-14 archive-org-haendiges:ia-1070'),
  ('goldindex:82900', 77, 'Suspicious of Rip Bender', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82900 haendiges:ep1071 otrdownloads:p3-15 archive-org-haendiges:ia-1071'),
  ('goldindex:82901', 78, 'Plans to Look Over Property', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82901 haendiges:ep1072 otrdownloads:p3-16 archive-org-haendiges:ia-1072'),
  ('goldindex:82902', 79, 'Discussing Flight Plan to Texas', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82902 haendiges:ep1073 otrdownloads:p3-17 archive-org-haendiges:ia-1073'),
  ('goldindex:82903', 80, 'Gangster''s Plane Seen', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82903 haendiges:ep1074 otrdownloads:p3-18 archive-org-haendiges:ia-1074'),
  ('goldindex:82904', 81, 'Spark Plugs Switched', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82904 haendiges:ep1075 otrdownloads:p3-19 archive-org-haendiges:ia-1075'),
  ('goldindex:82905', 82, 'Fight with Biffer & Ace', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82905 haendiges:ep1076 otrdownloads:p3-20 archive-org-haendiges:ia-1076'),
  ('goldindex:82906', 83, 'Oil Pressure Drops', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82906 haendiges:ep1077 otrdownloads:p3-21 archive-org-haendiges:ia-1077'),
  ('goldindex:82907', 84, 'Forced Landing', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82907 haendiges:ep1078 otrdownloads:p3-22 archive-org-haendiges:ia-1078'),
  ('goldindex:82908', 85, 'Telegram for Mrs. Croft', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82908 haendiges:ep1079 otrdownloads:p3-23 archive-org-haendiges:ia-1079'),
  ('goldindex:82909', 86, 'Airplane Heard', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82909 haendiges:ep1080 otrdownloads:p3-24 archive-org-haendiges:ia-1080'),
  ('goldindex:82910', 87, 'Jimmie, Flash & Speed Finally Arrive', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82910 haendiges:ep1081 otrdownloads:p3-25 archive-org-haendiges:ia-1081'),
  ('goldindex:82911', 88, 'Looking Over the Croft Property', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82911 haendiges:ep1082 otrdownloads:p4-01 archive-org-haendiges:ia-1082'),
  ('goldindex:82912', 89, 'Told of Buried Treasure', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82912 haendiges:ep1083 otrdownloads:p4-02 archive-org-haendiges:ia-1083'),
  ('goldindex:82913', 90, 'Airplane Tracks Seen', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82913 haendiges:ep1084 otrdownloads:p4-03 archive-org-haendiges:ia-1084'),
  ('goldindex:82914', 91, 'Russell Seen on the Mountain', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82914 haendiges:ep1085 otrdownloads:p4-04 archive-org-haendiges:ia-1085'),
  ('goldindex:82915', 92, 'Parchment Found', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82915 haendiges:ep1086 otrdownloads:p4-05 archive-org-haendiges:ia-1086'),
  ('goldindex:82916', 93, 'Parchment Is Treasure Map', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82916 haendiges:ep1087 otrdownloads:p4-06 archive-org-haendiges:ia-1087'),
  ('goldindex:82917', 94, 'Flash Reads Poetry', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82917 haendiges:ep1088 otrdownloads:p4-07 archive-org-haendiges:ia-1088'),
  ('goldindex:61162', 95, 'Speed Discovers Bomb', null, null, 1, true, true, null, '1946-47 Kansas City revival', 'Survives twice: as an audition and sales presentation, and as the program alone (incomplete).', 'agreed', 'goldindex:61162 haendiges:ep1089 otrdownloads:p4-08 archive-org-haendiges:ia-1089 goldindex:82918'),
  ('goldindex:82919', 96, 'Landmark Found', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82919 haendiges:ep1090 otrdownloads:p4-09 archive-org-haendiges:ia-1090'),
  ('goldindex:82920', 97, 'Bag of Gold Coins Found', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82920 haendiges:ep1091 otrdownloads:p4-10 archive-org-haendiges:ia-1091'),
  ('goldindex:82921', 98, 'Hiding Airplane', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82921 haendiges:ep1092 otrdownloads:p4-11 archive-org-haendiges:ia-1092'),
  ('goldindex:82922', 99, 'Plan to Apprehend the Gangsters', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82922 haendiges:ep1093 otrdownloads:p4-12 archive-org-haendiges:ia-1093'),
  ('goldindex:82923', 100, 'Barbara Kidnapped', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82923 haendiges:ep1094 otrdownloads:p4-13 archive-org-haendiges:ia-1094'),
  ('goldindex:82832', 101, 'Leaving for Home', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82832 haendiges:ep1095 otrdownloads:p4-14 archive-org-haendiges:ia-1095'),
  ('goldindex:82833', 102, 'Telegram for Jimmie', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82833 haendiges:ep1096 otrdownloads:p4-15 archive-org-haendiges:ia-1096'),
  ('goldindex:82834', 103, 'Collision in the Air', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82834 haendiges:ep1097 otrdownloads:p4-16 archive-org-haendiges:ia-1097'),
  ('goldindex:82835', 104, 'Movie Contract Offered', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82835 haendiges:ep1098 otrdownloads:p4-17 archive-org-haendiges:ia-1098'),
  ('goldindex:82836', 105, 'Telephone Threat', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82836 haendiges:ep1099 otrdownloads:p4-18 archive-org-haendiges:ia-1099'),
  ('goldindex:82837', 106, 'Proposition from Nails Ballou', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82837 haendiges:ep1100 otrdownloads:p4-19 archive-org-haendiges:ia-1100'),
  ('goldindex:82838', 107, 'Ramsey Recognizes Ballou', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82838 haendiges:ep1101 otrdownloads:p4-20 archive-org-haendiges:ia-1101'),
  ('goldindex:82839', 108, 'Trouble During Practice Flight', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82839 haendiges:ep1102 otrdownloads:p4-21 archive-org-haendiges:ia-1102'),
  ('goldindex:82840', 109, 'Flash Arrives', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82840 haendiges:ep1103 otrdownloads:p4-22 archive-org-haendiges:ia-1103'),
  ('goldindex:82841', 110, 'Harry Phelps Is Unconscious', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82841 haendiges:ep1104 otrdownloads:p4-23 archive-org-haendiges:ia-1104'),
  ('goldindex:82842', 111, 'Mike Blackmailed by Ballou', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82842 haendiges:ep1105 otrdownloads:p4-24 archive-org-haendiges:ia-1105'),
  ('goldindex:82843', 112, 'Collision in the Air', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82843 haendiges:ep1106 otrdownloads:p4-25 archive-org-haendiges:ia-1106'),
  ('goldindex:82844', 113, 'Having to Bail Out', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82844 haendiges:ep1107 otrdownloads:p5-01 archive-org-haendiges:ia-1107'),
  ('goldindex:82845', 114, 'Chasing Harry Phelps in the Air', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82845 haendiges:ep1108 otrdownloads:p5-02 archive-org-haendiges:ia-1108'),
  ('goldindex:82846', 115, 'Speed & Ballou Fight', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82846 haendiges:ep1109 otrdownloads:p5-03 archive-org-haendiges:ia-1109'),
  ('goldindex:82847', 116, 'Discussing Delays with the Filming', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82847 haendiges:ep1110 otrdownloads:p5-04 archive-org-haendiges:ia-1110'),
  ('goldindex:82848', 117, 'Flash Prowling in the Hanger', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82848 haendiges:ep1111 otrdownloads:p5-05 archive-org-haendiges:ia-1111'),
  ('goldindex:82849', 118, 'Flash Questions Mike', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82849 haendiges:ep1112 otrdownloads:p5-06 archive-org-haendiges:ia-1112'),
  ('goldindex:82850', 119, 'Plans for Crash Being Made', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82850 haendiges:ep1113 otrdownloads:p5-07 archive-org-haendiges:ia-1113'),
  ('goldindex:82851', 120, 'Warning from Mike', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82851 haendiges:ep1114 otrdownloads:p5-08 archive-org-haendiges:ia-1114'),
  ('goldindex:82852', 121, 'Jimmie Does the Crash Stunt', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82852 haendiges:ep1115 otrdownloads:p5-09 archive-org-haendiges:ia-1115'),
  ('goldindex:82853', 122, 'Mike Disappears', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82853 haendiges:ep1116 otrdownloads:p5-10 archive-org-haendiges:ia-1116'),
  ('goldindex:82854', 123, 'Apology Letter from Mike', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82854 haendiges:ep1117 otrdownloads:p5-11 archive-org-haendiges:ia-1117'),
  ('goldindex:82855', 124, 'Sandy Carson Arrives', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82855 haendiges:ep1118 otrdownloads:p5-12 archive-org-haendiges:ia-1118'),
  ('goldindex:82856', 125, 'Crash Landing', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82856 haendiges:ep1119 otrdownloads:p5-13 archive-org-haendiges:ia-1119'),
  ('goldindex:82857', 126, 'Asking Roy for Help', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82857 haendiges:ep1120 otrdownloads:p5-14 archive-org-haendiges:ia-1120'),
  ('goldindex:82858', 127, 'Manuscripts Found', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82858 haendiges:ep1121 otrdownloads:p5-15 archive-org-haendiges:ia-1121'),
  ('goldindex:82859', 128, 'Where Is Harry Phelps?', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82859 haendiges:ep1122 otrdownloads:p5-16 archive-org-haendiges:ia-1122'),
  ('goldindex:82860', 129, 'Harry Phelps Fell Out of Plane', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82860 haendiges:ep1123 otrdownloads:p5-17 archive-org-haendiges:ia-1123'),
  ('goldindex:82861', 130, 'Ballou Was Nazi Spy', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82861 haendiges:ep1124 otrdownloads:p5-18 archive-org-haendiges:ia-1124'),
  ('goldindex:82862', 131, 'Harry Phelps Is Dead', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82862 haendiges:ep1125 otrdownloads:p5-19 archive-org-haendiges:ia-1125'),
  ('goldindex:82863', 132, 'Ballou Killed', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82863 haendiges:ep1126 otrdownloads:p5-20 archive-org-haendiges:ia-1126'),
  ('goldindex:82864', 133, 'Talking with Monsoon Engine Executives', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82864 haendiges:ep1127 otrdownloads:p5-25'),
  ('goldindex:82865', 134, 'Lays Ground Rules Down for Rags', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82865 haendiges:ep1128 otrdownloads:p6-01'),
  ('goldindex:82866', 135, 'Engine Trouble', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82866 haendiges:ep1129 otrdownloads:p6-02'),
  ('goldindex:82867', 136, 'Wings Votes Against Jimmie''s Second Chance', null, null, 1, true, true, null, '1946-47 Kansas City revival', null, 'agreed', 'goldindex:82867 haendiges:ep1130 otrdownloads:p6-03');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "1933-37 World Broadcasting transcription", "from": "1933-02-01", "to": "1945-12-31", "notes": "15-minute transcribed serial by Robert M. Burtt and Wilfred G. Moore, produced by Russell C. Comer, recorded at World Broadcasting System; first broadcast 1933-02-23 on WDAF, KLZ and KVOO (Wikipedia); Skelly Oil, later Richfield Oil and local sponsors; never on a network. Production ceased 1937; repeats aired until 1943 (Wikipedia) - airings, not episodes."}, {"label": "1946-47 Kansas City revival", "from": "1946-01-01", "to": "1960-12-31", "notes": "New production with a new Kansas City cast (Jack Anthony as Jimmie, Shelby Storck as Speed, Al Christy as Flash), reworked 1930s scripts; first broadcast 1946-10-14 on KFH Wichita, cancelled end of 1947 after more than 400 episodes; repeats to the mid-1950s (Wikipedia). RadioGOLDINdex numbers these 1001 up (synopses mention P-38s and jets: post-war); Haendiges dates the same numbers 1937 (contested, see review)."}]',
       'shows/air-adventures-of-jimmy-allen/dossier.md', 5, 'Title spelled ''Jimmie'' on the show and in every source; crv title uses ''Jimmy''. Chapter numbers are the transcription numbers; runs assigned by number (under 1000: 1930s; 1001 up: revival). Syndicated: years, not airdates.'
  from crv.show s where s.slug = 'air-adventures-of-jimmy-allen' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'air-adventures-of-jimmy-allen' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists air_adventures_of_jimmy_allen_re;
create temp table air_adventures_of_jimmy_allen_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into air_adventures_of_jimmy_allen_re values
  ('goldindex:17696', '1933-37 World Broadcasting transcription', 37, date '1933-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:17697', '1933-37 World Broadcasting transcription', 38, date '1933-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:17698', '1933-37 World Broadcasting transcription', 39, date '1933-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:17699', '1933-37 World Broadcasting transcription', 40, date '1933-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:48276', '1933-37 World Broadcasting transcription', 1, date '1936-01-01', 'year', 'Jacques Loon Jumps Jimmie', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Jacques Loon Jumps Jimmie": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48277', '1933-37 World Broadcasting transcription', 2, date '1936-01-01', 'year', 'Flash Lewis Is Rescued', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Flash Lewis Is Rescued": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48278', '1933-37 World Broadcasting transcription', 3, date '1936-01-01', 'year', 'Jerome Geraque Tells His Story', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Jerome Geraque Tells His Story": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48279', '1933-37 World Broadcasting transcription', 4, date '1936-01-01', 'year', 'Choosing Sides', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Choosing Sides": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48280', '1933-37 World Broadcasting transcription', 5, date '1936-01-01', 'year', 'The Battle Rages On', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"The Battle Rages On": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48281', '1933-37 World Broadcasting transcription', 6, date '1936-01-01', 'year', 'Planning the Escape', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Planning the Escape": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48282', '1933-37 World Broadcasting transcription', 7, date '1936-01-01', 'year', 'Jimmie Is Still Missing', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Jimmie Is Still Missing": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48283', '1933-37 World Broadcasting transcription', 8, date '1936-01-01', 'year', 'Speed and Jimmie Must Win Race', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Speed and Jimmie Must Win Race": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48284', '1933-37 World Broadcasting transcription', 9, date '1936-01-01', 'year', 'Speed Explains the Auto-Pilot', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Speed Explains the Auto-Pilot": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48285', '1933-37 World Broadcasting transcription', 10, date '1936-01-01', 'year', 'The International Air Race', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"The International Air Race": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48286', '1933-37 World Broadcasting transcription', 11, date '1936-01-01', 'year', 'The Russian Plane Needs Help', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"The Russian Plane Needs Help": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48287', '1933-37 World Broadcasting transcription', 12, date '1936-01-01', 'year', 'The Race Continues', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"The Race Continues": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48288', '1933-37 World Broadcasting transcription', 13, date '1936-01-01', 'year', 'Jimmie''s Plane Runs Out of Gas', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Jimmie''s Plane Runs Out of Gas": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48289', '1933-37 World Broadcasting transcription', 14, date '1936-01-01', 'year', 'Speed Lands Plane in the Fog', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Speed Lands Plane in the Fog": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48475', '1933-37 World Broadcasting transcription', 15, date '1936-01-01', 'year', 'Chinese Want to Destroy Planes', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Chinese Want to Destroy Planes": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48476', '1933-37 World Broadcasting transcription', 16, date '1936-01-01', 'year', 'Jimmie Awakes and Revives Speed', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Jimmie Awakes and Revives Speed": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48477', '1933-37 World Broadcasting transcription', 17, date '1936-01-01', 'year', 'The Russians Won, but How?', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"The Russians Won, but How?": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48478', '1933-37 World Broadcasting transcription', 18, date '1936-01-01', 'year', 'Jimmie Is Being Questioned for Murder', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Jimmie Is Being Questioned for Murder": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48479', '1933-37 World Broadcasting transcription', 19, date '1936-01-01', 'year', 'Looking for Clues in Boston', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Looking for Clues in Boston": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48480', '1933-37 World Broadcasting transcription', 20, date '1936-01-01', 'year', 'Police Want Proof of Jimmie''s Innocent', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Police Want Proof of Jimmie''s Innocent": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48481', '1933-37 World Broadcasting transcription', 21, date '1936-01-01', 'year', 'Daniel Dawson Accuses Jimmie at the Inquest', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Daniel Dawson Accuses Jimmie at the Inquest": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48482', '1933-37 World Broadcasting transcription', 22, date '1936-01-01', 'year', 'Jimmie Is Cleared of Murder Charges', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Jimmie Is Cleared of Murder Charges": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48483', '1933-37 World Broadcasting transcription', 23, date '1936-01-01', 'year', 'Recreating the Crime', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Recreating the Crime": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48484', '1933-37 World Broadcasting transcription', 24, date '1936-01-01', 'year', 'Jimmie Escapes from Dawson', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Jimmie Escapes from Dawson": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48485', '1933-37 World Broadcasting transcription', 25, date '1936-01-01', 'year', 'Dawson Held by Jimmie and Speed', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Dawson Held by Jimmie and Speed": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48486', '1933-37 World Broadcasting transcription', 26, date '1936-01-01', 'year', 'Boys Dress as Seamen', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Boys Dress as Seamen": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48487', '1933-37 World Broadcasting transcription', 27, date '1936-01-01', 'year', 'Waiting for Black Pete', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Waiting for Black Pete": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:48488', '1933-37 World Broadcasting transcription', 28, date '1936-01-01', 'year', 'Stowaways', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Stowaways": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep487', '1933-37 World Broadcasting transcription', 29, date '1936-01-01', 'year', 'Dick Butterfield Is Ship''s Cook', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Dick Butterfield Is Ship''s Cook": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep490', '1933-37 World Broadcasting transcription', 30, date '1936-01-01', 'year', 'Butterfield Frees Jimmie and Speed', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Butterfield Frees Jimmie and Speed": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep491', '1933-37 World Broadcasting transcription', 31, date '1936-01-01', 'year', 'Cuban Police Arrive', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Cuban Police Arrive": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep492', '1933-37 World Broadcasting transcription', 32, date '1936-01-01', 'year', 'U.S. Consul to the Rescue', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"U.S. Consul to the Rescue": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep493', '1933-37 World Broadcasting transcription', 33, date '1936-01-01', 'year', 'Back in the U.S.A.', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Back in the U.S.A.": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep494', '1933-37 World Broadcasting transcription', 34, date '1936-01-01', 'year', 'Going to Mexico', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Going to Mexico": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep495', '1933-37 World Broadcasting transcription', 35, date '1936-01-01', 'year', 'Arriving in Tampico', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Arriving in Tampico": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:ep500', '1933-37 World Broadcasting transcription', 36, date '1936-01-01', 'year', 'Returning from Mining Company', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1936-01-01": 2}, "title": {"Returning from Mining Company": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:150', '1946-47 Kansas City revival', 134, date '1946-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:64173', '1946-47 Kansas City revival', 135, date '1946-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:64174', '1946-47 Kansas City revival', 136, date '1946-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:64175', '1946-47 Kansas City revival', 137, date '1946-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('goldindex:82074', '1946-47 Kansas City revival', 42, null, null, 'Reluctance for Solo Flight', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Reluctance for Solo Flight": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82075', '1946-47 Kansas City revival', 43, null, null, 'Speed Lands Jimmie''s Plane', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Speed Lands Jimmie''s Plane": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82076', '1946-47 Kansas City revival', 44, null, null, 'Sabotage Suspected', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Sabotage Suspected": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82077', '1946-47 Kansas City revival', 45, null, null, 'Speed to Be Jimmie''s New Instructor', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Speed to Be Jimmie''s New Instructor": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82078', '1946-47 Kansas City revival', 46, null, null, 'Secret Drawings Stolen', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Secret Drawings Stolen": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82079', '1946-47 Kansas City revival', 47, null, null, 'Major Moto Spotted', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Major Moto Spotted": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82080', '1946-47 Kansas City revival', 48, null, null, 'Strut Breaks During Flight', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Strut Breaks During Flight": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82081', '1946-47 Kansas City revival', 49, null, null, 'Looking Over Wreckage', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Looking Over Wreckage": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82082', '1946-47 Kansas City revival', 50, null, null, 'Flash Overhears Meeting Time', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Flash Overhears Meeting Time": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82083', '1946-47 Kansas City revival', 51, null, null, 'Secret Meeting Overheard', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Secret Meeting Overheard": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82084', '1946-47 Kansas City revival', 52, null, null, 'Lead Bars Found in Major Moto''s Pockets', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Lead Bars Found in Major Moto''s Pockets": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82085', '1946-47 Kansas City revival', 53, null, null, 'Trouble During Test Flight', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Trouble During Test Flight": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82086', '1946-47 Kansas City revival', 54, null, null, 'Lead Weight Found in Wreckage', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Lead Weight Found in Wreckage": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82087', '1946-47 Kansas City revival', 55, null, null, 'Near Collision with Major Moto', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Near Collision with Major Moto": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82088', '1946-47 Kansas City revival', 56, null, null, 'Stolen Documents Found in Speed''s Possession', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Stolen Documents Found in Speed''s Possession": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82089', '1946-47 Kansas City revival', 57, null, null, 'Speed Held at Gunpoint', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Speed Held at Gunpoint": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82090', '1946-47 Kansas City revival', 58, null, null, 'Setting Trap for Thieves', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Setting Trap for Thieves": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82091', '1946-47 Kansas City revival', 59, null, null, 'Mason Spotted in the Hanger', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Mason Spotted in the Hanger": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82092', '1946-47 Kansas City revival', 60, null, null, 'Speed Cleared/thieves Caught', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Speed Cleared/thieves Caught": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82093', '1946-47 Kansas City revival', 61, null, null, 'Pursuing Major Moto', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Pursuing Major Moto": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82094', '1946-47 Kansas City revival', 62, null, null, 'Major Moto''s Plane Shot Down', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Major Moto''s Plane Shot Down": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82095', '1946-47 Kansas City revival', 63, null, null, 'Search for Major Moto', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Search for Major Moto": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82096', '1946-47 Kansas City revival', 64, null, null, 'Major Moto Captured', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Major Moto Captured": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82097', '1946-47 Kansas City revival', 65, null, null, 'Imposter Leaves with Major Moto and Secret Documents', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Imposter Leaves with Major Moto and Secret Documents": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82098', '1946-47 Kansas City revival', 66, null, null, 'Kidnapped by Moto''s Gang', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Kidnapped by Moto''s Gang": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82099', '1946-47 Kansas City revival', 67, null, null, 'Moto''s Gang Captured/secret Papers Recovered', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Moto''s Gang Captured/secret Papers Recovered": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82100', '1946-47 Kansas City revival', 68, null, null, 'Solo Flight', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Solo Flight": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82101', '1946-47 Kansas City revival', 69, null, null, 'Gangsters to Escape', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Gangsters to Escape": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82896', '1946-47 Kansas City revival', 70, null, null, 'Dick Needs a Job', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Dick Needs a Job": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82897', '1946-47 Kansas City revival', 71, null, null, 'Offer to Buy Tract of Land', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Offer to Buy Tract of Land": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82898', '1946-47 Kansas City revival', 72, null, null, 'Mrs. Croft Wants to Sell Land', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Mrs. Croft Wants to Sell Land": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82899', '1946-47 Kansas City revival', 73, null, null, 'Signing of Agreement Delayed', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Signing of Agreement Delayed": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82900', '1946-47 Kansas City revival', 74, null, null, 'Suspicious of Rip Bender', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Suspicious of Rip Bender": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82901', '1946-47 Kansas City revival', 75, null, null, 'Plans to Look Over Property', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Plans to Look Over Property": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82902', '1946-47 Kansas City revival', 76, null, null, 'Discussing Flight Plan to Texas', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Discussing Flight Plan to Texas": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82903', '1946-47 Kansas City revival', 77, null, null, 'Gangster''s Plane Seen', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Gangster''s Plane Seen": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82904', '1946-47 Kansas City revival', 78, null, null, 'Spark Plugs Switched', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Spark Plugs Switched": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82905', '1946-47 Kansas City revival', 79, null, null, 'Fight with Biffer & Ace', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Fight with Biffer & Ace": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82906', '1946-47 Kansas City revival', 80, null, null, 'Oil Pressure Drops', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Oil Pressure Drops": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82907', '1946-47 Kansas City revival', 81, null, null, 'Forced Landing', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Forced Landing": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82908', '1946-47 Kansas City revival', 82, null, null, 'Telegram for Mrs. Croft', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Telegram for Mrs. Croft": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82909', '1946-47 Kansas City revival', 83, null, null, 'Airplane Heard', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Airplane Heard": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82910', '1946-47 Kansas City revival', 84, null, null, 'Jimmie, Flash & Speed Finally Arrive', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Jimmie, Flash & Speed Finally Arrive": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82911', '1946-47 Kansas City revival', 85, null, null, 'Looking Over the Croft Property', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Looking Over the Croft Property": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82912', '1946-47 Kansas City revival', 86, null, null, 'Told of Buried Treasure', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Told of Buried Treasure": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82913', '1946-47 Kansas City revival', 87, null, null, 'Airplane Tracks Seen', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Airplane Tracks Seen": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82914', '1946-47 Kansas City revival', 88, null, null, 'Russell Seen on the Mountain', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Russell Seen on the Mountain": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82915', '1946-47 Kansas City revival', 89, null, null, 'Parchment Found', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Parchment Found": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82916', '1946-47 Kansas City revival', 90, null, null, 'Parchment Is Treasure Map', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Parchment Is Treasure Map": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82917', '1946-47 Kansas City revival', 91, null, null, 'Flash Reads Poetry', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Flash Reads Poetry": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:61162', '1946-47 Kansas City revival', 92, null, null, 'Speed Discovers Bomb', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Speed Dsicovers Bomb": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82919', '1946-47 Kansas City revival', 93, null, null, 'Landmark Found', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Landmark Found": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82920', '1946-47 Kansas City revival', 94, null, null, 'Bag of Gold Coins Found', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Bag of Gold Coins Found": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82921', '1946-47 Kansas City revival', 95, null, null, 'Hiding Airplane', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Hiding Airplane": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82922', '1946-47 Kansas City revival', 96, null, null, 'Plan to Apprehend the Gangsters', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Plan to Apprehend the Gangsters": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82923', '1946-47 Kansas City revival', 97, null, null, 'Barbara Kidnapped', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Barbara Kidnapped": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82832', '1946-47 Kansas City revival', 98, null, null, 'Leaving for Home', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Leaving for Home": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82833', '1946-47 Kansas City revival', 99, null, null, 'Telegram for Jimmie', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Telegram for Jimmie": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82834', '1946-47 Kansas City revival', 100, null, null, 'Collision in the Air', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Collision in the Air": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82835', '1946-47 Kansas City revival', 101, null, null, 'Movie Contract Offered', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Movie Contract Offered": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82836', '1946-47 Kansas City revival', 102, null, null, 'Telephone Threat', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Telephone Threat": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82837', '1946-47 Kansas City revival', 103, null, null, 'Proposition from Nails Ballou', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Proposition from Nails Ballou": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82838', '1946-47 Kansas City revival', 104, null, null, 'Ramsey Recognizes Ballou', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Ramsey Recognizes Ballou": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82839', '1946-47 Kansas City revival', 105, null, null, 'Trouble During Practice Flight', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Trouble During Practice Flight": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82840', '1946-47 Kansas City revival', 106, null, null, 'Flash Arrives', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Flash Arrives": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82841', '1946-47 Kansas City revival', 107, null, null, 'Harry Phelps Is Unconscious', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Harry Phelps Is Unconscious": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82842', '1946-47 Kansas City revival', 108, null, null, 'Mike Blackmailed by Ballou', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Mike Blackmailed by Ballou": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82843', '1946-47 Kansas City revival', 109, null, null, 'Collision in the Air', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Collision in the Air": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82844', '1946-47 Kansas City revival', 110, null, null, 'Having to Bail Out', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Having to Bail Out": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82845', '1946-47 Kansas City revival', 111, null, null, 'Chasing Harry Phelps in the Air', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Chasing Harry Phelps in the Air": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82846', '1946-47 Kansas City revival', 112, null, null, 'Speed & Ballou Fight', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Speed & Ballou Fight": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82847', '1946-47 Kansas City revival', 113, null, null, 'Discussing Delays with the Filming', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Discussing Delays with the Filming": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82848', '1946-47 Kansas City revival', 114, null, null, 'Flash Prowling in the Hanger', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Flash Prowling in the Hanger": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82849', '1946-47 Kansas City revival', 115, null, null, 'Flash Questions Mike', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Flash Questions Mike": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82850', '1946-47 Kansas City revival', 116, null, null, 'Plans for Crash Being Made', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Plans for Crash Being Made": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82851', '1946-47 Kansas City revival', 117, null, null, 'Warning from Mike', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Warning from Mike": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82852', '1946-47 Kansas City revival', 118, null, null, 'Jimmie Does the Crash Stunt', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Jimmie Does the Crash Stunt": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82853', '1946-47 Kansas City revival', 119, null, null, 'Mike Disappears', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Mike Disappears": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82854', '1946-47 Kansas City revival', 120, null, null, 'Apology Letter from Mike', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Apology Letter from Mike": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82855', '1946-47 Kansas City revival', 121, null, null, 'Sandy Carson Arrives', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Sandy Carson Arrives": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82856', '1946-47 Kansas City revival', 122, null, null, 'Crash Landing', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Crash Landing": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82857', '1946-47 Kansas City revival', 123, null, null, 'Asking Roy for Help', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Asking Roy for Help": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82858', '1946-47 Kansas City revival', 124, null, null, 'Manuscripts Found', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Manuscripts Found": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82859', '1946-47 Kansas City revival', 125, null, null, 'Where Is Harry Phelps?', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Where Is Harry Phelps?": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82860', '1946-47 Kansas City revival', 126, null, null, 'Harry Phelps Fell Out of Plane', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Harry Phelps Fell Out of Plane": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82861', '1946-47 Kansas City revival', 127, null, null, 'Ballou Was Nazi Spy', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Ballou Was Nazi Spy": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82862', '1946-47 Kansas City revival', 128, null, null, 'Harry Phelps Is Dead', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Harry Phelps Is Dead": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82863', '1946-47 Kansas City revival', 129, null, null, 'Ballou Killed', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Ballou Killed": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82864', '1946-47 Kansas City revival', 130, null, null, 'Talking with Monsoon Engine Executives', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Talking with Monsoon Engine Executives": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82865', '1946-47 Kansas City revival', 131, null, null, 'Lays Ground Rules Down for Rags', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Lays Ground Rules Down for Rags": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82866', '1946-47 Kansas City revival', 132, null, null, 'Engine Trouble', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Engine Trouble": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:82867', '1946-47 Kansas City revival', 133, null, null, 'Wings Votes Against Jimmie''s Second Chance', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1937-01-01": 2}, "title": {"Wings Votes Against Jimmie''s Second Chance": 2}}'::jsonb, '{}'::jsonb, 'agreed');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from air_adventures_of_jimmy_allen_re r join air_adventures_of_jimmy_allen_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'air-adventures-of-jimmy-allen' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join air_adventures_of_jimmy_allen_ep x on x.key = t.episode_key
            where s.slug = 'air-adventures-of-jimmy-allen' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists air_adventures_of_jimmy_allen_map;
create temp table air_adventures_of_jimmy_allen_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'air-adventures-of-jimmy-allen' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from air_adventures_of_jimmy_allen_ep x join air_adventures_of_jimmy_allen_map m on m.key = x.key cross join crv.show s
 where s.slug = 'air-adventures-of-jimmy-allen' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists air_adventures_of_jimmy_allen_np;
create temp table air_adventures_of_jimmy_allen_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into air_adventures_of_jimmy_allen_np values
  ('Robert Fiske', 'Robert', null, 'Fiske', null),
  ('Russell Comer', 'Russell', null, 'Comer', null),
  ('Jack Anthony', 'Jack', null, 'Anthony', null),
  ('Al Christy', 'Al', null, 'Christy', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the The Air Adventures of Jimmy Allen research log (V0126).'
  from air_adventures_of_jimmy_allen_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists air_adventures_of_jimmy_allen_npid;
create temp table air_adventures_of_jimmy_allen_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from air_adventures_of_jimmy_allen_np n;
drop table if exists air_adventures_of_jimmy_allen_cr;
create temp table air_adventures_of_jimmy_allen_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into air_adventures_of_jimmy_allen_cr values
  ('goldindex:48282', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48276', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48479', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48481', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48488', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48279', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48285', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48477', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48480', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48289', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48278', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48284', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48482', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48280', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48283', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48286', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48483', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48485', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48487', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:150', 3158, 'author', 1, '{}'::text[]),
  ('goldindex:150', 3158, 'writer', 2, '{}'::text[]),
  ('goldindex:150', 13756, 'author', 3, '{}'::text[]),
  ('goldindex:150', 13756, 'writer', 4, '{}'::text[]),
  ('goldindex:48277', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48287', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48288', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48484', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:17696', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:17699', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48486', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:17697', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48475', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:17698', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48476', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48478', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]),
  ('goldindex:48281', (select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 1, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from air_adventures_of_jimmy_allen_cr c join air_adventures_of_jimmy_allen_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists air_adventures_of_jimmy_allen_ch;
create temp table air_adventures_of_jimmy_allen_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from air_adventures_of_jimmy_allen_cr c join air_adventures_of_jimmy_allen_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from air_adventures_of_jimmy_allen_ch x cross join crv.show s where s.slug = 'air-adventures-of-jimmy-allen'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'air-adventures-of-jimmy-allen' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from air_adventures_of_jimmy_allen_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from air_adventures_of_jimmy_allen_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists air_adventures_of_jimmy_allen_sc;
create temp table air_adventures_of_jimmy_allen_sc (person_id bigint, role text, notes text) on commit drop;
insert into air_adventures_of_jimmy_allen_sc values
  ((select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Robert Fiske'), 'actor', 'In 32 logged episodes (1933–1936)'),
  (3158, 'author', 'In 1 logged episode (1946)'),
  (3158, 'writer', 'In 1 logged episode (1946)'),
  (13756, 'author', 'In 1 logged episode (1946)'),
  (13756, 'writer', 'In 1 logged episode (1946)'),
  ((select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Russell Comer'), 'producer', null),
  (3345, 'announcer', null),
  (4710, 'actor', 'As Jimmie Allen'),
  (4710, 'director', null),
  ((select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Jack Anthony'), 'actor', 'As Jimmie Allen'),
  (14157, 'actor', 'As Speed Robertson'),
  ((select person_id from air_adventures_of_jimmy_allen_npid where full_name = 'Al Christy'), 'actor', 'As Flash Lewis');
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from air_adventures_of_jimmy_allen_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'air-adventures-of-jimmy-allen' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join air_adventures_of_jimmy_allen_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from air_adventures_of_jimmy_allen_ep x join air_adventures_of_jimmy_allen_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists air_adventures_of_jimmy_allen_rv;
create temp table air_adventures_of_jimmy_allen_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into air_adventures_of_jimmy_allen_rv values
  (null, 'release year', 'Chapters numbered 1001 and up: RadioGOLDINdex synopses place them after the war (P-38s, jet planes; #1001 an audition ''used in an attempt to re-syndicate the program after the war ... by Russell C. Comer Radio Productions''; #1040 ''In the 1936 version of this story...'') and Wikipedia dates the Kansas City revival 1946-47 (first broadcast 1946-10-14 on KFH Wichita, cancelled end of 1947); Haendiges, the archive.org set and the otrdownloads file names say 1937. Which?', '1946-47 revival (scout''s default); Haendiges''s 1937 not loaded; #1001-1004 release year 1946, #1039-1130 year unknown', '1946-47 revival (RadioGOLDINdex synopses, Wikipedia); 1937 (Haendiges, archive.org, otrdownloads)'),
  (null, 'release year', '#11, 12, 15 and 16 (RadioGOLDINdex 17696-17699, ''the dialogue sounds dated''; no year in any source) were given release year 1933, inferred from their chapter numbers and the 1933-02-23 first broadcast (Wikipedia), so they sort before #417. Right?', '1933 (year precision), numbered 1-4', '1933 (inferred); year unknown (they would then number after the revival)'),
  (null, 'numbering', 'The chapter numbers are transcription numbers (11-500 for the 1930s, 1001-1130 for the revival, with gaps). The loader numbers episodes 1..137 in that order; the transcription numbers stay in the research log and sources. Keep the transcription numbers as the episode numbers instead?', 'ordered by transcription number within each run; numbered 1..N', '1..N in transcription order (loaded); the transcription numbers themselves'),
  ('goldindex:61162', 'possible duplicate', 'RadioGOLDINdex has two recordings of #1089: cat. 61162 (an audition/sales presentation using the program) and cat. 82918 (the program alone, incomplete). One episode?', 'one episode (82918 merged into 61162); title ''Speed Discovers Bomb'' (Haendiges ''Dsicovers'' corrected)', 'one episode; two entries'),
  (null, 'unplaced recording', 'Files numbered 486 and 487 (otrdownloads, archive.org) are not in RadioGOLDINdex; otrdownloads attaches the synopses of #482/#483 to them. Haendiges lists 487 (''Dick Butterfield Is Ship''s Cook'') but not 486. Are they real chapters? Note: archive.org''s 0486 file is 999.3 s with its own md5 (0482 is 839.7 s, 0483 881.5 s), so it is not a copy of #482 and is probably a real chapter.', '487 kept (Haendiges title, survives); 486 left out (otrdownloads:p2-03 excluded) until the file is heard - it may be a mislabelled copy of #482', '486 a real chapter (load between 484 and 487); 486 a copy of #482; 487 a copy of #483'),
  ('goldindex:150', 'kind', '#1001 (RadioGOLDINdex 150) is an ''audition program and sales presentation'' that ''might be episode one'', like the #1089 sales presentation that wraps a regular chapter. Loaded as chapter #1001 (an episode), not as an unnumbered audition. Right?', 'episode, release year 1946, numbered', 'episode #1001; audition (unnumbered)'),
  (null, 'possible duplicate person', 'Creators/writers: RadioGOLDINdex ''Bob Burt'' and Wikipedia ''Robert M. Burtt'' were mapped to Robert Burtt (3158, Captain Midnight); RadioGOLDINdex ''Bill Moore'' and Wikipedia ''Wilfred G. Moore'' to Bill Moore (13756), as in the Sky King plan (Dunning p.33: ''Bob Burtt and Bill Moore''). RadioGOLDINdex ''Robert Fiske'' (32 1930s chapters, no role) is a new person, not Robert Fisher (14122, Baby Snooks). Right?', 'mapped as listed, no aliases; Robert Fiske new (actor)', 'as loaded; Wilfred G. Moore as the record''s name with Bill Moore as alias; Fiske = someone on file'),
  (null, 'uncertain credit', 'Who played Jimmie in the 1930s? RadioGOLDINdex: John Frank and Murray McLean each ''possible lead actor for all shows'' (#1001 note: ''The lead was played by a real pilot named Murray McLean ... Other sources have the lead played by John Frank''); Wikipedia implies John Frank (McLean stood in for personal appearances) and names John Frank director of the revival; Dunning p.33 (already loaded) credits John Frank as Jimmie Allen. John Gibson is on 12 RadioGOLDINdex records, every one marked ''(?)'' (once ''as Flash, the mechanic'').', 'John Frank (4710) credited at show level only (actor as Jimmie Allen from Dunning p.33, already on file; director from Wikipedia); RadioGOLDINdex 150''s ''possible lead actor'' tags (John Frank, Murray McLean) not loaded on the 1946 revival episode; John Gibson (966) not credited', 'credit McLean and/or Gibson; drop John Frank''s actor credit; John Frank 4710 is a different man');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: The Air Adventures of Jimmy Allen', v.category, null, v.taken, v.options, v.question
  from air_adventures_of_jimmy_allen_rv v cross join crv.show s left join air_adventures_of_jimmy_allen_map m on m.key = v.key
 where s.slug = 'air-adventures-of-jimmy-allen'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: The Air Adventures of Jimmy Allen');
do $$ declare missing int; begin
  select count(*) into missing from air_adventures_of_jimmy_allen_ep x where not exists (select 1 from air_adventures_of_jimmy_allen_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0126: % episodes did not load', missing; end if;
  select count(*) into missing from air_adventures_of_jimmy_allen_cr c join air_adventures_of_jimmy_allen_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0126: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'air-adventures-of-jimmy-allen', 'V0126 episode log loaded');

commit;
