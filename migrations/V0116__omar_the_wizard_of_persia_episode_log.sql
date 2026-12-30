-- V0116: Omar, the Wizard of Persia episode log, cast and crew (from crv.research)
--
-- 13 episodes (13 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- goldindex, otrr, walter.
-- 0 rows left out, 0 merged (crv.research shows/omar-the-wizard-of-persia/load.json gives each reason).
-- 72 episode credits, 1 new people, 3 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. Nothing is contested. The serial is a syndicated transcription of 13
--   chapters with no titles and no airdates; the only year any source gives is OTRR's 1931 (single-source), so
--   chapters load with release year 1931 at year precision and are numbered by OTRR's chapter number 1-13
--   (RadioGOLDINdex's numbers 1-12 agree; its record numbers do not sort). Omar the Mystic (Mutual 1935-36,
--   Dunning p.528) is kept a separate show although oldtimeradiodownloads equates the two; that and the year are
--   on the review list. All 13 chapters survive (RadioGOLDINdex, OTRR, your files).
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'omar-the-wizard-of-persia' and is_active) then raise exception 'V0116: show omar-the-wizard-of-persia not found'; end if; end $$;

drop table if exists omar_the_wizard_of_persia_src;
create temp table omar_the_wizard_of_persia_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into omar_the_wizard_of_persia_src values
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): Omar, the Wizard of Persia', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('otrdownloads', 'oldtimeradiodownloads.com (RadioGOLDINdex notes): Omar, the Wizard of Persia', 4, 'https://www.oldtimeradiodownloads.com/'),
  ('otrr', 'Old Time Radio Researchers (OTRR) logs and certified sets: Omar, the Wizard of Persia', 4, 'https://www.otrr.org/'),
  ('walter', 'Walter''s collection (D:\OTR): Omar, the Wizard of Persia', 3, null);
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/omar-the-wizard-of-persia).'
  from omar_the_wizard_of_persia_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists omar_the_wizard_of_persia_ep;
