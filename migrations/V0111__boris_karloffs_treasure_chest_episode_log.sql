-- V0111: Boris Karloff's Treasure Chest episode log, cast and crew (from crv.research)
--
-- 2 episodes (2 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- goldindex, haendiges, walter.
-- 0 rows left out, 0 merged (crv.research shows/boris-karloffs-treasure-chest/load.json gives each reason).
-- 10 episode credits, 1 new people, 3 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. Nothing is contested by vote (RadioGOLDINdex gives no titles, so Haendiges'
--   one title stands alone). Both known recordings load as dated episodes; Haendiges' title 'BURL IVES' for
--   1950-10-01 is loaded in normal capitals but sits oddly with RadioGOLDINdex, which puts the Burl Ives record on
--   1950-11-26, so it goes on the review list. Walter's file name 'Johnny Appleseed' is survival evidence only and
--   is not used as a title.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'boris-karloffs-treasure-chest' and is_active) then raise exception 'V0111: show boris-karloffs-treasure-chest not found'; end if; end $$;

drop table if exists boris_karloffs_treasure_chest_src;
create temp table boris_karloffs_treasure_chest_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into boris_karloffs_treasure_chest_src values
  ('goldindex', 'RadioGOLDINdex (J. David Goldin, UMKC): Boris Karloff''s Treasure Chest', 4, 'https://radiogoldin.library.umkc.edu/'),
  ('haendiges', 'Jerry Haendiges Vintage Radio Logs (otrsite.com): Boris Karloff''s Treasure Chest', 4, 'https://www.otrsite.com/logs/'),
  ('walter', 'Walter''s collection (D:\OTR): Boris Karloff''s Treasure Chest', 3, null);
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/boris-karloffs-treasure-chest).'
  from boris_karloffs_treasure_chest_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists boris_karloffs_treasure_chest_ep;
create temp table boris_karloffs_treasure_chest_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into boris_karloffs_treasure_chest_ep values
  ('goldindex:63850', 1, 'Burl Ives', date '1950-10-01', 'day', 1, true, false, date '1950-10-01', '1950-51 WNEW New York', null, 'agreed', 'goldindex:63850 haendiges:3-1950-10-01'),
  ('goldindex:66803', 2, null, date '1950-11-26', 'day', 1, true, false, date '1950-11-26', '1950-51 WNEW New York', null, 'single-source', 'goldindex:66803 walter:walter-1950-11-26 Johnny Appleseed');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Children'), 'loaded', '[{"label": "1950-51 WNEW New York", "from": "1950-09-01", "to": "1951-12-31", "notes": "Sundays 7:00-7:30 pm, sustained, WNEW New York (Haendiges). Start date inferred: Haendiges numbers the 1950-10-01 show as episode 3, which puts the first show about 1950-09-17. End date unknown; range is a guess to be narrowed."}]',
       'shows/boris-karloffs-treasure-chest/dossier.md', 3, 'Local New York station show, not a network broadcast: newspaper listings outside New York prove nothing. Walter has one file in D:\OTR\Shows\Large Format Files\Boris Karloff''s Treasure Chest (1950-11-26 Johnny Appleseed).'
  from crv.show s where s.slug = 'boris-karloffs-treasure-chest' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'boris-karloffs-treasure-chest' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists boris_karloffs_treasure_chest_re;
create temp table boris_karloffs_treasure_chest_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into boris_karloffs_treasure_chest_re values
  ('goldindex:63850', '1950-51 WNEW New York', 1, date '1950-10-01', 'day', 'Burl Ives', true, '{"status": "agreed"}'::jsonb, '{"air_date": {"1950-10-01": 4}, "title": {"BURL IVES": 2}}'::jsonb, '{}'::jsonb, 'agreed'),
  ('goldindex:66803', '1950-51 WNEW New York', 2, date '1950-11-26', 'day', null, true, '{"status": "single-source"}'::jsonb, '{"air_date": {"1950-11-26": 2}, "title": {}}'::jsonb, '{}'::jsonb, 'single-source');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from boris_karloffs_treasure_chest_re r join boris_karloffs_treasure_chest_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'boris-karloffs-treasure-chest' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join boris_karloffs_treasure_chest_ep x on x.key = t.episode_key
            where s.slug = 'boris-karloffs-treasure-chest' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists boris_karloffs_treasure_chest_map;
create temp table boris_karloffs_treasure_chest_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'boris-karloffs-treasure-chest' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from boris_karloffs_treasure_chest_ep x join boris_karloffs_treasure_chest_map m on m.key = x.key cross join crv.show s
 where s.slug = 'boris-karloffs-treasure-chest' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists boris_karloffs_treasure_chest_np;
create temp table boris_karloffs_treasure_chest_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into boris_karloffs_treasure_chest_np values
  ('Richard Pack', 'Richard', null, 'Pack', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the Boris Karloff''s Treasure Chest research log (V0111).'
  from boris_karloffs_treasure_chest_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists boris_karloffs_treasure_chest_npid;
create temp table boris_karloffs_treasure_chest_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from boris_karloffs_treasure_chest_np n;
drop table if exists boris_karloffs_treasure_chest_cr;
create temp table boris_karloffs_treasure_chest_cr (key text, person_id bigint, role text, billing smallint, chars text[]) on commit drop;
insert into boris_karloffs_treasure_chest_cr values
  ('goldindex:66803', 1293, 'actor', 1, '{}'::text[]),
  ('goldindex:66803', 14783, 'director', 2, '{}'::text[]),
  ('goldindex:66803', (select person_id from boris_karloffs_treasure_chest_npid where full_name = 'Richard Pack'), 'producer', 3, '{}'::text[]),
  ('goldindex:66803', 14784, 'writer', 4, '{}'::text[]),
  ('goldindex:66803', 14785, 'music', 5, '{}'::text[]),
  ('goldindex:63850', 1293, 'actor', 1, '{}'::text[]),
  ('goldindex:63850', 14785, 'music', 2, '{}'::text[]),
  ('goldindex:63850', 14783, 'director', 3, '{}'::text[]),
  ('goldindex:63850', (select person_id from boris_karloffs_treasure_chest_npid where full_name = 'Richard Pack'), 'producer', 4, '{}'::text[]),
  ('goldindex:63850', 14784, 'writer', 5, '{}'::text[]);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_confirmed, notes)
