-- V0123: Hornblower episode log, cast and crew (from crv.research)
--
-- 52 episodes (52 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- archive-org, goldindex, haendiges, otrr.
-- 2 rows left out, 2 merged (crv.research shows/hornblower/load.json gives each reason).
-- 303 episode credits, 0 new people, 25 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. All sources share the same 52 weekly dates (1952-07-07 to 1953-07-17), but
--   Haendiges puts the episodes in a different order; RadioGOLDINdex, OTRR and the archive.org set agree on
--   theirs, so three families against one decide the order and every date carries their title (one review item
--   covers the 50 Haendiges alignment questions). Contested titles take the heaviest vote; a tie takes the fuller
--   reading; where the readings are the same title and differ only in the spelling of a word or name
--   (Shakey/Shaky, Le Harve/Le Havre, Peek/Pique, Papillion/Papillon, Renoun/Renown), the correctly spelled source
--   reading is loaded and the misspelling is not kept as an alternate. Haendiges' two Saturday entries
--   (1953-05-23, 05-30) are a one-day slip and are merged into the Friday slots; RadioGOLDINdex's two undated,
--   untitled recordings are left out. Every contested fact is on the review list.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'hornblower' and is_active) then raise exception 'V0123: show hornblower not found'; end if; end $$;

drop table if exists hornblower_src;
create temp table hornblower_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into hornblower_src values
  ('archive-org', 'Internet Archive (archive.org) collector uploads: Hornblower', 4, 'https://archive.org/'),
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): Hornblower', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): Hornblower', 4, 'https://www.otrsite.com/logs/'),
  ('otrr', 'Old Time Radio Researchers (OTRR) logs and certified sets: Hornblower', 4, 'https://www.otrr.org/'),
  ('wikipedia', 'Wikipedia: Hornblower', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/hornblower).'
  from hornblower_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists hornblower_ep;