create temp table omar_the_wizard_of_persia_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into omar_the_wizard_of_persia_ep values
  ('goldindex:4272', 1, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:4272 otrr:ch01 walter:walter-1'),
  ('goldindex:91283', 2, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91283 otrr:ch02 walter:walter-2'),
  ('goldindex:91284', 3, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91284 otrr:ch03 walter:walter-3'),
  ('goldindex:91285', 4, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91285 otrr:ch04 walter:walter-4'),
  ('goldindex:91286', 5, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91286 otrr:ch05 walter:walter-5'),
  ('goldindex:91287', 6, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91287 otrr:ch06 walter:walter-6'),
  ('goldindex:91288', 7, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91288 otrr:ch07 walter:walter-7'),
  ('goldindex:91289', 8, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91289 otrr:ch08 walter:walter-8'),
  ('goldindex:91290', 9, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91290 otrr:ch09 walter:walter-9'),
  ('goldindex:91291', 10, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91291 otrr:ch10 walter:walter-10'),
  ('goldindex:91292', 11, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91292 otrr:ch11 walter:walter-11'),
  ('goldindex:91293', 12, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'agreed', 'goldindex:91293 otrr:ch12 walter:walter-12'),
  ('otrr:ch13', 13, null, date '1931-01-01', 'year', 1, true, true, null, 'transcription (13 chapters)', null, 'single-source', 'otrr:ch13 walter:walter-13');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "transcription (13 chapters)", "from": "1931-01-01", "to": "1936-12-31", "notes": "Syndicated transcribed serial, 13 chapters of about 15 minutes (RadioGOLDINdex [Syndicated]; OTRR 13). Year unknown: OTRR and file names 1931; oldtimeradiodownloads identifies it with Omar the Mystic (Mutual, 1935-10-07 to 1936-07-10, Tasty Bread, M.H.H. Joachim as Omar: Dunning p.528, a separate entry there). Range spans the claims; no airdates."}]',
       'shows/omar-the-wizard-of-persia/dossier.md', 4, null
  from crv.show s where s.slug = 'omar-the-wizard-of-persia' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'omar-the-wizard-of-persia' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists omar_the_wizard_of_persia_re;
create temp table omar_the_wizard_of_persia_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into omar_the_wizard_of_persia_re values
  ('goldindex:4272', 'transcription (13 chapters)', 1, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91283', 'transcription (13 chapters)', 2, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91284', 'transcription (13 chapters)', 3, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91285', 'transcription (13 chapters)', 4, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91286', 'transcription (13 chapters)', 5, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91287', 'transcription (13 chapters)', 6, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91288', 'transcription (13 chapters)', 7, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91289', 'transcription (13 chapters)', 8, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91290', 'transcription (13 chapters)', 9, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91291', 'transcription (13 chapters)', 10, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91292', 'transcription (13 chapters)', 11, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:91293', 'transcription (13 chapters)', 12, date '1931-01-01', 'year', null, true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('otrr:ch13', 'transcription (13 chapters)', 13, date '1931-01-01', 'year', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1931-01-01": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from omar_the_wizard_of_persia_re r join omar_the_wizard_of_persia_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'omar-the-wizard-of-persia' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join omar_the_wizard_of_persia_ep x on x.key = t.episode_key
            where s.slug = 'omar-the-wizard-of-persia' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists omar_the_wizard_of_persia_map;
create temp table omar_the_wizard_of_persia_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'omar-the-wizard-of-persia' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from omar_the_wizard_of_persia_ep x join omar_the_wizard_of_persia_map m on m.key = x.key cross join crv.show s
 where s.slug = 'omar-the-wizard-of-persia' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists omar_the_wizard_of_persia_np;
create temp table omar_the_wizard_of_persia_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into omar_the_wizard_of_persia_np values
  ('Arthur Hale', 'Arthur', null, 'Hale', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the Omar, the Wizard of Persia research log (V0116).'
  from omar_the_wizard_of_persia_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists omar_the_wizard_of_persia_npid;
create temp table omar_the_wizard_of_persia_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from omar_the_wizard_of_persia_np n;
drop table if exists omar_the_wizard_of_persia_cr;
create temp table omar_the_wizard_of_persia_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into omar_the_wizard_of_persia_cr values
  ('goldindex:91286', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91286', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91286', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91286', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91286', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91286', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91289', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91289', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91289', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91289', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91289', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91289', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91292', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91292', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91292', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91292', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91292', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91292', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:4272', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:4272', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:4272', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:4272', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:4272', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:4272', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91285', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91285', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91285', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91285', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91285', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91285', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91284', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91284', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91284', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91284', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91284', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91284', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91293', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91293', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91293', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91293', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91293', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91293', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91287', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91287', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91287', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91287', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91287', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91287', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91283', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91283', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91283', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91283', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91283', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91283', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91288', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91288', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91288', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91288', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91288', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91288', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91290', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91290', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91290', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91290', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91290', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91290', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]),
  ('goldindex:91291', 14066, 'actor', 1, '{}'::text[]),
  ('goldindex:91291', 4883, 'actor', 2, '{}'::text[]),
  ('goldindex:91291', 4509, 'actor', 3, '{}'::text[]),
  ('goldindex:91291', 15107, 'actor', 4, '{}'::text[]),
  ('goldindex:91291', 15108, 'actor', 5, '{}'::text[]),
  ('goldindex:91291', (select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 6, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from omar_the_wizard_of_persia_cr c join omar_the_wizard_of_persia_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists omar_the_wizard_of_persia_ch;
create temp table omar_the_wizard_of_persia_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from omar_the_wizard_of_persia_cr c join omar_the_wizard_of_persia_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from omar_the_wizard_of_persia_ch x cross join crv.show s where s.slug = 'omar-the-wizard-of-persia'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'omar-the-wizard-of-persia' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from omar_the_wizard_of_persia_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from omar_the_wizard_of_persia_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists omar_the_wizard_of_persia_sc;
create temp table omar_the_wizard_of_persia_sc (person_id bigint, role text, notes text) on commit drop;
insert into omar_the_wizard_of_persia_sc values
  (14066, 'actor', 'As Omar; in 12 logged episodes (1931)'),
  (4883, 'actor', 'In 12 logged episodes (1931)'),
  (4509, 'actor', 'In 12 logged episodes (1931)'),
  (15107, 'actor', 'In 12 logged episodes (1931)'),
  (15108, 'actor', 'In 12 logged episodes (1931)'),
  ((select person_id from omar_the_wizard_of_persia_npid where full_name = 'Arthur Hale'), 'announcer', 'In 12 logged episodes (1931)');
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from omar_the_wizard_of_persia_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'omar-the-wizard-of-persia' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join omar_the_wizard_of_persia_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from omar_the_wizard_of_persia_ep x join omar_the_wizard_of_persia_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists omar_the_wizard_of_persia_rv;
create temp table omar_the_wizard_of_persia_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into omar_the_wizard_of_persia_rv values
  (null, 'run', 'Year and network: OTRR and your file names say 1931; oldtimeradiodownloads says this is Omar the Mystic (Mutual, 1935-10-07 to 1936-07-10, Tasty Bread), which Dunning p.528 lists separately (M.H.H. Joachim as Omar, Ethel Everett as Zaidda, ''a Chandu, the Magician offshoot''). Same cast names (Joachim, Everett). Same show, or a transcribed serial with an overlapping cast?', 'separate show; 13 chapters loaded with release year 1931 (OTRR only, year precision); Omar the Mystic not merged', 'separate, 1931 (OTRR, file names); same as Omar the Mystic, 1935-36 (oldtimeradiodownloads); separate, year unknown'),
  (null, 'person name', 'M.H. Joachim (oldtimeradiodownloads) and Maurice H. H. Joachim (RadioGOLDINdex) = Maurice Joachim on file (14066)? Initials only; treated as the same person, no alias added.', 'both mapped to 14066 Maurice Joachim', 'same person; different person'),
  (null, 'date', 'Release year: 1931 rests on OTRR and file names only; the saved section244 blog says the series was created in 1934.', '1931 (year precision)', '1931 | 1934 | unknown');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: Omar, the Wizard of Persia', v.category, null, v.taken, v.options, v.question
  from omar_the_wizard_of_persia_rv v cross join crv.show s left join omar_the_wizard_of_persia_map m on m.key = v.key
 where s.slug = 'omar-the-wizard-of-persia'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: Omar, the Wizard of Persia');
do $$ declare missing int; begin
  select count(*) into missing from omar_the_wizard_of_persia_ep x where not exists (select 1 from omar_the_wizard_of_persia_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0116: % episodes did not load', missing; end if;
  select count(*) into missing from omar_the_wizard_of_persia_cr c join omar_the_wizard_of_persia_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0116: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'omar-the-wizard-of-persia', 'V0116 episode log loaded');

commit;
