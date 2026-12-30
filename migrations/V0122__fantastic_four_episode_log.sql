-- V0122: The Fantastic Four episode log, cast and crew (from crv.research)
--
-- 13 episodes (13 numbered) resolved by the research pipeline (crv.db docs/RESEARCH.md section 10) from
-- archive-org, walter.
-- 0 rows left out, 0 merged (crv.research shows/fantastic-four/load.json gives each reason).
-- 0 episode credits, 1 new people, 5 questions for Walter in migrate.review.
-- Walter, 2026-12-29: "load what we have". Contested facts are loaded with the default below and listed for review.
--   Walter said to load what we have. One titling source only (the archive.org uploads Mark Evanier links, tracks
--   01/13-13/13), so nothing is contested: its 13 titles and its order are loaded. The show was a 1975 syndicated
--   release (Wikipedia citing Marvel Age #100; Evanier) and no saved source gives a station, network or airdate,
--   so every episode carries release year 1975 only (Walter's rule for syndicated shows) and is numbered in the
--   archive.org track order. An episode is one adventure (five five-minute segments), not a segment. crv's ABC
--   network is not supported by any source and is on the review list, not changed here.
-- Syndicated runs carry a release year only. Adds only what is missing: safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$ begin if not exists (select 1 from crv.show where slug = 'fantastic-four' and is_active) then raise exception 'V0122: show fantastic-four not found'; end if; end $$;

drop table if exists fantastic_four_src;
create temp table fantastic_four_src (key text primary key, title text, type_id smallint, url text) on commit drop;
insert into fantastic_four_src values
  ('archive-org', 'Internet Archive (archive.org) collector uploads: The Fantastic Four', 4, 'https://archive.org/'),
  ('newsfromme', 'Mark Evanier, News From ME (newsfromme.com): The Fantastic Four', 4, 'https://www.newsfromme.com/'),
  ('walter', 'Walter''s collection (D:\OTR): The Fantastic Four', 3, null),
  ('wikipedia', 'Wikipedia: The Fantastic Four', 4, 'https://en.wikipedia.org/');
insert into crv.reference_source (source_type_id, title, url, accessed_on, notes)
select s.type_id, s.title, s.url, date '2026-12-20', 'Research pipeline (crv.research shows/fantastic-four).'
  from fantastic_four_src s where not exists (select 1 from crv.reference_source r where r.title = s.title and r.is_active);

drop table if exists fantastic_four_ep;
create temp table fantastic_four_ep (key text primary key, n int, title text, released date, prec text, kind smallint, survives boolean, synd boolean, aired date, run text, notes text, status text, sources text) on commit drop;
insert into fantastic_four_ep values
  ('archive-org:ia-1', 1, 'Meets the Moleman', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-1 walter:walter-1'),
  ('archive-org:ia-2', 2, 'Menace of the Miracleman', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-2 walter:walter-2'),
  ('archive-org:ia-3', 3, 'Coming of the Submariner', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-3 walter:walter-3'),
  ('archive-org:ia-4', 4, 'Dreaded Doctor Doom', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-4'),
  ('archive-org:ia-5', 5, 'Prisoners of the Puppetmaster', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-5 walter:walter-5'),
  ('archive-org:ia-6', 6, 'Meet the Incredible Hulk', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-6 walter:walter-6'),
  ('archive-org:ia-7', 7, 'Spell of the Hate Monger', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-7 walter:walter-7'),
  ('archive-org:ia-8', 8, 'Return of Doctor Doom', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-8 walter:walter-8'),
  ('archive-org:ia-9', 9, 'In the Clutches of Doctor Doom', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-9 walter:walter-9'),
  ('archive-org:ia-10', 10, 'Super Skrull Walks Among Us', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-10 walter:walter-10'),
  ('archive-org:ia-11', 11, 'At The Mercy Of Rama Tut', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-11 walter:walter-11'),
  ('archive-org:ia-12', 12, 'Menace Of The Red Ghost', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-12 walter:walter-12'),
  ('archive-org:ia-13', 13, 'Submariner Strikes', date '1975-01-01', 'year', 1, true, true, null, '1975 syndication', null, 'single-source', 'archive-org:ia-13 walter:walter-13');
insert into research.study (show_id, genre_id, status, boundaries, dossier_path, sources_found, notes)
select s.show_id, (select genre_id from crv.genre where genre_name = 'Adventure'), 'loaded', '[{"label": "1975 syndication", "from": "1975-01-01", "to": "1975-12-31", "notes": "Syndicated: release year only, no airdates. Wikipedia: packaged in five-minute segments, five segments to a complete adventure; Stan Lee narrated; scripts taken almost verbatim from the comics."}]',
       'shows/fantastic-four/dossier.md', 4, 'Syndicated 1975 radio adaptation of the early Lee/Kirby comics, made under a deal Marvel struck in 1975 (Evanier); Stan Lee narrates. Release year only, no airdates or stations in any saved source. 13 episodes (Evanier: ''thirteen episodes were released''; archive.org tracks 01/13-13/13), each made of five-minute segments, five to an adventure (Wikipedia citing Marvel Age #100). Adapter unknown (Evanier). RadioGOLDINdex: no records for ''Fantastic Four'' or ''Fantastic 4''. Not this show: the Power Records and Golden Records book-and-record sets, the BBC Spider-Man radio serial.'
  from crv.show s where s.slug = 'fantastic-four' and not exists (select 1 from research.study t where t.show_id = s.show_id);
update research.study t set status = 'loaded', updated_at = now() from crv.show s where s.slug = 'fantastic-four' and t.show_id = s.show_id and t.status is distinct from 'loaded';
drop table if exists fantastic_four_re;
create temp table fantastic_four_re (key text primary key, run text, seq int, air date, prec text, title text, survives boolean, conf jsonb, votes jsonb, dissent jsonb, status text) on commit drop;
insert into fantastic_four_re values
  ('archive-org:ia-1', '1975 syndication', 1, date '1975-01-01', 'year', 'Meets the Moleman', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Meets the Moleman": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-2', '1975 syndication', 2, date '1975-01-01', 'year', 'Menace of the Miracleman', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Menace of the Miracleman": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-3', '1975 syndication', 3, date '1975-01-01', 'year', 'Coming of the Submariner', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Coming of the Submariner": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-4', '1975 syndication', 4, date '1975-01-01', 'year', 'Dreaded Doctor Doom', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Dreaded Doctor Doom": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-5', '1975 syndication', 5, date '1975-01-01', 'year', 'Prisoners of the Puppetmaster', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Prisoners of the Puppetmaster": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-6', '1975 syndication', 6, date '1975-01-01', 'year', 'Meet the Incredible Hulk', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Meet the Incredible Hulk": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-7', '1975 syndication', 7, date '1975-01-01', 'year', 'Spell of the Hate Monger', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Spell of the Hate Monger": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-8', '1975 syndication', 8, date '1975-01-01', 'year', 'Return of Doctor Doom', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Return of Doctor Doom": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-9', '1975 syndication', 9, date '1975-01-01', 'year', 'In the Clutches of Doctor Doom', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"In the Clutches of Doctor Doom": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-10', '1975 syndication', 10, date '1975-01-01', 'year', 'Super Skrull Walks Among Us', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Super Skrull Walks Among Us": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-11', '1975 syndication', 11, date '1975-01-01', 'year', 'At The Mercy Of Rama Tut', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"At The Mercy Of Rama Tut": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-12', '1975 syndication', 12, date '1975-01-01', 'year', 'Menace Of The Red Ghost', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Menace Of The Red Ghost": 1}}'::jsonb, '{}'::jsonb, 'single-source'),
  ('archive-org:ia-13', '1975 syndication', 13, date '1975-01-01', 'year', 'Submariner Strikes', true, '{"status": "single-source"}'::jsonb, '{"air_date": {}, "title": {"Submariner Strikes": 1}}'::jsonb, '{}'::jsonb, 'single-source');
insert into research.episode (show_id, episode_key, run_label, seq, air_date, air_date_precision, title, survives, confidence, votes, dissent, status, crv_episode_id)
select s.show_id, r.key, r.run, r.seq, r.air, r.prec, r.title, r.survives, r.conf, r.votes, r.dissent, r.status,
       (select e.episode_id from crv.episode e where e.show_id = s.show_id and e.is_active and x.n is not null and e.episode_number = x.n limit 1)
  from fantastic_four_re r join fantastic_four_ep x on x.key = r.key cross join crv.show s
 where s.slug = 'fantastic-four' and not exists (select 1 from research.episode t where t.show_id = s.show_id and t.episode_key = r.key);
-- new episodes: one insert per research row, so each is linked back by its own key
do $ld$
declare r record; v int;
begin
  for r in select t.show_id, t.episode_key, x.* from research.episode t join crv.show s on s.show_id = t.show_id join fantastic_four_ep x on x.key = t.episode_key
            where s.slug = 'fantastic-four' and t.crv_episode_id is null order by x.n nulls last, x.released nulls last, x.key loop
    insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, survives, notes)
    values (r.show_id, r.n, case when r.n is null then 'unknown' else 'assigned' end, r.title, r.released, r.prec, r.kind, r.survives, r.notes)
    returning episode_id into v;
    update research.episode set crv_episode_id = v where show_id = r.show_id and episode_key = r.episode_key;
  end loop;
end $ld$;
drop table if exists fantastic_four_map;
create temp table fantastic_four_map on commit drop as
select r.episode_key as key, r.crv_episode_id as episode_id from research.episode r join crv.show s on s.show_id = r.show_id where s.slug = 'fantastic-four' and r.crv_episode_id is not null;
insert into crv.broadcast (show_id, episode_id, air_date, status, airing_type)
select s.show_id, m.episode_id, x.aired, 'aired', 'original'
  from fantastic_four_ep x join fantastic_four_map m on m.key = x.key cross join crv.show s
 where s.slug = 'fantastic-four' and x.aired is not null
   and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.aired);
drop table if exists fantastic_four_np;
create temp table fantastic_four_np (full_name text, given text, middle text, family text, suffix text) on commit drop;
insert into fantastic_four_np values
  ('Jack Kirby', 'Jack', null, 'Kirby', null);
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select n.full_name, n.given, n.middle, n.family, n.suffix, 'Added from the The Fantastic Four research log (V0122).'
  from fantastic_four_np n where not exists (select 1 from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active)
   and not exists (select 1 from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active);
drop table if exists fantastic_four_npid;
create temp table fantastic_four_npid on commit drop as
select n.full_name, coalesce((select p.person_id from crv.person p where lower(p.full_name) = lower(n.full_name) and p.is_active order by p.person_id limit 1),
                             (select a.person_id from crv.person_alias a where lower(a.alias_name) = lower(n.full_name) and a.is_active order by a.person_id limit 1)) person_id
  from fantastic_four_np n;
drop table if exists fantastic_four_sc;
create temp table fantastic_four_sc (person_id bigint, role text, notes text) on commit drop;
insert into fantastic_four_sc values
  (15099, 'actor', 'As Mr. Fantastic, Reed Richards'),
  (624, 'actor', 'As The Invisible Girl, Sue Storm'),
  (15100, 'actor', 'As The Thing, Ben Grimm'),
  (15101, 'actor', 'As The Human Torch, Human Torch'),
  (15102, 'actor', 'As Doctor Doom'),
  (15098, 'narrator', null),
  (15098, 'author', null),
  ((select person_id from fantastic_four_npid where full_name = 'Jack Kirby'), 'author', null);
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, c.person_id, r.role_id, c.notes
  from fantastic_four_sc c join crv.credit_role r on r.code = c.role cross join crv.show s
 where s.slug = 'fantastic-four' and c.person_id is not null
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = c.person_id and x.role_id = r.role_id and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select c.source_id, 'episode', c.episode_id::text, null, c.locator, c.confidence, null
  from (select (select r.source_id from crv.reference_source r join fantastic_four_src s on s.title = r.title where s.key = split_part(src, ':', 1) and r.is_active order by r.source_id limit 1) as source_id,
               m.episode_id, string_agg(src, ' ' order by src) as locator,
               min(case x.status when 'agreed' then 'probable' when 'majority' then 'probable' when 'contested' then 'disputed' else 'possible' end) as confidence
          from fantastic_four_ep x join fantastic_four_map m on m.key = x.key cross join lateral unnest(string_to_array(x.sources, ' ')) as src
         group by 1, 2) c
 where c.source_id is not null
   and not exists (select 1 from crv.citation y where y.source_id = c.source_id and y.table_name = 'episode' and y.record_id = c.episode_id::text and y.column_name is null and y.is_active);
drop table if exists fantastic_four_rv;
create temp table fantastic_four_rv (key text, category text, question text, taken text, options text) on commit drop;
insert into fantastic_four_rv values
  (null, 'episode unit', 'Wikipedia (citing Marvel Age #100) says the show was packaged in five-minute segments, five to an adventure; Evanier says thirteen episodes were released; the files are 13 adventures of 18-24 minutes. Log 13 adventures rather than 65 segments?', '13 episodes, one per adventure', '13 adventures (archive.org; Evanier); 65 segments (Wikipedia''s format description)'),
  (null, 'single-source titles', 'All 13 titles and their order rest on one compiler-unknown source (archive.org FantasticFour-10Episodes / -3Episodes, linked by Evanier). Your file says ''Meet the Moleman'' where archive.org says ''Meets the Moleman''. Accept the archive.org titles?', 'archive.org titles and track order', 'accept; wait for a better source'),
  ('archive-org:ia-7', 'survival note', 'Your collection lacks episode 4 (Dreaded Doctor Doom) and has only a 56-second fragment of episode 7 (Spell of the Hate Monger); archive.org has both complete (18 and 22 min). Loaded as surviving. Fetch complete copies?', 'both marked surviving (archive.org copies)', 'note only; fetch the archive.org copies'),
  (null, 'network differs', 'crv''s run says American Broadcasting Company, but no saved source names a network: Wikipedia and Evanier describe a 1975 syndicated release under a Marvel deal. Change the run to Syndicated, 1975?', 'episodes loaded as syndicated (release year 1975); crv''s run left as it is', 'Syndicated 1975 (Wikipedia; Evanier); keep ABC (crv, no source)'),
  (null, 'possible duplicate person', 'Bob Maxwell (15099, Reed Richards, credited only here) might be the New York radio actor Robert Maxwell (535, CBS Radio Mystery Theater 1974-82). Nothing saved says so; inference from era and place only. Merge or keep apart?', 'kept apart; credits go to Bob Maxwell 15099', 'keep apart; merge 15099 into 535');
insert into migrate.review (show_id, episode_id, source_title, category, field, db_value, source_value, note)
select s.show_id, m.episode_id, 'crv.research: The Fantastic Four', v.category, null, v.taken, v.options, v.question
  from fantastic_four_rv v cross join crv.show s left join fantastic_four_map m on m.key = v.key
 where s.slug = 'fantastic-four'
   and not exists (select 1 from migrate.review r where r.show_id = s.show_id and r.note is not distinct from v.question
                   and r.episode_id is not distinct from m.episode_id and r.source_title = 'crv.research: The Fantastic Four');
do $$ declare missing int; begin
  select count(*) into missing from fantastic_four_ep x where not exists (select 1 from fantastic_four_map m where m.key = x.key);
  if missing > 0 then raise exception 'V0122: % episodes did not load', missing; end if;
end $$;

select crv.queue_rebuild('show', 'fantastic-four', 'V0122 episode log loaded');

commit;
