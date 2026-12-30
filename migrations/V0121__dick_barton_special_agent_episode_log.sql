-- V0121: Dick Barton – Special Agent episode log, cast and crew (from crv.research)
--
-- 49 episodes (48 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- archive-org, haendiges, otrr, walter, wikipedia.
-- 0 rows left out, 0 merged (crv.research shows/dick-barton-special-agent/load.json gives each reason).
-- 0 episode credits, 13 new people, 11 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. No source lists the 711 BBC episodes of 1946-51 one by one, so the log is
--   one entry per serial: Wikipedia's 39-row story table (citing Chapman 2006), each serial dated by its first
--   broadcast, numbered in broadcast order; the 27/12/49 special 'The Night of the Twenty-Seventh' is loaded as an
--   unnumbered special. The one contested fact (serial 1 title, Wikipedia against OTRR, a 2-2 tie between separate
--   families of equal weight) takes the more complete form, 'Dick Barton and the Secret Weapon', in line with
--   Wikipedia's other serial titles; 'The Secret Weapon' is kept as an alternate title (it is the name OTRR and
--   Wikipedia's remake paragraph use). The 1972 BBC remake (10 weekday episodes, Haendiges dates, surviving in
--   archive.org and Walter's files) is loaded as its own episodes, titled with the serial it re-made and linked to
--   it as a remake. Australian re-recordings are out of scope; the four Australian cast credits already in crv are
--   left untouched and are on the review list. Every contested fact and uncertain person is on the review list.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'dick-barton-special-agent' and is_active) then raise exception 'V0121: show dick-barton-special-agent not found'; end if; end $$;

drop table if exists dick_barton_special_agent_src;
create temp table dick_barton_special_agent_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into dick_barton_special_agent_src values
  ('archive-org', 'Internet Archive (archive.org) collector uploads: Dick Barton – Special Agent', 4, 'https://archive.org/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): Dick Barton – Special Agent', 4, 'https://www.otrsite.com/logs/'),
  ('otrr', 'Old Time Radio Researchers (OTRR) logs and certified sets: Dick Barton – Special Agent', 4, 'https://www.otrr.org/'),
  ('walter', 'Walter''s collection (D:\OTR): Dick Barton – Special Agent', 3, null),
  ('wikipedia', 'Wikipedia: Dick Barton – Special Agent', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/dick-barton-special-agent).'
  from dick_barton_special_agent_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists dick_barton_special_agent_ep;