create temp table hornblower_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into hornblower_ep values
  ('goldindex:119037', 1, 'Horatio Deals With A Mad King', date '1952-07-07', 'day', 1, true, false, date '1952-07-07', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119037 haendiges:h1 otrr:otrr-1 archive-org:ia-1'),
  ('goldindex:11044', 2, 'Horatio Captures The Natividad', date '1952-07-14', 'day', 1, true, false, date '1952-07-14', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:11044 haendiges:h2 otrr:otrr-2 archive-org:ia-2'),
  ('goldindex:119038', 3, 'A Shaky Alliance With El Supremo', date '1952-07-21', 'day', 1, true, false, date '1952-07-21', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119038 haendiges:h3 otrr:otrr-3 archive-org:ia-3'),
  ('goldindex:119039', 4, 'The Battle Against El Supremo', date '1952-07-28', 'day', 1, true, false, date '1952-07-28', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119039 haendiges:h4 otrr:otrr-4 archive-org:ia-4'),
  ('goldindex:119040', 5, 'Lydia Sinks The Natividad', date '1952-08-04', 'day', 1, true, false, date '1952-08-04', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119040 haendiges:h5 otrr:otrr-5 archive-org:ia-5'),
  ('goldindex:119041', 6, 'Damaged Lydia Heads For Panama', date '1952-08-11', 'day', 1, true, false, date '1952-08-11', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119041 haendiges:h6 otrr:otrr-6 archive-org:ia-6'),
  ('goldindex:119042', 7, 'Return To The Fleet', date '1952-08-18', 'day', 1, true, false, date '1952-08-18', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119042 haendiges:h7 otrr:otrr-7 archive-org:ia-7'),
  ('goldindex:119043', 8, 'Return To The Sea', date '1952-08-25', 'day', 1, true, false, date '1952-08-25', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119043 haendiges:h8 otrr:otrr-8 archive-org:ia-8'),
  ('goldindex:119044', 9, 'Protecting The Convoy', date '1952-09-01', 'day', 1, true, false, date '1952-09-01', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119044 haendiges:h9 otrr:otrr-9 archive-org:ia-9'),
  ('goldindex:119045', 10, 'Disguised As A French Ship', date '1952-09-08', 'day', 1, true, false, date '1952-09-08', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119045 haendiges:h10 otrr:otrr-10 archive-org:ia-10'),
  ('goldindex:119046', 11, 'Guerilla Action', date '1952-10-03', 'day', 1, true, false, date '1952-10-03', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119046 haendiges:h11 otrr:otrr-11 archive-org:ia-11'),
  ('goldindex:119047', 12, 'Spanish Fail To Attack', date '1952-10-10', 'day', 1, true, false, date '1952-10-10', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119047 haendiges:h12 otrr:otrr-12'),
  ('goldindex:119048', 13, 'Horatio Takes On The French Fleet', date '1952-10-17', 'day', 1, true, false, date '1952-10-17', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119048 haendiges:h13 otrr:otrr-13'),
  ('goldindex:119049', 14, 'Mutiny On ''The Flame''', date '1952-10-24', 'day', 1, true, false, date '1952-10-24', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119049 haendiges:h14 otrr:otrr-14 archive-org:ia-14'),
  ('goldindex:119050', 15, 'Disguised As ''The Flame''', date '1952-10-31', 'day', 1, true, false, date '1952-10-31', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119050 haendiges:h15 otrr:otrr-15 archive-org:ia-15'),
  ('goldindex:119051', 16, 'The Court Martial Of Barry McCool', date '1952-11-07', 'day', 1, true, false, date '1952-11-07', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119051 haendiges:h16 otrr:otrr-16'),
  ('goldindex:119052', 17, 'The Capture Of Le Havre', date '1952-11-14', 'day', 1, true, false, date '1952-11-14', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119052 haendiges:h17 otrr:otrr-17 archive-org:ia-17'),
  ('goldindex:119053', 18, 'The Acting Governor Of Le Havre', date '1952-11-21', 'day', 1, true, false, date '1952-11-21', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119053 haendiges:h18 otrr:otrr-18'),
  ('goldindex:119054', 19, 'Barbara Joins Horatio', date '1952-11-28', 'day', 1, true, false, date '1952-11-28', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119054 haendiges:h19 otrr:otrr-19'),
  ('goldindex:119055', 20, 'Napoleon Returns', date '1952-12-05', 'day', 1, true, false, date '1952-12-05', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119055 haendiges:h20 otrr:otrr-20'),
  ('goldindex:23901', 21, 'Napoleon Is Defeated', date '1952-12-12', 'day', 1, true, false, date '1952-12-12', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:23901 haendiges:h21 otrr:otrr-21 archive-org:ia-21'),
  ('goldindex:119063', 22, 'A prisoner in 1811', date '1952-12-19', 'day', 1, true, false, date '1952-12-19', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119063 haendiges:h22 otrr:otrr-22 archive-org:ia-22'),
  ('goldindex:119057', 23, 'Horatio Meets Marie and Escapes', date '1952-12-26', 'day', 1, true, false, date '1952-12-26', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119057 haendiges:h23 otrr:otrr-23 archive-org:ia-23'),
  ('goldindex:119058', 24, 'Horatio Captures A Ship', date '1953-01-02', 'day', 1, true, false, date '1953-01-02', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119058 haendiges:h24 otrr:otrr-24 archive-org:ia-24'),
  ('goldindex:119059', 25, 'Rejoining The Fleet', date '1953-01-09', 'day', 1, true, false, date '1953-01-09', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119059 haendiges:h25 otrr:otrr-25 archive-org:ia-25'),
  ('goldindex:119060', 26, 'Horatio Is Court Martialed', date '1953-01-16', 'day', 1, true, false, date '1953-01-16', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119060 haendiges:h26 otrr:otrr-26 archive-org:ia-26'),
  ('goldindex:119061', 27, 'Into The Baltic', date '1953-01-23', 'day', 1, true, false, date '1953-01-23', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119061 haendiges:h27 otrr:otrr-27 archive-org:ia-27'),
  ('goldindex:119062', 28, 'Chasing The Blanche Fluer', date '1953-01-30', 'day', 1, true, false, date '1953-01-30', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119062 haendiges:h28 otrr:otrr-28 archive-org:ia-28'),
  ('goldindex:53903', 29, 'Alliance With Russia', date '1953-02-06', 'day', 1, true, false, date '1953-02-06', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:53903 haendiges:h29 otrr:otrr-29 archive-org:ia-29'),
  ('goldindex:53904', 30, 'Reception With The Czar', date '1953-02-13', 'day', 1, true, false, date '1953-02-13', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:53904 haendiges:h30 otrr:otrr-30 archive-org:ia-30'),
  ('goldindex:84109', 31, 'Attack On Fort At Fisher''s Half', date '1953-02-20', 'day', 1, true, false, date '1953-02-20', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:84109 haendiges:h31 otrr:otrr-31 archive-org:ia-31'),
  ('goldindex:23902', 32, 'The Port Of Riga', date '1953-02-27', 'day', 1, true, false, date '1953-02-27', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:23902 haendiges:h32 otrr:otrr-32 archive-org:ia-32'),
  ('goldindex:119056', 33, 'Delaying The French', date '1953-03-06', 'day', 1, true, false, date '1953-03-06', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119056 haendiges:h33 otrr:otrr-33 archive-org:ia-33'),
  ('goldindex:119064', 34, 'The French Are Stopped', date '1953-03-13', 'day', 1, true, false, date '1953-03-13', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119064 haendiges:h34 otrr:otrr-34 archive-org:ia-34'),
  ('goldindex:119065', 35, 'The Duel', date '1953-03-20', 'day', 1, true, false, date '1953-03-20', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119065 haendiges:h35 otrr:otrr-35 archive-org:ia-35'),
  ('goldindex:23908', 36, 'The Spanish Leave Napoleon', date '1953-03-27', 'day', 1, true, false, date '1953-03-27', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:23908 haendiges:h36 otrr:otrr-36 archive-org:ia-36'),
  ('goldindex:119067', 37, 'Hornblower''s First Command', date '1953-04-03', 'day', 1, true, false, date '1953-04-03', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119067 haendiges:h37 otrr:otrr-37 archive-org:ia-37'),
  ('goldindex:30556', 38, 'A Prisoner Of The French On The Pique', date '1953-04-10', 'day', 1, true, false, date '1953-04-10', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:30556 haendiges:h38 otrr:otrr-38 archive-org:ia-38'),
  ('goldindex:119068', 39, 'With The 43rd Marines', date '1953-04-17', 'day', 1, true, false, date '1953-04-17', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119068 haendiges:h39 otrr:otrr-39 archive-org:ia-39'),
  ('goldindex:119069', 40, 'Spain Becomes Neutral', date '1953-04-24', 'day', 1, true, false, date '1953-04-24', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119069 haendiges:h40 otrr:otrr-40 archive-org:ia-40'),
  ('goldindex:23903', 41, 'Exam For Lieutenant', date '1953-05-01', 'day', 1, true, false, date '1953-05-01', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:23903 haendiges:h41 otrr:otrr-41 archive-org:ia-41'),
  ('goldindex:23904', 42, 'Quarantined For The Plague', date '1953-05-08', 'day', 1, true, false, date '1953-05-08', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:23904 haendiges:h42 otrr:otrr-42 archive-org:ia-42'),
  ('goldindex:119066', 43, 'Chasing The Papillon', date '1953-05-15', 'day', 1, true, false, date '1953-05-15', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119066 haendiges:h43 otrr:otrr-43 archive-org:ia-43'),
  ('goldindex:11043', 44, 'Command Of La Mouch', date '1953-05-22', 'day', 1, true, false, date '1953-05-22', 'Towers of London (CBS 1952-53)', null, 'agreed', 'goldindex:11043 otrr:otrr-44 archive-org:ia-44 haendiges:h44'),
  ('goldindex:119070', 45, 'Prisoner and rescue of the Spanish', date '1953-05-29', 'day', 1, true, false, date '1953-05-29', 'Towers of London (CBS 1952-53)', null, 'agreed', 'goldindex:119070 otrr:otrr-45 archive-org:ia-45 haendiges:h45'),
  ('goldindex:119071', 46, 'The First Meeting With Bush', date '1953-06-05', 'day', 1, true, false, date '1953-06-05', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:119071 haendiges:h46 otrr:otrr-46 archive-org:ia-46'),
  ('goldindex:119072', 47, 'Planning A Mutiny On The Renown', date '1953-06-12', 'day', 1, true, false, date '1953-06-12', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119072 haendiges:h47 otrr:otrr-47 archive-org:ia-47'),
  ('goldindex:119073', 48, 'The First Attack On Haiti Fails', date '1953-06-19', 'day', 1, true, false, date '1953-06-19', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:119073 haendiges:h48 otrr:otrr-48 archive-org:ia-48'),
  ('goldindex:23905', 49, 'The Attack On Haiti Fort', date '1953-06-26', 'day', 1, true, false, date '1953-06-26', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:23905 haendiges:h49 otrr:otrr-49 archive-org:ia-49'),
  ('goldindex:23906', 50, 'Yellow Fever', date '1953-07-03', 'day', 1, true, false, date '1953-07-03', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:23906 haendiges:h50 otrr:otrr-50 archive-org:ia-50'),
  ('goldindex:30558', 51, 'Fighting The Spanish On The Renown', date '1953-07-10', 'day', 1, true, false, date '1953-07-10', 'Towers of London (CBS 1952-53)', null, 'contested', 'goldindex:30558 haendiges:h51 otrr:otrr-51 archive-org:ia-51'),
  ('goldindex:30559', 52, 'Promoted To Captain Of The Retribution', date '1953-07-17', 'day', 1, true, false, date '1953-07-17', 'Towers of London (CBS 1952-53)', null, 'majority', 'goldindex:30559 haendiges:h52 otrr:otrr-52 archive-org:ia-52');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "Towers of London (CBS 1952-53)", "from": "1952-07-07", "to": "1953-07-17", "notes": "52 half hours produced in London by Harry Alan Towers (Towers of London), Radio Luxembourg origination (RadioGOLDINdex, OTRR/Penny Fabb: not the BBC). Haendiges: CBS sustained, Mondays 8:00-8:30 pm until 1952-10-03, then Fridays 9:00, from 1952-11-07 Fridays 9:30. RadioGOLDINdex: also broadcast by CBS and ABC at least five times; Wikipedia: later rebroadcast over Mutual; Hickerson (via OTRR): July 1952 to May 1957 on three networks. Rebroadcasts are airings, not episodes."}]',
       'shows/hornblower/dossier.md', 5, 'All sources agree there were 52 programs and that the recordings had no on-air titles: RadioGOLDINdex says its titles may be right or wrong; OTRR (Henry Hinkel, from Penny Fabb) says the titles come from story content or other collectors'' lists. The sources share the same 52 weekly dates (1952-07-07 to 1953-07-17) but two different orders: RadioGOLDINdex, OTRR and the archive.org set start with ''Horatio Deals With A Mad King''; Haendiges starts with ''Duel'' (his #1-17 are their #35-52, his #18-52 their #1-34, roughly). The dates are therefore probably a collector''s schedule laid over the episodes, not broadcast evidence. Not this show: The Hornblower Story (BBC Radio 4, 1968-69, John Westbrook, 20 parts) - Walter''s folder D:\OTR\Shows\BBC\BBC Crime\Hornblower [20 of 52] holds that series (files dated 68-09-24 to 69-02-04, titles of the Midshipman/Lieutenant/Hotspur/Lord Hornblower stories); The Hornblower Story (BBC 1979-80, Nicholas Fry); the Lux Radio Theater ''Captain Horatio Hornblower'' (1952-01-21, Gregory Peck).'
  from crv.show s where s.slug = 'hornblower' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'hornblower' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists hornblower_re;
create temp table hornblower_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into hornblower_re values
  ('goldindex:119037', 'Towers of London (CBS 1952-53)', 1, date '1952-07-07', 'day', 'Horatio Deals With A Mad King', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-07-07": 5}, "title": {"Horatio Deals With A Mad King": 5, "DUEL": 2}}'::jsonb, '{"title": {"DUEL": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:11044', 'Towers of London (CBS 1952-53)', 2, date '1952-07-14', 'day', 'Horatio Captures The Natividad', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-07-14": 5}, "title": {"Horatio Captures The Natividad": 5, "HORNBLOWER''S FIRST COMMAND": 2}}'::jsonb, '{"title": {"HORNBLOWER''S FIRST COMMAND": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119038', 'Towers of London (CBS 1952-53)', 3, date '1952-07-21', 'day', 'A Shaky Alliance With El Supremo', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-07-21": 5}, "title": {"Shakey Alliance With El Supremo": 3, "A Shaky Alliance With El Supremo": 2, "PRISONER OF THE FRENCH ON THE ''PEEK''": 2}}'::jsonb, '{"title": {"A Shaky Alliance With El Supremo": ["goldindex"], "PRISONER OF THE FRENCH ON THE ''PEEK''": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:119039', 'Towers of London (CBS 1952-53)', 4, date '1952-07-28', 'day', 'The Battle Against El Supremo', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-07-28": 5}, "title": {"The Battle Against El Supremo": 5, "WITH THE 43RD MARINES": 2}}'::jsonb, '{"title": {"WITH THE 43RD MARINES": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119040', 'Towers of London (CBS 1952-53)', 5, date '1952-08-04', 'day', 'Lydia Sinks The Natividad', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-08-04": 5}, "title": {"The Lydia\" Sinks The Natividad": 5, "SPAIN BECOMES NEUTRAL": 2}}'::jsonb, '{"title": {"SPAIN BECOMES NEUTRAL": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119041', 'Towers of London (CBS 1952-53)', 6, date '1952-08-11', 'day', 'Damaged Lydia Heads For Panama', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-08-11": 5}, "title": {"Damaged Lydia Heads For Panama": 3, "The Damaged ''Lydia'' sails for Panama": 2, "EXAM FOR LIEUTENANT": 2}}'::jsonb, '{"title": {"The Damaged ''Lydia'' sails for Panama": ["goldindex"], "EXAM FOR LIEUTENANT": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:119042', 'Towers of London (CBS 1952-53)', 7, date '1952-08-18', 'day', 'Return To The Fleet', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-08-18": 5}, "title": {"Return To The Fleet": 5, "QUARANTINED FOR THE PLAGUE": 2}}'::jsonb, '{"title": {"QUARANTINED FOR THE PLAGUE": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119043', 'Towers of London (CBS 1952-53)', 8, date '1952-08-25', 'day', 'Return To The Sea', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-08-25": 5}, "title": {"Return To The Sea": 5, "CHASING THE PAPILLION": 2}}'::jsonb, '{"title": {"CHASING THE PAPILLION": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119044', 'Towers of London (CBS 1952-53)', 9, date '1952-09-01', 'day', 'Protecting The Convoy', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-09-01": 5}, "title": {"Protecting The Convoy": 5, "COMMAND OF THE LA MOUCH": 2}}'::jsonb, '{"title": {"COMMAND OF THE LA MOUCH": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119045', 'Towers of London (CBS 1952-53)', 10, date '1952-09-08', 'day', 'Disguised As A French Ship', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-09-08": 5}, "title": {"Disguised As A French Ship": 5, "PRISONER AND RESCUE OF SPANISH": 2}}'::jsonb, '{"title": {"PRISONER AND RESCUE OF SPANISH": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119046', 'Towers of London (CBS 1952-53)', 11, date '1952-10-03', 'day', 'Guerilla Action', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-10-03": 5}, "title": {"Guerilla Action": 5, "FIRST MEETING WITH BUSH": 2}}'::jsonb, '{"title": {"FIRST MEETING WITH BUSH": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119047', 'Towers of London (CBS 1952-53)', 12, date '1952-10-10', 'day', 'Spanish Fail To Attack', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-10-10": 4}, "title": {"Spanish Fail To Attack": 4, "PLANNING MUTINY ON THE RENOUN": 2}}'::jsonb, '{"title": {"PLANNING MUTINY ON THE RENOUN": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:119048', 'Towers of London (CBS 1952-53)', 13, date '1952-10-17', 'day', 'Horatio Takes On The French Fleet', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-10-17": 4}, "title": {"Horatio Takes On The French Fleet": 2, "FIRST ATTACT ON HAITI FAILS": 2, "Takes On The French Fleet": 2}}'::jsonb, '{"title": {"FIRST ATTACT ON HAITI FAILS": ["haendiges"], "Takes On The French Fleet": ["otrr"]}}'::jsonb, 'contested'),
  ('goldindex:119049', 'Towers of London (CBS 1952-53)', 14, date '1952-10-24', 'day', 'Mutiny On ''The Flame''', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-10-24": 5}, "title": {"Mutiny On ''The Flame''": 5, "ATTACT ON HAITI FORT": 2}}'::jsonb, '{"title": {"ATTACT ON HAITI FORT": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119050', 'Towers of London (CBS 1952-53)', 15, date '1952-10-31', 'day', 'Disguised As ''The Flame''', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-10-31": 5}, "title": {"Disguised As ''The Flame''": 5, "YELLOW FEAVER": 2}}'::jsonb, '{"title": {"YELLOW FEAVER": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119051', 'Towers of London (CBS 1952-53)', 16, date '1952-11-07', 'day', 'The Court Martial Of Barry McCool', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-11-07": 4}, "title": {"The Court Martial Of Barry McCool": 2, "THE FIGHTING THE SPANISH ON THE RENOUN": 2, "Courtmartial Of Barry McCool": 2}}'::jsonb, '{"title": {"THE FIGHTING THE SPANISH ON THE RENOUN": ["haendiges"], "Courtmartial Of Barry McCool": ["otrr"]}}'::jsonb, 'contested'),
  ('goldindex:119052', 'Towers of London (CBS 1952-53)', 17, date '1952-11-14', 'day', 'The Capture Of Le Havre', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-11-14": 5}, "title": {"Capture Of Le Harve": 3, "The Capture Of Le Havre": 2, "THE PROMOTED TO CAPTAIN OF THE RETRIBUTION": 2}}'::jsonb, '{"title": {"The Capture Of Le Havre": ["goldindex"], "THE PROMOTED TO CAPTAIN OF THE RETRIBUTION": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:119053', 'Towers of London (CBS 1952-53)', 18, date '1952-11-21', 'day', 'The Acting Governor Of Le Havre', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-11-21": 4}, "title": {"The Acting Governor Of Le Havre": 2, "HORATIO DEALS WITH A MAD KING": 2, "Acting Governor Of Le Harve": 2}}'::jsonb, '{"title": {"HORATIO DEALS WITH A MAD KING": ["haendiges"], "Acting Governor Of Le Harve": ["otrr"]}}'::jsonb, 'contested'),
  ('goldindex:119054', 'Towers of London (CBS 1952-53)', 19, date '1952-11-28', 'day', 'Barbara Joins Horatio', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-11-28": 4}, "title": {"Barbara Joins Horatio": 4, "HORATIO CAPTURES THE NATIVIDAD": 2}}'::jsonb, '{"title": {"HORATIO CAPTURES THE NATIVIDAD": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:119055', 'Towers of London (CBS 1952-53)', 20, date '1952-12-05', 'day', 'Napoleon Returns', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-12-05": 4}, "title": {"Napoleon Returns": 4, "SHAKEY ALLIANCE WITH EL SUPREMO": 2}}'::jsonb, '{"title": {"SHAKEY ALLIANCE WITH EL SUPREMO": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:23901', 'Towers of London (CBS 1952-53)', 21, date '1952-12-12', 'day', 'Napoleon Is Defeated', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-12-12": 5}, "title": {"Napoleon Is Defeated": 5, "BATTLE AGAINST EL SUPREMO": 2}}'::jsonb, '{"title": {"BATTLE AGAINST EL SUPREMO": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119063', 'Towers of London (CBS 1952-53)', 22, date '1952-12-19', 'day', 'A prisoner in 1811', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1952-12-19": 5}, "title": {"A prisoner in 1811": 5, "A LYDIA SINKS THE NATIVIDAD": 2}}'::jsonb, '{"title": {"A LYDIA SINKS THE NATIVIDAD": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119057', 'Towers of London (CBS 1952-53)', 23, date '1952-12-26', 'day', 'Horatio Meets Marie and Escapes', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1952-12-26": 5}, "title": {"Horatio Meets Marie and Escapes": 3, "DAMAGED LYDIA HEADS FOR PANAMA": 2, "Meets Marie And Escape": 2}}'::jsonb, '{"title": {"DAMAGED LYDIA HEADS FOR PANAMA": ["haendiges"], "Meets Marie And Escape": ["otrr"]}}'::jsonb, 'contested'),
  ('goldindex:119058', 'Towers of London (CBS 1952-53)', 24, date '1953-01-02', 'day', 'Horatio Captures A Ship', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-01-02": 5}, "title": {"Horatio Captures A Ship": 5, "RETURN TO THE FLEET": 2}}'::jsonb, '{"title": {"RETURN TO THE FLEET": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119059', 'Towers of London (CBS 1952-53)', 25, date '1953-01-09', 'day', 'Rejoining The Fleet', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-01-09": 5}, "title": {"Rejoining The Fleet": 5, "RETURN TO THE SEA": 2}}'::jsonb, '{"title": {"RETURN TO THE SEA": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119060', 'Towers of London (CBS 1952-53)', 26, date '1953-01-16', 'day', 'Horatio Is Court Martialed', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-01-16": 5}, "title": {"Horatio Is Court Martialed": 5, "PROTECTING THE CONVOY": 2}}'::jsonb, '{"title": {"PROTECTING THE CONVOY": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119061', 'Towers of London (CBS 1952-53)', 27, date '1953-01-23', 'day', 'Into The Baltic', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-01-23": 5}, "title": {"Into The Baltic": 5, "DISGUISED AS A FRENCH SHIP": 2}}'::jsonb, '{"title": {"DISGUISED AS A FRENCH SHIP": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119062', 'Towers of London (CBS 1952-53)', 28, date '1953-01-30', 'day', 'Chasing The Blanche Fluer', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-01-30": 5}, "title": {"Chasing The Blanche Fluer": 3, "Chasing The Blanch Fleur": 2, "GUERILLA ACTION": 2}}'::jsonb, '{"title": {"Chasing The Blanch Fleur": ["goldindex"], "GUERILLA ACTION": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:53903', 'Towers of London (CBS 1952-53)', 29, date '1953-02-06', 'day', 'Alliance With Russia', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-02-06": 5}, "title": {"Alliance With Russia": 5, "SPANISH FAIL TO ATTACT": 2}}'::jsonb, '{"title": {"SPANISH FAIL TO ATTACT": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:53904', 'Towers of London (CBS 1952-53)', 30, date '1953-02-13', 'day', 'Reception With The Czar', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-02-13": 5}, "title": {"Reception With The Czar": 5, "TAKES ON THE FRENCH FLEET": 2}}'::jsonb, '{"title": {"TAKES ON THE FRENCH FLEET": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:84109', 'Towers of London (CBS 1952-53)', 31, date '1953-02-20', 'day', 'Attack On Fort At Fisher''s Half', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-02-20": 5}, "title": {"Attack On Fort At Fisher''s Half": 3, "Attack On Fort On Fishers Half": 2, "PRISONER IN 1811": 2}}'::jsonb, '{"title": {"Attack On Fort On Fishers Half": ["goldindex"], "PRISONER IN 1811": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:23902', 'Towers of London (CBS 1952-53)', 32, date '1953-02-27', 'day', 'The Port Of Riga', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-02-27": 5}, "title": {"The Port Of Riga": 5, "HORATIO MEETS MARIE AND ESCAPES": 2}}'::jsonb, '{"title": {"HORATIO MEETS MARIE AND ESCAPES": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119056', 'Towers of London (CBS 1952-53)', 33, date '1953-03-06', 'day', 'Delaying The French', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-03-06": 5}, "title": {"Delaying The French": 5, "HORATIO CAPTURES A SHIP": 2}}'::jsonb, '{"title": {"HORATIO CAPTURES A SHIP": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119064', 'Towers of London (CBS 1952-53)', 34, date '1953-03-13', 'day', 'The French Are Stopped', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-03-13": 5}, "title": {"The French Are Stopped": 5, "THE REJOINING THE FLEET": 2}}'::jsonb, '{"title": {"THE REJOINING THE FLEET": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119065', 'Towers of London (CBS 1952-53)', 35, date '1953-03-20', 'day', 'The Duel', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-03-20": 5}, "title": {"The Duel": 5, "THE HORATIO IS COURT MARTIALED": 2}}'::jsonb, '{"title": {"THE HORATIO IS COURT MARTIALED": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:23908', 'Towers of London (CBS 1952-53)', 36, date '1953-03-27', 'day', 'The Spanish Leave Napoleon', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-03-27": 5}, "title": {"The Spanish Leave Napoleon": 5, "THE INTO THE BALTIC": 2}}'::jsonb, '{"title": {"THE INTO THE BALTIC": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119067', 'Towers of London (CBS 1952-53)', 37, date '1953-04-03', 'day', 'Hornblower''s First Command', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-04-03": 5}, "title": {"Hornblower''s First Command": 5, "CHASING THE BLANCHE FLUER": 2}}'::jsonb, '{"title": {"CHASING THE BLANCHE FLUER": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:30556', 'Towers of London (CBS 1952-53)', 38, date '1953-04-10', 'day', 'A Prisoner Of The French On The Pique', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-04-10": 5}, "title": {"Prisoner Of The French On The Peek": 3, "A Prisoner Of The French On The Pique": 2, "ALLIANCE WITH RUSSIA": 2}}'::jsonb, '{"title": {"A Prisoner Of The French On The Pique": ["goldindex"], "ALLIANCE WITH RUSSIA": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:119068', 'Towers of London (CBS 1952-53)', 39, date '1953-04-17', 'day', 'With The 43rd Marines', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-04-17": 5}, "title": {"With The 43rd Marines": 5, "RECEPTION WITH THE CZAR": 2}}'::jsonb, '{"title": {"RECEPTION WITH THE CZAR": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119069', 'Towers of London (CBS 1952-53)', 40, date '1953-04-24', 'day', 'Spain Becomes Neutral', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-04-24": 5}, "title": {"Spain Becomes Neutral": 5, "ATTACK ON FORT AT FISHER''S HALF": 2}}'::jsonb, '{"title": {"ATTACK ON FORT AT FISHER''S HALF": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:23903', 'Towers of London (CBS 1952-53)', 41, date '1953-05-01', 'day', 'Exam For Lieutenant', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-05-01": 5}, "title": {"Exam For Lieutenant": 3, "Examination For Lieutenant": 2, "PORT OF RIGA": 2}}'::jsonb, '{"title": {"Examination For Lieutenant": ["goldindex"], "PORT OF RIGA": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:23904', 'Towers of London (CBS 1952-53)', 42, date '1953-05-08', 'day', 'Quarantined For The Plague', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-05-08": 5}, "title": {"Quarantined For The Plague": 2, "DELAYING THE FRENCH": 2, "Quarantine For Plague": 2, "Quartined for the Plague": 1}}'::jsonb, '{"title": {"DELAYING THE FRENCH": ["haendiges"], "Quarantine For Plague": ["otrr"], "Quartined for the Plague": ["archive-org"]}}'::jsonb, 'contested'),
  ('goldindex:119066', 'Towers of London (CBS 1952-53)', 43, date '1953-05-15', 'day', 'Chasing The Papillon', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-05-15": 5}, "title": {"Chasing The Papillion": 3, "Chasing The Papillon": 2, "FRENCH ARE STOPPED": 2}}'::jsonb, '{"title": {"Chasing The Papillon": ["goldindex"], "FRENCH ARE STOPPED": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:11043', 'Towers of London (CBS 1952-53)', 44, date '1953-05-22', 'day', 'Command Of La Mouch', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1953-05-22": 3}, "title": {"Command Of La Mouch": 5}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:119070', 'Towers of London (CBS 1952-53)', 46, date '1953-05-29', 'day', 'Prisoner and rescue of the Spanish', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1953-05-29": 3}, "title": {"Prisoner and rescue of the Spanish": 5}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:119071', 'Towers of London (CBS 1952-53)', 48, date '1953-06-05', 'day', 'The First Meeting With Bush', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-06-05": 5}, "title": {"The First Meeting With Bush": 5, "DISGUISED AS THE FLAME": 2}}'::jsonb, '{"title": {"DISGUISED AS THE FLAME": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:119072', 'Towers of London (CBS 1952-53)', 49, date '1953-06-12', 'day', 'Planning A Mutiny On The Renown', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-06-12": 5}, "title": {"Planning Mutiny On The Renoun": 3, "Planning A Mutiny On The Renown": 2, "COURTMARTIAL OF BERRY MCCOOL": 2}}'::jsonb, '{"title": {"Planning A Mutiny On The Renown": ["goldindex"], "COURTMARTIAL OF BERRY MCCOOL": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:119073', 'Towers of London (CBS 1952-53)', 50, date '1953-06-19', 'day', 'The First Attack On Haiti Fails', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-06-19": 5}, "title": {"The First Attack On Haiti Fails": 4, "CAPTURE OF LE HARVE": 2, "First Attact on Haiti Fails": 1}}'::jsonb, '{"title": {"CAPTURE OF LE HARVE": ["haendiges"], "First Attact on Haiti Fails": ["archive-org"]}}'::jsonb, 'contested'),
  ('goldindex:23905', 'Towers of London (CBS 1952-53)', 51, date '1953-06-26', 'day', 'The Attack On Haiti Fort', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-06-26": 5}, "title": {"The Attack On Haiti Fort": 4, "ACTING GOVERNOR OF LE HARVE": 2, "Attact on Haiti Fort": 1}}'::jsonb, '{"title": {"ACTING GOVERNOR OF LE HARVE": ["haendiges"], "Attact on Haiti Fort": ["archive-org"]}}'::jsonb, 'contested'),
  ('goldindex:23906', 'Towers of London (CBS 1952-53)', 52, date '1953-07-03', 'day', 'Yellow Fever', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-07-03": 5}, "title": {"Yellow Fever": 5, "BARBARA JOINS HORATIO": 2}}'::jsonb, '{"title": {"BARBARA JOINS HORATIO": ["haendiges"]}}'::jsonb, 'majority'),
  ('goldindex:30558', 'Towers of London (CBS 1952-53)', 53, date '1953-07-10', 'day', 'Fighting The Spanish On The Renown', true, '{"status": "contested"}'::jsonb, '{"air_date": {"1953-07-10": 5}, "title": {"Fighting The Spanish On The Renoun": 3, "Fighting The Spanish On The Renown": 2, "NAPOLEON RETURNS": 2}}'::jsonb, '{"title": {"Fighting The Spanish On The Renown": ["goldindex"], "NAPOLEON RETURNS": ["haendiges"]}}'::jsonb, 'contested'),
  ('goldindex:30559', 'Towers of London (CBS 1952-53)', 54, date '1953-07-17', 'day', 'Promoted To Captain Of The Retribution', true, '{"status": "majority"}'::jsonb, '{"air_date": {"1953-07-17": 5}, "title": {"Promoted To Captain Of The Retribution": 3, "Horatio Is Promoted To Be The Captain Of The \"Retribution": 2, "NAPOLEON IS DEFEATED": 2}}'::jsonb, '{"title": {"Horatio Is Promoted To Be The Captain Of The \"Retribution": ["goldindex"], "NAPOLEON IS DEFEATED": ["haendiges"]}}'::jsonb, 'majority');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from hornblower_re r join hornblower_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'hornblower' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join hornblower_ep x on x.key = t.episode_key
            where s.slug = 'hornblower' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists hornblower_map;
create temp table hornblower_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'hornblower' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from hornblower_ep x join hornblower_map m on m.key = x.key cross join crv.show s
 where s.slug = 'hornblower' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists hornblower_alt;
create temp table hornblower_alt (key text, title text) on commit drop;
insert into hornblower_alt values
  ('goldindex:119041', 'The Damaged ''Lydia'' sails for Panama');
insert into crv.episode_title (episode_id, title, title_type_id, notes)
select m.episode_id, a.title, 1, 'Title used by another source (research vote).' from hornblower_alt a join hornblower_map m on m.key = a.key
 where not exists (select 1 from crv.episode_title t where t.episode_id = m.episode_id and lower(t.title) = lower(a.title))
   and not exists (select 1 from crv.episode e where e.episode_id = m.episode_id and lower(e.title) = lower(a.title));
drop table if exists hornblower_cr;
create temp table hornblower_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into hornblower_cr values
  ('goldindex:119058', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:119058', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:119058', 14844, 'writer', 3, '{}'::text[]),
  ('goldindex:119058', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119058', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119058', 14845, 'music', 6, '{}'::text[]),
  ('goldindex:119044', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119044', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119044', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119044', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119044', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119044', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119059', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119059', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119059', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119059', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119059', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119059', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119051', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119051', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119051', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119051', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119051', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119051', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119066', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119066', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119066', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119066', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119066', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119066', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119070', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119070', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119070', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119070', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119070', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119070', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:23901', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:23901', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:23901', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:23901', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:23901', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:23901', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119072', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119072', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119072', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119072', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119072', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119072', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119073', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119073', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119073', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119073', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119073', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119073', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119055', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119055', 14845, 'music', 2, '{}'::text[]),
  ('goldindex:119055', 13924, 'producer', 3, '{}'::text[]),
  ('goldindex:119055', 13924, 'director', 4, '{}'::text[]),
  ('goldindex:119055', 9252, 'author', 5, '{}'::text[]),
  ('goldindex:119055', 14843, 'actor', 6, '{}'::text[]),
  ('goldindex:119056', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119056', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119056', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119056', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119056', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119056', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:23902', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:23902', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:23902', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:23902', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:23902', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:23902', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119048', 9252, 'author', 1, '{}'::text[]),
  ('goldindex:119048', 14844, 'writer', 2, '{}'::text[]),
  ('goldindex:119048', 14843, 'actor', 3, '{}'::text[]),
  ('goldindex:119048', 14845, 'music', 4, '{}'::text[]),
  ('goldindex:119048', 13924, 'producer', 5, '{}'::text[]),
  ('goldindex:119048', 13924, 'director', 6, '{}'::text[]),
  ('goldindex:84109', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:84109', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:84109', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:84109', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:84109', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:84109', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:23905', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:23905', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:23905', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:23905', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:23905', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:23905', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119065', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119065', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119065', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119065', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119065', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119065', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119068', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119068', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119068', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119068', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119068', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119068', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:11043', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:11043', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:11043', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:11043', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:11043', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:11043', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:53904', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:53904', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:53904', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:53904', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:53904', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:53904', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:11044', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:11044', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:11044', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:11044', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:11044', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:11044', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119052', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119052', 14845, 'music', 2, '{}'::text[]),
  ('goldindex:119052', 13924, 'producer', 3, '{}'::text[]),
  ('goldindex:119052', 13924, 'director', 4, '{}'::text[]),
  ('goldindex:119052', 14843, 'actor', 5, '{}'::text[]),
  ('goldindex:119052', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:30559', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:30559', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:30559', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:30559', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:30559', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:30559', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119037', 9252, 'author', 1, '{}'::text[]),
  ('goldindex:119037', 14844, 'writer', 2, '{}'::text[]),
  ('goldindex:119037', 14843, 'actor', 3, '{}'::text[]),
  ('goldindex:119037', 14845, 'music', 4, '{}'::text[]),
  ('goldindex:119037', 13924, 'producer', 5, '{}'::text[]),
  ('goldindex:119037', 13924, 'director', 6, '{}'::text[]),
  ('goldindex:119064', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119064', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119064', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119064', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119064', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119064', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119040', 9252, 'author', 1, '{}'::text[]),
  ('goldindex:119040', 14844, 'writer', 2, '{}'::text[]),
  ('goldindex:119040', 14843, 'actor', 3, '{}'::text[]),
  ('goldindex:119040', 14845, 'music', 4, '{}'::text[]),
  ('goldindex:119040', 13924, 'producer', 5, '{}'::text[]),
  ('goldindex:119040', 13924, 'director', 6, '{}'::text[]),
  ('goldindex:23906', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:23906', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:23906', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:23906', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:23906', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:23906', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:23903', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:23903', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:23903', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:23903', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:23903', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:23903', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119071', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119071', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119071', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119071', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119071', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119071', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119046', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119046', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119046', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119046', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119046', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119046', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:53903', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:53903', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:53903', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:53903', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:53903', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:53903', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119039', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119039', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119039', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119039', 9252, 'author', 4, '{}'::text[]),
  ('goldindex:119057', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119057', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119057', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119057', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119057', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119057', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119042', 9252, 'author', 1, '{}'::text[]),
  ('goldindex:119042', 14844, 'writer', 2, '{}'::text[]),
  ('goldindex:119042', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119042', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119042', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119042', 14843, 'actor', 6, '{}'::text[]),
  ('goldindex:30558', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:30558', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:30558', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:30558', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:30558', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:30558', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119041', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119041', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119041', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119041', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119041', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119041', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:30556', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:30556', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:30556', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:30556', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:30556', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:30556', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:23908', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:23908', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:23908', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:23908', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:23908', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:23908', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119061', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119061', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119061', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119061', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119061', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119061', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119062', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119062', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119062', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119062', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119062', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119062', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119045', 9252, 'author', 1, '{}'::text[]),
  ('goldindex:119045', 14844, 'writer', 2, '{}'::text[]),
  ('goldindex:119045', 14843, 'actor', 3, '{}'::text[]),
  ('goldindex:119045', 14845, 'music', 4, '{}'::text[]),
  ('goldindex:119045', 13924, 'producer', 5, '{}'::text[]),
  ('goldindex:119045', 13924, 'director', 6, '{}'::text[]),
  ('goldindex:119043', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119043', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119043', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119043', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119043', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119043', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119047', 9252, 'author', 1, '{}'::text[]),
  ('goldindex:119047', 14844, 'writer', 2, '{}'::text[]),
  ('goldindex:119047', 14843, 'actor', 3, '{}'::text[]),
  ('goldindex:119047', 14845, 'music', 4, '{}'::text[]),
  ('goldindex:119047', 13924, 'producer', 5, '{}'::text[]),
  ('goldindex:119047', 13924, 'director', 6, '{}'::text[]),
  ('goldindex:119049', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119049', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119049', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119049', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119049', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119049', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119050', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119050', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119050', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119050', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119050', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119050', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119063', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119063', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119063', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119063', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119063', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119063', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119038', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119038', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119038', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119038', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119038', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119038', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119067', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119067', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119067', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119067', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119067', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119067', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:23904', 14843, 'actor', 1, '{}'::text[]),
  ('goldindex:23904', 9252, 'author', 2, '{}'::text[]),
  ('goldindex:23904', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:23904', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:23904', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:23904', 14844, 'writer', 6, '{}'::text[]),
  ('goldindex:119053', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119053', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119053', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119053', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119053', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119053', 9252, 'author', 6, '{}'::text[]),
  ('goldindex:119054', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119054', 13924, 'producer', 2, '{}'::text[]),
  ('goldindex:119054', 13924, 'director', 3, '{}'::text[]),
  ('goldindex:119054', 9252, 'author', 4, '{}'::text[]),
  ('goldindex:119054', 14843, 'actor', 5, '{}'::text[]),
  ('goldindex:119060', 14844, 'writer', 1, '{}'::text[]),
  ('goldindex:119060', 14843, 'actor', 2, '{}'::text[]),
  ('goldindex:119060', 14845, 'music', 3, '{}'::text[]),
  ('goldindex:119060', 13924, 'producer', 4, '{}'::text[]),
  ('goldindex:119060', 13924, 'director', 5, '{}'::text[]),
  ('goldindex:119060', 9252, 'author', 6, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from hornblower_cr c join hornblower_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists hornblower_ch;
create temp table hornblower_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from hornblower_cr c join hornblower_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from hornblower_ch x cross join crv.show s where s.slug = 'hornblower'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'hornblower' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from hornblower_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from hornblower_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists hornblower_sc;
create temp table hornblower_sc (person_id bigint, role text, notes text) on commit drop;
insert into hornblower_sc values
  (14843, 'actor', 'As Captain Horatio Hornblower, Horatio Hornblower; in 51 logged episodes (1952–1953)'),
  (9252, 'author', 'In 51 logged episodes (1952–1953)'),
  (14844, 'writer', 'In 51 logged episodes (1952–1953)'),
  (13924, 'producer', 'In 50 logged episodes (1952–1953)'),
  (13924, 'director', 'In 50 logged episodes (1952–1953)'),
  (14845, 'music', 'In 50 logged episodes (1952–1953)');
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from hornblower_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'hornblower' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join hornblower_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from hornblower_ep x join hornblower_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists hornblower_rv;
create temp table hornblower_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into hornblower_rv values
  (null, 'episode order', 'One decision for the 50 Haendiges alignment items: Haendiges lists the same 52 weekly dates (1952-07-07 to 1953-07-17) as RadioGOLDINdex, OTRR and the archive.org set, but in a different order (his #1 ''Duel'' on 1952-07-07 is their #35; his #18 ''Horatio Deals With A Mad King'' is their #1). Three families against one: their order and titles were loaded and Haendiges'' title on each date is treated as a different airing order or an error, not a rival title. RadioGOLDINdex says the titles are collectors'' titles and that the series ran on CBS and ABC at least five times, so the dates may be a collector''s schedule. Keep this order?', 'RadioGOLDINdex/OTRR/archive.org order and titles on the 52 dates; Haendiges'' differing titles not used as alternates', 'RadioGOLDINdex/OTRR/archive.org order (3 families); Haendiges order (1 family); dates unknown (load release year 1952-53 only)'),
  ('goldindex:11043', 'airdate differs', 'Haendiges dates his #44 ''Spanish Leave Napoleon'' 1953-05-23 and #45 ''Mutiny on the Flame'' 1953-05-30 (Saturdays); every other date in the run is a Friday and the other sources have 1953-05-22 and 05-29. Read as 05-22 and 05-29 and merged into those slots (his titles there follow his different order)?', 'merged haendiges:h44 into the 1953-05-22 episode and haendiges:h45 into the 1953-05-29 episode', 'merge (one-day slip); keep as separate entries'),
  (null, 'not this show', 'Your folder BBC\BBC Crime\Hornblower [20 of 52] is not this show: its 20 files (68-09-24 to 69-02-04) are The Hornblower Story, BBC Radio 4, 1968-69, John Westbrook. There are no files of the Redgrave series. Make The Hornblower Story its own show?', 'not used for this show', 'new show; leave'),
  (null, 'unplaced recording', 'RadioGOLDINdex 17054 (a new captain aboard the Renown and a court of inquiry; AFRTS rebroadcast) and 23907 (Hornblower impresses 120 men from East India Company ships) are undated, untitled recordings whose plots probably belong to episodes already logged (17054 near ''Planning A Mutiny On The Renown'' / ''Fighting The Spanish On The Renown''; 23907 unclear). Left out of the log. Match them?', 'excluded (not loaded as extra episodes)', 'leave out; match to a logged episode; load as unplaced'),
  ('goldindex:119038', 'title differs', '1952-07-21: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'A Shaky Alliance With El Supremo (spelling: OTRR spells Shaky correctly; same title)', 'Shakey Alliance With El Supremo (weight 3); A Shaky Alliance With El Supremo (weight 2); PRISONER OF THE FRENCH ON THE ''PEEK'' (weight 2)'),
  ('goldindex:119041', 'title differs', '1952-08-11: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Damaged Lydia Heads For Panama (heaviest vote)', 'Damaged Lydia Heads For Panama (weight 3); The Damaged ''Lydia'' sails for Panama (weight 2); EXAM FOR LIEUTENANT (weight 2)'),
  ('goldindex:119047', 'title differs', '1952-10-10: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Spanish Fail To Attack (heaviest vote)', 'Spanish Fail To Attack (weight 4); PLANNING MUTINY ON THE RENOUN (weight 2)'),
  ('goldindex:119048', 'title differs', '1952-10-17: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Horatio Takes On The French Fleet (tie: fuller reading)', 'Horatio Takes On The French Fleet (weight 2); FIRST ATTACT ON HAITI FAILS (weight 2); Takes On The French Fleet (weight 2)'),
  ('goldindex:119051', 'title differs', '1952-11-07: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'The Court Martial Of Barry McCool (tie: fuller reading)', 'The Court Martial Of Barry McCool (weight 2); THE FIGHTING THE SPANISH ON THE RENOUN (weight 2); Courtmartial Of Barry McCool (weight 2)'),
  ('goldindex:119052', 'title differs', '1952-11-14: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'The Capture Of Le Havre (spelling: OTRR spells Le Havre correctly; same title)', 'Capture Of Le Harve (weight 3); The Capture Of Le Havre (weight 2); THE PROMOTED TO CAPTAIN OF THE RETRIBUTION (weight 2)'),
  ('goldindex:119053', 'title differs', '1952-11-21: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'The Acting Governor Of Le Havre (tie: fuller reading)', 'The Acting Governor Of Le Havre (weight 2); HORATIO DEALS WITH A MAD KING (weight 2); Acting Governor Of Le Harve (weight 2)'),
  ('goldindex:119054', 'title differs', '1952-11-28: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Barbara Joins Horatio (heaviest vote)', 'Barbara Joins Horatio (weight 4); HORATIO CAPTURES THE NATIVIDAD (weight 2)'),
  ('goldindex:119055', 'title differs', '1952-12-05: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Napoleon Returns (heaviest vote)', 'Napoleon Returns (weight 4); SHAKEY ALLIANCE WITH EL SUPREMO (weight 2)'),
  ('goldindex:119057', 'title differs', '1952-12-26: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Horatio Meets Marie and Escapes (heaviest vote)', 'Horatio Meets Marie and Escapes (weight 3); DAMAGED LYDIA HEADS FOR PANAMA (weight 2); Meets Marie And Escape (weight 2)'),
  ('goldindex:119062', 'title differs', '1953-01-30: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Chasing The Blanche Fluer (heaviest vote)', 'Chasing The Blanche Fluer (weight 3); Chasing The Blanch Fleur (weight 2); GUERILLA ACTION (weight 2)'),
  ('goldindex:84109', 'title differs', '1953-02-20: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Attack On Fort At Fisher''s Half (heaviest vote)', 'Attack On Fort At Fisher''s Half (weight 3); Attack On Fort On Fishers Half (weight 2); PRISONER IN 1811 (weight 2)'),
  ('goldindex:30556', 'title differs', '1953-04-10: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'A Prisoner Of The French On The Pique (spelling: OTRR''s Pique against Goldin/archive.org''s Peek; same title)', 'Prisoner Of The French On The Peek (weight 3); A Prisoner Of The French On The Pique (weight 2); ALLIANCE WITH RUSSIA (weight 2)'),
  ('goldindex:23903', 'title differs', '1953-05-01: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Exam For Lieutenant (heaviest vote)', 'Exam For Lieutenant (weight 3); Examination For Lieutenant (weight 2); PORT OF RIGA (weight 2)'),
  ('goldindex:23904', 'title differs', '1953-05-08: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Quarantined For The Plague (tie: fuller reading)', 'Quarantined For The Plague (weight 2); DELAYING THE FRENCH (weight 2); Quarantine For Plague (weight 2); Quartined for the Plague (weight 1)'),
  ('goldindex:119066', 'title differs', '1953-05-15: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Chasing The Papillon (spelling: OTRR spells Papillon correctly; same title)', 'Chasing The Papillion (weight 3); Chasing The Papillon (weight 2); FRENCH ARE STOPPED (weight 2)'),
  ('goldindex:119072', 'title differs', '1953-06-12: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Planning A Mutiny On The Renown (spelling: OTRR spells Renown correctly; same title)', 'Planning Mutiny On The Renoun (weight 3); Planning A Mutiny On The Renown (weight 2); COURTMARTIAL OF BERRY MCCOOL (weight 2)'),
  ('goldindex:119073', 'title differs', '1953-06-19: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'The First Attack On Haiti Fails (heaviest vote)', 'The First Attack On Haiti Fails (weight 4); CAPTURE OF LE HARVE (weight 2); First Attact on Haiti Fails (weight 1)'),
  ('goldindex:23905', 'title differs', '1953-06-26: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'The Attack On Haiti Fort (heaviest vote)', 'The Attack On Haiti Fort (weight 4); ACTING GOVERNOR OF LE HARVE (weight 2); Attact on Haiti Fort (weight 1)'),
  ('goldindex:30558', 'title differs', '1953-07-10: which title? The upper-case Haendiges reading belongs to another episode in his order (see the episode-order item); the others are the same title in other words or spellings.', 'Fighting The Spanish On The Renown (spelling: OTRR spells Renown correctly; same title)', 'Fighting The Spanish On The Renoun (weight 3); Fighting The Spanish On The Renown (weight 2); NAPOLEON RETURNS (weight 2)'),
  (null, 'run', 'Dates load as CBS network broadcasts (1952-53 sustainer, per Haendiges'' time slots), but crv''s run for the show has no network and says ''Syndicated''. Add a CBS run? Radio Luxembourg dates are unknown, so ''original airing'' assumes CBS first.', 'Broadcast rows as CBS original airings; run unchanged', 'add CBS run | keep syndicated only');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: Hornblower', v.category, null, v.taken, v.options, v.question
  from hornblower_rv v cross join crv.show s left join hornblower_map m on m.key = v.key
 where s.slug = 'hornblower'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: Hornblower');
do $$ declare missing int; begin
  select count(*) into missing from hornblower_ep x where not exists (select 1 from hornblower_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0123: % episodes did not load', missing; end if;
  select count(*) into missing from hornblower_cr c join hornblower_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0123: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'hornblower', 'V0123 episode log loaded');

commit;