select m.episode_id, c.person_id, r.role_id, c.billing, true, null
  from boris_karloffs_treasure_chest_cr c join boris_karloffs_treasure_chest_map m on m.key = c.key join crv.credit_role r on r.code = c.role
 where c.person_id is not null
   and not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id);
drop table if exists boris_karloffs_treasure_chest_ch;
create temp table boris_karloffs_treasure_chest_ch on commit drop as
select distinct m.episode_id, c.person_id, unnest(c.chars) as ch from boris_karloffs_treasure_chest_cr c join boris_karloffs_treasure_chest_map m on m.key = c.key where c.role = 'actor' and c.person_id is not null and cardinality(c.chars) > 0;
insert into crv.show_character (show_id, character_name)
select distinct s.show_id, x.ch from boris_karloffs_treasure_chest_ch x cross join crv.show s where s.slug = 'boris-karloffs-treasure-chest'
   and not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(x.ch) and c.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select distinct on (x.episode_id, lower(x.ch)) x.episode_id,
       (select c.character_id from crv.show_character c join crv.show s on s.show_id = c.show_id where s.slug = 'boris-karloffs-treasure-chest' and lower(c.character_name) = lower(x.ch) and c.is_active order by c.character_id limit 1), x.ch
  from boris_karloffs_treasure_chest_ch x
 where not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active)
   and not exists (select 1 from crv.episode_character ec join crv.show_character c on c.character_id = ec.character_id
                    where ec.episode_id = x.episode_id and lower(c.character_name) = lower(x.ch) and ec.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select distinct ec2.credit_id, ec.episode_character_id
  from boris_karloffs_treasure_chest_ch x join crv.episode_credit ec2 on ec2.episode_id = x.episode_id and ec2.person_id = x.person_id and ec2.role_id = 1 and ec2.is_active
  join crv.episode_character ec on ec.episode_id = x.episode_id and lower(ec.name_used) = lower(x.ch) and ec.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = ec2.credit_id and cc.episode_character_id = ec.episode_character_id and cc.is_active);
drop table if exists boris_karloffs_treasure_chest_sc;
create temp table boris_karloffs_treasure_chest_sc (person_id bigint, role text, notes text) on commit drop;
insert into boris_karloffs_treasure_chest_sc values
  (1293, 'actor', 'In 2 logged episodes (1950)'),
  (14783, 'director', 'In 2 logged episodes (1950)'),
  ((select person_id from boris_karloffs_treasure_chest_npid where full_name = 'Richard Pack'), 'producer', 'In 2 logged episodes (1950)'),
  (14784, 'writer', 'In 2 logged episodes (1950)'),
  (14785, 'music', 'In 2 logged episodes (1950)');
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from boris_karloffs_treasure_chest_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'boris-karloffs-treasure-chest' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join boris_karloffs_treasure_chest_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from boris_karloffs_treasure_chest_ep x join boris_karloffs_treasure_chest_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists boris_karloffs_treasure_chest_rv;
create temp table boris_karloffs_treasure_chest_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into boris_karloffs_treasure_chest_rv values
  ('goldindex:63850', 'title differs', 'Haendiges titles the 1950-10-01 show ''BURL IVES'', but RadioGOLDINdex describes 10-01 as ''The Duck'', cricket and ''Casey at the Bat'', and puts Burl Ives'' ''Blue Tailed Fly'' on 1950-11-26. Keep the title?', 'Burl Ives (Haendiges), on 1950-10-01', 'Burl Ives on 10-01 (Haendiges); no title on 10-01, Burl Ives belongs to 11-26 (RadioGOLDINdex plots)'),
  (null, 'uncertain credit', 'RadioGOLDINdex credits ''Richard Pack (? producer)'' with its own question mark. Load him as producer?', 'new person Richard Pack, producer', 'producer; leave out (RadioGOLDINdex)'),
  (null, 'role', 'Mort Levin is credited for ''continuity'' (RadioGOLDINdex); loaded as Writer. OK?', 'writer', 'writer; drop');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: Boris Karloff''s Treasure Chest', v.category, null, v.taken, v.options, v.question
  from boris_karloffs_treasure_chest_rv v cross join crv.show s left join boris_karloffs_treasure_chest_map m on m.key = v.key
 where s.slug = 'boris-karloffs-treasure-chest'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: Boris Karloff''s Treasure Chest');
do $$ declare missing int; begin
  select count(*) into missing from boris_karloffs_treasure_chest_ep x where not exists (select 1 from boris_karloffs_treasure_chest_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0111: % episodes did not load', missing; end if;
  select count(*) into missing from boris_karloffs_treasure_chest_cr c join boris_karloffs_treasure_chest_map m on m.key = c.key join crv.credit_role r on r.code = c.role
   where c.person_id is null or not exists (select 1 from crv.episode_credit x where x.episode_id = m.episode_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
  if missing > 0 then raise exception 'V0111: % episode credits did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'boris-karloffs-treasure-chest', 'V0111 episode log loaded');

commit;