create temp table dick_barton_special_agent_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into dick_barton_special_agent_ep values
  ('otrr:otrr-1', 1, 'Dick Barton and the Secret Weapon', date '1946-10-07', 'day', 1, null, false, date '1946-10-07', 'BBC Light Programme', 'Serial (Wikipedia story 1): BBC daily episodes 1-20, 20 episodes, 07/10/46 - 01/11/46. Logged as one entry per serial; the episodes are not listed individually in any source.', 'contested', 'otrr:otrr-1 wikipedia:story-1'),
  ('wikipedia:story-2', 2, 'Dick Barton and the Paris Adventure', date '1946-11-04', 'day', 1, null, false, date '1946-11-04', 'BBC Light Programme', 'Serial (Wikipedia story 2): BBC daily episodes 21-40, 20 episodes, 04/11/46 - 29/11/46. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-2'),
  ('wikipedia:story-3', 3, 'Dick Barton and the Cabatolin Diamonds', date '1946-12-02', 'day', 1, null, false, date '1946-12-02', 'BBC Light Programme', 'Serial (Wikipedia story 3): BBC daily episodes 41-60, 20 episodes, 02/12/46 - 27/12/46. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-3'),
  ('wikipedia:story-4', 4, 'Dick Barton in South America', date '1946-12-30', 'day', 1, null, false, date '1946-12-30', 'BBC Light Programme', 'Serial (Wikipedia story 4): BBC daily episodes 61-80, 20 episodes, 30/12/46 - 24/01/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-4'),
  ('wikipedia:story-5', 5, 'Dick Barton and the Smugglers', date '1947-01-27', 'day', 1, null, false, date '1947-01-27', 'BBC Light Programme', 'Serial (Wikipedia story 5): BBC daily episodes 81-100, 20 episodes, 27/01/47 - 21/02/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-5'),
  ('wikipedia:story-6', 6, 'Dick Barton and the Smash and Grab Raiders', date '1947-02-24', 'day', 1, null, false, date '1947-02-24', 'BBC Light Programme', 'Serial (Wikipedia story 6): BBC daily episodes 101-120, 20 episodes, 24/02/47 - 21/03/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-6'),
  ('wikipedia:story-7', 7, 'Dick Barton and the Tibetan Adventure', date '1947-03-24', 'day', 1, null, false, date '1947-03-24', 'BBC Light Programme', 'Serial (Wikipedia story 7): BBC daily episodes 121-140, 20 episodes, 24/03/47 - 18/04/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-7'),
  ('wikipedia:story-8', 8, 'Dick Barton and the Canadian Adventure', date '1947-04-19', 'day', 1, null, false, date '1947-04-19', 'BBC Light Programme', 'Serial (Wikipedia story 8): BBC daily episodes 141-158, 18 episodes, 19/04/47 - 09/05/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-8'),
  ('wikipedia:story-9', 9, 'Dick Barton and the Affair of the Black Panther', date '1947-05-10', 'day', 1, null, false, date '1947-05-10', 'BBC Light Programme', 'Serial (Wikipedia story 9): BBC daily episodes 159-177, 19 episodes, 10/05/47 - 31/05/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-9'),
  ('wikipedia:story-10', 10, 'Dick Barton and the Vulture', date '1947-09-29', 'day', 1, null, false, date '1947-09-29', 'BBC Light Programme', 'Serial (Wikipedia story 10): BBC daily episodes 178-197, 20 episodes, 29/09/47 - 24/10/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-10'),
  ('wikipedia:story-11', 11, 'Dick Barton and the Production Report', date '1947-10-27', 'day', 1, null, false, date '1947-10-27', 'BBC Light Programme', 'Serial (Wikipedia story 11): BBC daily episodes 198-217, 20 episodes, 27/10/47 - 21/11/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-11'),
  ('wikipedia:story-12', 12, 'Dick Barton and the Bonazio Gang', date '1947-11-24', 'day', 1, null, false, date '1947-11-24', 'BBC Light Programme', 'Serial (Wikipedia story 12): BBC daily episodes 218-237, 20 episodes, 24/11/47 - 19/12/47. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-12'),
  ('wikipedia:story-13', 13, 'Dick Barton and the Li-Chang Adventure', date '1947-12-22', 'day', 1, null, false, date '1947-12-22', 'BBC Light Programme', 'Serial (Wikipedia story 13): BBC daily episodes 238-260, 23 episodes, 22/12/47 - 23/01/48. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-13'),
  ('wikipedia:story-14', 14, 'Dick Barton and the Case of Conrad Ruda', date '1948-01-26', 'day', 1, null, false, date '1948-01-26', 'BBC Light Programme', 'Serial (Wikipedia story 14): BBC daily episodes 261-280, 20 episodes, 26/01/48 - 20/02/48. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-14'),
  ('wikipedia:story-15', 15, 'Dick Barton and the Jewel Thieves', date '1948-02-23', 'day', 1, null, false, date '1948-02-23', 'BBC Light Programme', 'Serial (Wikipedia story 15): BBC daily episodes 281-300, 20 episodes, 23/02/48 - 19/03/48. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-15'),
  ('wikipedia:story-16', 16, 'Dick Barton and the Firefly Adventure', date '1948-03-22', 'day', 1, null, false, date '1948-03-22', 'BBC Light Programme', 'Serial (Wikipedia story 16): BBC daily episodes 301-310, 10 episodes, 22/03/48 - 02/04/48. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-16'),
  ('wikipedia:story-17', 17, 'Dick Barton and the J.B. Case', date '1948-09-20', 'day', 1, null, false, date '1948-09-20', 'BBC Light Programme', 'Serial (Wikipedia story 17): BBC daily episodes 311-330, 20 episodes, 20/09/48 - 15/10/48. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-17'),
  ('wikipedia:story-18', 18, null, date '1948-10-18', 'day', 1, null, false, date '1948-10-18', 'BBC Light Programme', 'Serial (Wikipedia story 18): BBC daily episodes 331-350, 20 episodes, 18/10/48 - 12/11/48. Logged as one entry per serial; the episodes are not listed individually in any source. Title not known (Wikipedia: "Untitled Serial").', 'single-source', 'wikipedia:story-18'),
  ('wikipedia:story-19', 19, 'Dick Barton and the Secret Formula', date '1948-11-15', 'day', 1, null, false, date '1948-11-15', 'BBC Light Programme', 'Serial (Wikipedia story 19): BBC daily episodes 351-370, 20 episodes, 15/11/48 - 10/12/48. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-19'),
  ('wikipedia:story-20', 20, 'Dick Barton and the Voice', date '1948-12-13', 'day', 1, null, false, date '1948-12-13', 'BBC Light Programme', 'Serial (Wikipedia story 20): BBC daily episodes 371-389, 19 episodes, 13/12/48 - 07/01/49. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-20'),
  ('wikipedia:story-21', 21, 'Dick Barton and Jordan''s Folly', date '1949-01-10', 'day', 1, null, false, date '1949-01-10', 'BBC Light Programme', 'Serial (Wikipedia story 21): BBC daily episodes 390-409, 20 episodes, 10/01/49 - 04/02/49. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-21'),
  ('wikipedia:story-22', 22, null, date '1949-02-07', 'day', 1, null, false, date '1949-02-07', 'BBC Light Programme', 'Serial (Wikipedia story 22): BBC daily episodes 410-429, 20 episodes, 07/02/49 - 04/03/49. Logged as one entry per serial; the episodes are not listed individually in any source. Title not known (Wikipedia: "Untitled Serial").', 'single-source', 'wikipedia:story-22'),
  ('wikipedia:story-23', 23, 'Dick Barton and the Betts Plan', date '1949-03-07', 'day', 1, null, false, date '1949-03-07', 'BBC Light Programme', 'Serial (Wikipedia story 23): BBC daily episodes 430-444, 15 episodes, 07/03/49 - 25/03/49. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-23'),
  ('wikipedia:story-24', 24, 'Dick Barton and the Vallonian Adventure', date '1949-09-26', 'day', 1, null, false, date '1949-09-26', 'BBC Light Programme', 'Serial (Wikipedia story 24): BBC daily episodes 445-464, 20 episodes, 26/09/49 - 21/10/49. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-24'),
  ('wikipedia:story-25', 25, 'Dick Barton and the Colonel''s Caveman', date '1949-10-24', 'day', 1, null, false, date '1949-10-24', 'BBC Light Programme', 'Serial (Wikipedia story 25): BBC daily episodes 465-484, 20 episodes, 24/10/49 - 18/11/49. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-25'),
  ('wikipedia:story-26', 26, 'Dick Barton and the Black Rock', date '1949-11-21', 'day', 1, null, false, date '1949-11-21', 'BBC Light Programme', 'Serial (Wikipedia story 26): BBC daily episodes 485-504, 20 episodes, 21/11/49 - 16/12/49. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-26'),
  ('wikipedia:story-27', 27, 'Dick Barton and the House of Windows', date '1949-12-19', 'day', 1, null, false, date '1949-12-19', 'BBC Light Programme', 'Serial (Wikipedia story 27): BBC daily episodes 505-522, 18 episodes, 19/12/49 - 13/01/50. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-27'),
  ('wikipedia:story-28', null, 'The Night of the Twenty-Seventh', date '1949-12-27', 'day', 3, null, false, date '1949-12-27', 'BBC Light Programme', 'One-off special inside the run of serial 27, broadcast 27/12/49 (Wikipedia story table, its story 28).', 'single-source', 'wikipedia:story-28'),
  ('wikipedia:story-29', 28, null, date '1950-01-16', 'day', 1, null, false, date '1950-01-16', 'BBC Light Programme', 'Serial (Wikipedia story 29): BBC daily episodes 523-542, 20 episodes, 16/01/50 - 10/02/50. Logged as one entry per serial; the episodes are not listed individually in any source. Title not known (Wikipedia: "Untitled Serial").', 'single-source', 'wikipedia:story-29'),
  ('wikipedia:story-30', 29, null, date '1950-02-13', 'day', 1, null, false, date '1950-02-13', 'BBC Light Programme', 'Serial (Wikipedia story 30): BBC daily episodes 543-557, 15 episodes, 13/02/50 - 03/03/50. Logged as one entry per serial; the episodes are not listed individually in any source. Title not known (Wikipedia: "Untitled Serial").', 'single-source', 'wikipedia:story-30'),
  ('wikipedia:story-31', 30, 'Dick Barton and the Big Fight Racket', date '1950-03-06', 'day', 1, null, false, date '1950-03-06', 'BBC Light Programme', 'Serial (Wikipedia story 31): BBC daily episodes 558-572, 15 episodes, 06/03/50 - 24/03/50. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-31'),
  ('wikipedia:story-32', 31, 'Dick Barton and the Lucky Gordan Affair', date '1950-03-27', 'day', 1, null, false, date '1950-03-27', 'BBC Light Programme', 'Serial (Wikipedia story 32): BBC daily episodes 573-585, 13 episodes, 27/03/50 - 14/04/50. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-32'),
  ('wikipedia:story-33', 32, 'Dick Barton and the S.S. Golden Main Story', date '1950-10-02', 'day', 1, null, false, date '1950-10-02', 'BBC Light Programme', 'Serial (Wikipedia story 33): BBC daily episodes 586-605, 20 episodes, 02/10/50 - 27/10/50. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-33'),
  ('wikipedia:story-34', 33, null, date '1950-10-30', 'day', 1, null, false, date '1950-10-30', 'BBC Light Programme', 'Serial (Wikipedia story 34): BBC daily episodes 606-625, 20 episodes, 30/10/50 - 24/11/50. Logged as one entry per serial; the episodes are not listed individually in any source. Title not known (Wikipedia: "Untitled Serial").', 'single-source', 'wikipedia:story-34'),
  ('wikipedia:story-35', 34, 'Dick Barton and the Bridge', date '1950-11-27', 'day', 1, null, false, date '1950-11-27', 'BBC Light Programme', 'Serial (Wikipedia story 35): BBC daily episodes 626-645, 20 episodes, 27/11/50 - 22/12/50. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-35'),
  ('wikipedia:story-36', 35, null, date '1950-12-27', 'day', 1, null, false, date '1950-12-27', 'BBC Light Programme', 'Serial (Wikipedia story 36): BBC daily episodes 646-663, 18 episodes, 27/12/50 - 19/01/51. Logged as one entry per serial; the episodes are not listed individually in any source. Title not known (Wikipedia: "Untitled Serial").', 'single-source', 'wikipedia:story-36'),
  ('wikipedia:story-37', 36, null, date '1951-01-22', 'day', 1, null, false, date '1951-01-22', 'BBC Light Programme', 'Serial (Wikipedia story 37): BBC daily episodes 664-678, 15 episodes, 22/01/51 - 09/02/51. Logged as one entry per serial; the episodes are not listed individually in any source. Title not known (Wikipedia: "Untitled Serial").', 'single-source', 'wikipedia:story-37'),
  ('wikipedia:story-38', 37, 'Dick Barton and the Green Triangle Gang', date '1951-02-12', 'day', 1, null, false, date '1951-02-12', 'BBC Light Programme', 'Serial (Wikipedia story 38): BBC daily episodes 679-698, 20 episodes, 12/02/51 - 09/03/51. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-38'),
  ('wikipedia:story-39', 38, 'Dick Barton and the Trail of the Rocket', date '1951-03-12', 'day', 1, null, false, date '1951-03-12', 'BBC Light Programme', 'Serial (Wikipedia story 39): BBC daily episodes 699-711, 13 episodes, 12/03/51 - 30/03/51. Logged as one entry per serial; the episodes are not listed individually in any source.', 'single-source', 'wikipedia:story-39'),
  ('haendiges:h1', 39, 'Dick Barton and the Secret Weapon', date '1972-11-06', 'day', 1, true, false, date '1972-11-06', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 1 of 10.', 'agreed', 'haendiges:h1 archive-org:ia-1 walter:walter-1'),
  ('haendiges:h2', 40, 'Dick Barton and the Secret Weapon', date '1972-11-07', 'day', 1, true, false, date '1972-11-07', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 2 of 10.', 'agreed', 'haendiges:h2 archive-org:ia-2 walter:walter-2'),
  ('haendiges:h3', 41, 'Dick Barton and the Secret Weapon', date '1972-11-08', 'day', 1, true, false, date '1972-11-08', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 3 of 10.', 'agreed', 'haendiges:h3 archive-org:ia-3 walter:walter-3'),
  ('haendiges:h4', 42, 'Dick Barton and the Secret Weapon', date '1972-11-09', 'day', 1, true, false, date '1972-11-09', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 4 of 10.', 'agreed', 'haendiges:h4 archive-org:ia-4 walter:walter-4'),
  ('haendiges:h5', 43, 'Dick Barton and the Secret Weapon', date '1972-11-10', 'day', 1, true, false, date '1972-11-10', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 5 of 10.', 'agreed', 'haendiges:h5 archive-org:ia-5 walter:walter-5'),
  ('haendiges:h6', 44, 'Dick Barton and the Secret Weapon', date '1972-11-13', 'day', 1, true, false, date '1972-11-13', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 6 of 10.', 'agreed', 'haendiges:h6 archive-org:ia-6 walter:walter-6'),
  ('haendiges:h7', 45, 'Dick Barton and the Secret Weapon', date '1972-11-14', 'day', 1, true, false, date '1972-11-14', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 7 of 10.', 'agreed', 'haendiges:h7 archive-org:ia-7 walter:walter-7'),
  ('haendiges:h8', 46, 'Dick Barton and the Secret Weapon', date '1972-11-15', 'day', 1, true, false, date '1972-11-15', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 8 of 10.', 'agreed', 'haendiges:h8 archive-org:ia-8 walter:walter-8'),
  ('haendiges:h9', 47, 'Dick Barton and the Secret Weapon', date '1972-11-16', 'day', 1, true, false, date '1972-11-16', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 9 of 10.', 'agreed', 'haendiges:h9 archive-org:ia-9 walter:walter-9'),
  ('haendiges:h10', 48, 'Dick Barton and the Secret Weapon', date '1972-11-17', 'day', 1, true, false, date '1972-11-17', '1972 BBC remake', '1972 abridged re-recording of the first serial for the BBC Golden Jubilee, episode 10 of 10.', 'agreed', 'haendiges:h10 archive-org:ia-10 walter:walter-10');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "BBC Light Programme", "from": "1946-10-07", "to": "1951-03-30", "notes": "Wikipedia: 15-minute episodes at 6.45 (later 6.15) each weekday evening; Saturday omnibus repeats from 1947-01-11 (repeats are airings, not episodes). 711 episodes in 39 serials plus one special (27/12/49). Replaced by The Archers from Easter 1951."}, {"label": "1972 BBC remake", "from": "1972-11-06", "to": "1972-11-17", "notes": "Wikipedia: for the BBC''s Golden Jubilee, a new abridged 10-episode version of the first serial, The Secret Weapon, re-recorded in November 1972 with much of the original cast (Noel Johnson, John Mann, William Fox, Alex McCrindle, Margaret Robertson). A re-production: its own episodes. Haendiges: 10 x 15 minutes, weekdays 1972-11-06 to 1972-11-17 (BBC Production). Released on BBC cassette and CD (1989, 2001, 2009)."}]',
       'shows/dick-barton-special-agent/dossier.md', 5, 'BBC Light Programme daily serial, 15 minutes, Monday-Friday 6.45 pm (later 6.15), 711 episodes in 39 serials plus one special (Wikipedia, citing Chapman 2006). The log is at serial level: no source lists the 711 episodes one by one or dates them individually. Saturday omnibus editions from 1947-01-11 are repeats (airings). Survival: OTRR (Steve Daly) says only three original episodes exist in the BBC archives. Out of scope here: the Australian re-recordings of the BBC scripts (Douglas Kelly as Barton, 1949-; 338 episodes found at the NFSA in 2011 and released on BBC CDs), the 1997-98 Radio 4 sequel ''Richard Barton: General Practitioner!'', the 2013 live recording of ''The Trail of the Rocket'' (Tim Bentinck), the Hammer films (1948-50), the 1979 Southern TV series and the stage musicals. RadioGOLDINdex has no Dick Barton records; Dunning has no entry (British show).'
  from crv.show s where s.slug = 'dick-barton-special-agent' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'dick-barton-special-agent' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists dick_barton_special_agent_re;
create temp table dick_barton_special_agent_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into dick_barton_special_agent_re values
  ('otrr:otrr-1', 'BBC Light Programme', 1, date '1946-10-07', 'day', 'Dick Barton and the Secret Weapon', null, '{"status": "contested"}'::jsonb, '{"air_date": {"1946-10-07": 4}, "title": {"The Secret Weapon": 2, "Dick Barton and the Secret Weapon": 2}}'::jsonb, '{"title": {"Dick Barton and the Secret Weapon": ["wikipedia"]}}'::jsonb, 'contested'),
  ('wikipedia:story-2', 'BBC Light Programme', 2, date '1946-11-04', 'day', 'Dick Barton and the Paris Adventure', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1946-11-04": 2}, "title": {"Dick Barton and the Paris Adventure": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-3', 'BBC Light Programme', 3, date '1946-12-02', 'day', 'Dick Barton and the Cabatolin Diamonds', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1946-12-02": 2}, "title": {"Dick Barton and the Cabatolin Diamonds": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-4', 'BBC Light Programme', 4, date '1946-12-30', 'day', 'Dick Barton in South America', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1946-12-30": 2}, "title": {"Dick Barton in South America": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-5', 'BBC Light Programme', 5, date '1947-01-27', 'day', 'Dick Barton and the Smugglers', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-01-27": 2}, "title": {"Dick Barton and the Smugglers": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-6', 'BBC Light Programme', 6, date '1947-02-24', 'day', 'Dick Barton and the Smash and Grab Raiders', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-02-24": 2}, "title": {"Dick Barton and the Smash and Grab Raiders": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-7', 'BBC Light Programme', 7, date '1947-03-24', 'day', 'Dick Barton and the Tibetan Adventure', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-03-24": 2}, "title": {"Dick Barton and the Tibetan Adventure": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-8', 'BBC Light Programme', 8, date '1947-04-19', 'day', 'Dick Barton and the Canadian Adventure', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-04-19": 2}, "title": {"Dick Barton and the Canadian Adventure": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-9', 'BBC Light Programme', 9, date '1947-05-10', 'day', 'Dick Barton and the Affair of the Black Panther', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-05-10": 2}, "title": {"Dick Barton and the Affair of the Black Panther": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-10', 'BBC Light Programme', 10, date '1947-09-29', 'day', 'Dick Barton and the Vulture', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-09-29": 2}, "title": {"Dick Barton and the Vulture": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-11', 'BBC Light Programme', 11, date '1947-10-27', 'day', 'Dick Barton and the Production Report', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-10-27": 2}, "title": {"Dick Barton and the Production Report": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-12', 'BBC Light Programme', 12, date '1947-11-24', 'day', 'Dick Barton and the Bonazio Gang', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-11-24": 2}, "title": {"Dick Barton and the Bonazio Gang": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-13', 'BBC Light Programme', 13, date '1947-12-22', 'day', 'Dick Barton and the Li-Chang Adventure', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1947-12-22": 2}, "title": {"Dick Barton and the Li-Chang Adventure": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-14', 'BBC Light Programme', 14, date '1948-01-26', 'day', 'Dick Barton and the Case of Conrad Ruda', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1948-01-26": 2}, "title": {"Dick Barton and the Case of Conrad Ruda": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-15', 'BBC Light Programme', 15, date '1948-02-23', 'day', 'Dick Barton and the Jewel Thieves', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1948-02-23": 2}, "title": {"Dick Barton and the Jewel Thieves": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-16', 'BBC Light Programme', 16, date '1948-03-22', 'day', 'Dick Barton and the Firefly Adventure', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1948-03-22": 2}, "title": {"Dick Barton and the Firefly Adventure": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-17', 'BBC Light Programme', 17, date '1948-09-20', 'day', 'Dick Barton and the J.B. Case', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1948-09-20": 2}, "title": {"Dick Barton and the J.B. Case": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-18', 'BBC Light Programme', 18, date '1948-10-18', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1948-10-18": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-19', 'BBC Light Programme', 19, date '1948-11-15', 'day', 'Dick Barton and the Secret Formula', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1948-11-15": 2}, "title": {"Dick Barton and the Secret Formula": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-20', 'BBC Light Programme', 20, date '1948-12-13', 'day', 'Dick Barton and the Voice', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1948-12-13": 2}, "title": {"Dick Barton and the Voice": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-21', 'BBC Light Programme', 21, date '1949-01-10', 'day', 'Dick Barton and Jordan''s Folly', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-01-10": 2}, "title": {"Dick Barton and Jordan''s Folly": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-22', 'BBC Light Programme', 22, date '1949-02-07', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-02-07": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-23', 'BBC Light Programme', 23, date '1949-03-07', 'day', 'Dick Barton and the Betts Plan', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-03-07": 2}, "title": {"Dick Barton and the Betts Plan": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-24', 'BBC Light Programme', 24, date '1949-09-26', 'day', 'Dick Barton and the Vallonian Adventure', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-09-26": 2}, "title": {"Dick Barton and the Vallonian Adventure": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-25', 'BBC Light Programme', 25, date '1949-10-24', 'day', 'Dick Barton and the Colonel''s Caveman', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-10-24": 2}, "title": {"Dick Barton and the Colonel''s Caveman": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-26', 'BBC Light Programme', 26, date '1949-11-21', 'day', 'Dick Barton and the Black Rock', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-11-21": 2}, "title": {"Dick Barton and the Black Rock": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-27', 'BBC Light Programme', 27, date '1949-12-19', 'day', 'Dick Barton and the House of Windows', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-12-19": 2}, "title": {"Dick Barton and the House of Windows": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-28', 'BBC Light Programme', 28, date '1949-12-27', 'day', 'The Night of the Twenty-Seventh', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1949-12-27": 2}, "title": {"The Night of the Twenty-Seventh": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-29', 'BBC Light Programme', 29, date '1950-01-16', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-01-16": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-30', 'BBC Light Programme', 30, date '1950-02-13', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-02-13": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-31', 'BBC Light Programme', 31, date '1950-03-06', 'day', 'Dick Barton and the Big Fight Racket', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-03-06": 2}, "title": {"Dick Barton and the Big Fight Racket": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-32', 'BBC Light Programme', 32, date '1950-03-27', 'day', 'Dick Barton and the Lucky Gordan Affair', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-03-27": 2}, "title": {"Dick Barton and the Lucky Gordan Affair": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-33', 'BBC Light Programme', 33, date '1950-10-02', 'day', 'Dick Barton and the S.S. Golden Main Story', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-10-02": 2}, "title": {"Dick Barton and the S.S. Golden Main Story": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-34', 'BBC Light Programme', 34, date '1950-10-30', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-10-30": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-35', 'BBC Light Programme', 35, date '1950-11-27', 'day', 'Dick Barton and the Bridge', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-11-27": 2}, "title": {"Dick Barton and the Bridge": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-36', 'BBC Light Programme', 36, date '1950-12-27', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-12-27": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-37', 'BBC Light Programme', 37, date '1951-01-22', 'day', null, null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1951-01-22": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-38', 'BBC Light Programme', 38, date '1951-02-12', 'day', 'Dick Barton and the Green Triangle Gang', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1951-02-12": 2}, "title": {"Dick Barton and the Green Triangle Gang": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('wikipedia:story-39', 'BBC Light Programme', 39, date '1951-03-12', 'day', 'Dick Barton and the Trail of the Rocket', null, '{"status": "single-source"}'::jsonb, '{"air_date": {"1951-03-12": 2}, "title": {"Dick Barton and the Trail of the Rocket": 2}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('haendiges:h1', '1972 BBC remake', 40, date '1972-11-06', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-06": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h2', '1972 BBC remake', 41, date '1972-11-07', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-07": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h3', '1972 BBC remake', 42, date '1972-11-08', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-08": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h4', '1972 BBC remake', 43, date '1972-11-09', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-09": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h5', '1972 BBC remake', 44, date '1972-11-10', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-10": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h6', '1972 BBC remake', 45, date '1972-11-13', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-13": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h7', '1972 BBC remake', 46, date '1972-11-14', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-14": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h8', '1972 BBC remake', 47, date '1972-11-15', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-15": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h9', '1972 BBC remake', 48, date '1972-11-16', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-16": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('haendiges:h10', '1972 BBC remake', 49, date '1972-11-17', 'day', 'Dick Barton and the Secret Weapon', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1972-11-17": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from dick_barton_special_agent_re r join dick_barton_special_agent_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'dick-barton-special-agent' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join dick_barton_special_agent_ep x on x.key = t.episode_key
            where s.slug = 'dick-barton-special-agent' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists dick_barton_special_agent_map;
create temp table dick_barton_special_agent_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'dick-barton-special-agent' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from dick_barton_special_agent_ep x join dick_barton_special_agent_map m on m.key = x.key cross join crv.show s
 where s.slug = 'dick-barton-special-agent' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists dick_barton_special_agent_alt;
create temp table dick_barton_special_agent_alt (key text, title text) on commit drop;
insert into dick_barton_special_agent_alt values
  ('otrr:otrr-1', 'The Secret Weapon');
insert into crv.episode_title (episode_id, title, title_type_id, notes)
select m.episode_id, a.title, 1, 'Title used by another source (research vote).' from dick_barton_special_agent_alt a join dick_barton_special_agent_map m on m.key = a.key
 where not exists (select 1 from crv.episode_title t where t.episode_id = m.episode_id and lower(t.title) = lower(a.title))
   and not exists (select 1 from crv.episode e where e.episode_id = m.episode_id and lower(e.title) = lower(a.title));
drop table if exists dick_barton_special_agent_rem;
create temp table dick_barton_special_agent_rem (key text, orig text) on commit drop;
insert into dick_barton_special_agent_rem values
  ('haendiges:h1', 'otrr:otrr-1'),
  ('haendiges:h2', 'otrr:otrr-1'),
  ('haendiges:h3', 'otrr:otrr-1'),
  ('haendiges:h4', 'otrr:otrr-1'),
  ('haendiges:h5', 'otrr:otrr-1'),
  ('haendiges:h6', 'otrr:otrr-1'),
  ('haendiges:h7', 'otrr:otrr-1'),
  ('haendiges:h8', 'otrr:otrr-1'),
  ('haendiges:h9', 'otrr:otrr-1'),
  ('haendiges:h10', 'otrr:otrr-1');
update crv.episode e set remake_of_episode_id = o.episode_id from dick_barton_special_agent_rem r join dick_barton_special_agent_map m on m.key = r.key join dick_barton_special_agent_map o on o.key = r.orig
 where e.episode_id = m.episode_id and e.remake_of_episode_id is null;
drop table if exists dick_barton_special_agent_arc;
create temp table dick_barton_special_agent_arc (arc_key text, arc_title text, key text, part smallint) on commit drop;
insert into dick_barton_special_agent_arc values
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h1', 1),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h2', 2),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h3', 3),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h4', 4),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h5', 5),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h6', 6),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h7', 7),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h8', 8),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h9', 9),
  ('research:dick-barton-special-agent:arc1', 'The Secret Weapon (1972 remake)', 'haendiges:h10', 10);
insert into crv.story_arc (show_id, title, parts_planned, notes)
select s.show_id, a.arc_title, max(a.part), a.arc_key from dick_barton_special_agent_arc a cross join crv.show s where s.slug = 'dick-barton-special-agent'
   and not exists (select 1 from crv.story_arc x where x.show_id = s.show_id and x.notes = a.arc_key and x.is_active)
 group by s.show_id, a.arc_title, a.arc_key;
update crv.episode e set arc_id = x.arc_id, arc_part = a.part
  from dick_barton_special_agent_arc a join dick_barton_special_agent_map m on m.key = a.key join crv.show s on s.slug = 'dick-barton-special-agent'
  join crv.story_arc x on x.show_id = s.show_id and x.notes = a.arc_key and x.is_active
 where e.episode_id = m.episode_id and e.arc_id is null;
drop table if exists dick_barton_special_agent_np;
create temp table dick_barton_special_agent_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into dick_barton_special_agent_np values
  ('Norman Collins', 'Norman', null, 'Collins', null),
  ('John McMillan', 'John', null, 'McMillan', null),
  ('Charles Williams', 'Charles', null, 'Williams', null),
  ('Basil Dawson', 'Basil', null, 'Dawson', null),
  ('James Raglan', 'James', null, 'Raglan', null),
  ('Arnold Diamond', 'Arnold', null, 'Diamond', null),
  ('Lorna Dermott', 'Lorna', null, 'Dermott', null),
  ('Ronnie Colley', 'Ronnie', null, 'Colley', null),
  ('Arthur Colley', 'Arthur', null, 'Colley', null),
  ('Bertie Chapman', 'Bertie', null, 'Chapman', null),
  ('David H. Godfrey', 'David', 'H', 'Godfrey', null),
  ('Frank Hauser', 'Frank', null, 'Hauser', null),
  ('Ayton Whitiker', 'Ayton', null, 'Whitiker', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the Dick Barton – Special Agent research log (V0121).'
  from dick_barton_special_agent_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists dick_barton_special_agent_npid;
create temp table dick_barton_special_agent_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from dick_barton_special_agent_np n;
drop table if exists dick_barton_special_agent_sc;
create temp table dick_barton_special_agent_sc (person_id bigint, role text, notes text) on commit drop;
insert into dick_barton_special_agent_sc values
  (15061, 'actor', 'As Dick Barton'),
  (15063, 'actor', 'As Dick Barton'),
  (15064, 'actor', 'As Dick Barton'),
  (15066, 'actor', 'As Snowey White, Snowy White'),
  (15065, 'actor', 'As Jock Anderson'),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Norman Collins'), 'author', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'John McMillan'), 'producer', null),
  (15076, 'producer', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Charles Williams'), 'music', null),
  (15074, 'writer', null),
  (15075, 'writer', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Basil Dawson'), 'writer', null),
  (15067, 'actor', 'As Inspector Burke'),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'James Raglan'), 'actor', 'As Inspector Burke'),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Arnold Diamond'), 'actor', 'As Inspector Burke'),
  (15068, 'actor', 'As Colonel Gardiner'),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Lorna Dermott'), 'actor', 'As Jean Hunter'),
  (15069, 'actor', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Ronnie Colley'), 'writer', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Arthur Colley'), 'writer', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Bertie Chapman'), 'writer', null),
  (15077, 'producer', null),
  (15077, 'director', null),
  (15076, 'director', null),
  (15078, 'producer', null),
  (15078, 'director', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'David H. Godfrey'), 'producer', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Frank Hauser'), 'producer', null),
  (15079, 'producer', null),
  (15022, 'producer', null),
  (14980, 'producer', null),
  ((select person_id from dick_barton_special_agent_npid where full_name = 'Ayton Whitiker'), 'producer', null);
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from dick_barton_special_agent_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'dick-barton-special-agent' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join dick_barton_special_agent_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from dick_barton_special_agent_ep x join dick_barton_special_agent_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists dick_barton_special_agent_rv;
create temp table dick_barton_special_agent_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into dick_barton_special_agent_rv values
  ('otrr:otrr-1', 'title differs', 'Serial 1 (1946-10-07): ''Dick Barton and the Secret Weapon'' (Wikipedia story table) or ''The Secret Weapon'' (OTRR)? Same title with words added.', 'Dick Barton and the Secret Weapon (more complete form, matches Wikipedia''s other serial titles); ''The Secret Weapon'' kept as alternate title', 'Dick Barton and the Secret Weapon (Wikipedia); The Secret Weapon (OTRR)'),
  (null, 'log unit', 'No source lists the 711 BBC episodes one by one; Wikipedia''s story table gives 39 serials plus one special with episode-number ranges and first/last dates. Loaded one entry per serial (numbered 1-38, the special unnumbered). Keep, or wait for an episode-level source (Radio Times / BBC Genome, which this machine could not fetch)?', 'serial-level log: 38 numbered serials + 1 special; each note gives its episode range and dates', 'serial-level log; wait for Radio Times / BBC Genome'),
  (null, 'other-country production', 'The Australian re-recordings of the BBC scripts (Douglas Kelly as Barton; 338 episodes found at the NFSA in 2011) are out of scope here. crv already credits Douglas Kelly (15070), William Lloyd (15071), Patricia Kenedy (15072) and Moira Carleton (15073) on this show. Switch those credits off, make the Australian version its own show, or keep?', 'existing credits left untouched; no Australian episodes or credits added', 'switch off; separate show; keep (Wikipedia cast list)'),
  (null, 'credit dates differ', 'Dick Barton actors: Wikipedia ties them to stories (Noel Johnson 1-23 to Mar 1949, Duncan Carse 24-32 Sep 1949-Apr 1950, Gordon Davies 33-39 Oct 1950-Mar 1951); OTRR (Steve Daly) says Johnson 1946-49, Carse 1949-51, Davies 1951. Use Wikipedia''s story ranges?', 'show-level credits only, no date ranges', 'Wikipedia story ranges; OTRR years'),
  ('wikipedia:story-16', 'airdate differs', 'Wikipedia contradicts itself: serial 16 Firefly Adventure is 22/03/48-02/04/48 in the story table but ''sometime in 1950'' in the CD list; serial 6 Smash and Grab ends 21/03/47 in the table but 12 March 1947 in the CD list. Keep the table dates?', 'story-table dates (1948-03-22; 1947-02-24 start, unaffected)', 'table; CD list (both Wikipedia)'),
  (null, 'survival', 'OTRR (Steve Daly) says only three original 1946-51 episodes exist in the BBC archives (not which); Wikipedia says the 1972 remake was long the only Barton radio material available. Record the BBC run as lost except three unidentified episodes?', 'serials loaded with survival unknown; the 10 remake episodes survive', 'yes; no'),
  ('wikipedia:story-28', 'kind', '''The Night of the Twenty-Seventh'' (27/12/49, Martyn C. Webster) is Story 28 in Wikipedia''s table, but its episode column says ''Special'' and it falls inside serial 27''s run. Loaded as an unnumbered special, so later serials are numbered one lower than Wikipedia''s story numbers. Keep?', 'kind special, unnumbered', 'unnumbered special; numbered as story 28 (Wikipedia)'),
  ('haendiges:h1', 'remake titles', 'The ten 1972 remake episodes have no titles in any source (Haendiges gives dates only; archive.org files say ''First Pr...'', ''Episode 02''... ''Final Pr...''). Loaded each as ''Dick Barton and the Secret Weapon'', in an arc, as remakes of serial 1. OK?', 'title ''Dick Barton and the Secret Weapon'', arc ''The Secret Weapon (1972 remake)'', remake_of serial 1', 'keep; title them Episode 1-10; other'),
  (null, 'name spelling', 'Wikipedia''s story table credits ''David H. Godfrey & Ayton Whitiker'' as producers of one serial. Loaded as a new person ''Ayton Whitiker'' exactly as spelled; the spelling is unconfirmed by any other source. Check the spelling?', 'new person Ayton Whitiker (producer)', 'keep; correct the spelling from a better source'),
  (null, 'numbering', 'The ten 1972 remake episodes are numbered #39-#48 after the 38 serials. Leave them numbered, or unnumber them as a separate production?', 'numbered #39-#48', 'keep | unnumber'),
  (null, 'name', '''Ayton Whitiker'' (Wikipedia only) may be BBC producer Ayton Whitaker. Loaded as a new person spelled as the source has it.', 'new person, source spelling', 'Whitiker | Whitaker');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: Dick Barton – Special Agent', v.category, null, v.taken, v.options, v.question
  from dick_barton_special_agent_rv v cross join crv.show s left join dick_barton_special_agent_map m on m.key = v.key
 where s.slug = 'dick-barton-special-agent'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: Dick Barton – Special Agent');
do $$ declare missing int; begin
  select count(*) into missing from dick_barton_special_agent_ep x where not exists (select 1 from dick_barton_special_agent_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0121: % episodes did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'dick-barton-special-agent', 'V0121 episode log loaded');

commit;
