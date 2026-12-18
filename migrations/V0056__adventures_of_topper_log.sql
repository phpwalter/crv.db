-- V0056: The Adventures of Topper (adventures-of-topper): episode log, characters and sources
--
-- Walter (2026-12-18): build out the Topper show page; load all 15 Thursdays; "Telephone Repairman"
-- aired July 12, 1945; add the main characters.
--
-- The run: NBC, Thursdays 8:30 p.m. ET, June 7 - September 13, 1945, a summer replacement for Dinah
-- Shore's program (15 broadcasts). One episode per Thursday, numbered 1-15 in date order (assigned).
-- Sources:
--   RadioGOLDINdex: July 5, August 16, August 30, September 6 (synopses, credits; Walter's Topper-Log.doc)
--   thornesmith.net: six surviving titles with dates
--   Wikipedia: run, characters and the actors who played them
--   Variety, June 13, 1945 review: day and time, writer, director, principals
-- Where they disagree (flagged in each episode's notes):
--   * "Malvena Hires a Psychiatrist": thornesmith.net puts it on July 19; OTRCAT and other collector
--     lists give it to July 5, RadioGOLDINdex's psychiatrist story. Kept as July 5's other title;
--     July 19 is untitled.
--   * "Topper Pretends to Be Dead": thornesmith.net, August 3 (a Friday); RadioGOLDINdex tells that
--     story on August 30, "Malvena's Mother Visits". Kept as August 30's other title.
--   * Wikipedia says 13 episodes; the run has 15 Thursdays, as other sources say.
-- Untitled weeks have no title and unknown survival. Characters are linked to actors only where a
-- source names both on that broadcast. Spelling: Malvena (Wikipedia), Kerby (Thorne Smith's novels;
-- RadioGOLDINdex has "Kirbys").
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

-- ---------------------------------------------------------------- show
update crv.show
   set format_id = (select format_id from crv.show_format where format_name = 'Series'),
       episodes_produced = 15
 where slug = 'adventures-of-topper' and (format_id is distinct from (select format_id from crv.show_format where format_name = 'Series') or episodes_produced is distinct from 15);

-- ---------------------------------------------------------------- sources
insert into crv.reference_source (source_type_id, title, url, accessed_on)
select t.type_id, t.title, t.url, date '2026-12-18'
  from (values
    (4::smallint, 'thornesmith.net: The Adventures of Topper', 'https://www.thornesmith.net/Adventures-of-Topper.html'),
    (4::smallint, 'en.wikipedia.org: The Adventures of Topper', 'https://en.wikipedia.org/wiki/The_Adventures_of_Topper'),
    (6::smallint, 'Variety, June 13, 1945: radio review, "The Adventures of Topper"', 'https://lantern.mediahist.org/catalog/variety158-1945-06_0085')
  ) as t(type_id, title, url)
 where not exists (select 1 from crv.reference_source r where r.title = t.title);

-- ---------------------------------------------------------------- episodes
drop table if exists _tp;
create temp table _tp (num int, air date, title text, synopsis text, survives boolean, notes text, alts text[]) on commit drop;
insert into _tp values
 ( 1, '1945-06-07', null, null, null, 'The premiere.', null),
 ( 2, '1945-06-14', null, null, null, null, null),
 ( 3, '1945-06-21', null, null, null, null, null),
 ( 4, '1945-06-28', null, null, null, null, null),
 ( 5, '1945-07-05', 'The Psychiatrists',
   'Topper is observed by two psychiatrists who think he is crazy.', true,
   'Sponsored by Post Toasties and Maxwell House Coffee. Used in "The Great Radio Comedians" #3. thornesmith.net lists "Malveena Hires a Psychiatrist" separately on July 19; OTRCAT and other collector lists give that title to this broadcast.',
   array['Malvena Hires a Psychiatrist', 'Topper and the Psychiatrist']),
 ( 6, '1945-07-12', 'Telephone Repairman', null, true,
   'Date from thornesmith.net. One collector site calls the July 5 broadcast "Telephone Repairman".', null),
 ( 7, '1945-07-19', null, null, null,
   'thornesmith.net lists "Malveena Hires a Psychiatrist" on this date; other lists give that title to July 5.', null),
 ( 8, '1945-07-26', null, null, null, null, null),
 ( 9, '1945-08-02', null, null, null,
   'thornesmith.net lists "Topper Pretends to Be Dead" on August 3, 1945 (a Friday); RadioGOLDINdex tells that story on August 30.', null),
 (10, '1945-08-09', null, null, null, null, null),
 (11, '1945-08-16', null, null, true,
   'Sponsored by Post Toasties. Only the first 15 minutes survive (RadioGOLDINdex).', null),
 (12, '1945-08-23', null, null, null, null, null),
 (13, '1945-08-30', 'Malvena''s Mother Visits',
   'Topper pretends to be dead so he can escape a visit from his mother-in-law.', true,
   'Sponsored by Post Toasties and Maxwell House Coffee. Used in "The Great Radio Comedians" #3.',
   array['Topper Pretends to Be Dead', 'Topper''s Mother-in-Law Visits']),
 (14, '1945-09-06', 'Rajah, the Mystic',
   'Topper is persuaded to visit a spiritualist to help get rid of the Kerbys.', true,
   'Sponsored by Post Toasties and Maxwell House Coffee.',
   array['Topper and the Spiritualist', 'Rajah']),
 (15, '1945-09-13', null, null, null, 'The last broadcast.', null);

insert into crv.episode (show_id, episode_number, number_status, title, synopsis, released, released_precision, kind_id, survives, runtime_minutes, notes)
select s.show_id, t.num, 'assigned', t.title, t.synopsis, t.air, 'day', 1, t.survives, 30, t.notes
  from _tp t cross join crv.show s
 where s.slug = 'adventures-of-topper'
   and not exists (select 1 from crv.episode e where e.show_id = s.show_id and e.episode_number = t.num);

drop table if exists _tpe;
create temp table _tpe on commit drop as
select t.*, e.episode_id, e.show_id
  from _tp t join crv.episode e on e.episode_number = t.num and e.is_active
  join crv.show s on s.show_id = e.show_id and s.slug = 'adventures-of-topper';

insert into crv.episode_title (episode_id, title, title_type_id)
select x.episode_id, a.alt, 1
  from _tpe x cross join lateral unnest(x.alts) as a(alt)
 where not exists (select 1 from crv.episode_title et where et.episode_id = x.episode_id and et.title = a.alt);

insert into crv.broadcast (show_id, episode_id, air_date, air_time, air_time_zone, network_id, status, airing_type, airing_type_is_auto)
select x.show_id, x.episode_id, x.air, time '20:30', 'ET', (select network_id from crv.network where lower(network_name) = 'nbc'), 'aired', 'original', false
  from _tpe x
 where not exists (select 1 from crv.broadcast b where b.episode_id = x.episode_id and b.is_active);

-- ---------------------------------------------------------------- credits (only where a source names them)
drop table if exists _tpc;
create temp table _tpc (num int, person text, role text, billing int, character text) on commit drop;
insert into _tpc values
 ( 5, 'roland-young', 'actor', 1, 'Cosmo Topper'),
 ( 5, 'hope-emerson', 'actor', 2, 'Malvena Topper'),
 ( 5, 'frances-chaney', 'actor', 3, 'Marion Kerby'),
 ( 5, 'paul-mann', 'actor', 4, 'George Kerby'),
 (11, 'roland-young', 'actor', 1, 'Cosmo Topper'),
 (13, 'roland-young', 'actor', 1, 'Cosmo Topper'),
 (13, 'richard-kollmar', 'announcer', null, null),
 (14, 'roland-young', 'actor', 1, 'Cosmo Topper'),
 (14, 'hope-emerson', 'actor', 2, 'Malvena Topper'),
 (14, 'tony-barrett', 'actor', 3, null),
 (14, 'frances-chaney', 'actor', 4, 'Marion Kerby'),
 (14, 'stanley-wolf', 'writer', null, null),
 (14, 'thorne-smith', 'author', null, null),
 (14, 'kirby-hawkes', 'producer', null, null),
 (14, 'kirby-hawkes', 'director', null, null),
 (14, 'ron-rawson', 'announcer', null, null);

insert into crv.episode_credit (episode_id, person_id, role_id, billing_order)
select x.episode_id, p.person_id, r.role_id, c.billing
  from _tpc c
  join _tpe x on x.num = c.num
  join crv.person p on p.slug = c.person and p.is_active
  join crv.credit_role r on r.code = c.role
 where not exists (select 1 from crv.episode_credit ec where ec.episode_id = x.episode_id and ec.person_id = p.person_id and ec.role_id = r.role_id);

-- ---------------------------------------------------------------- characters
insert into crv.show_character (show_id, character_name)
select s.show_id, n.name
  from crv.show s cross join (values ('Cosmo Topper'), ('Malvena Topper'), ('George Kerby'), ('Marion Kerby')) as n(name)
 where s.slug = 'adventures-of-topper'
   and not exists (select 1 from crv.show_character sc where sc.show_id = s.show_id and lower(sc.character_name) = lower(n.name) and sc.is_active);

insert into crv.episode_character (episode_id, character_id, name_used)
select distinct x.episode_id, sc.character_id, c.character
  from _tpc c join _tpe x on x.num = c.num
  join crv.show_character sc on sc.show_id = x.show_id and sc.character_name = c.character and sc.is_active
 where c.character is not null
   and not exists (select 1 from crv.episode_character ec where ec.episode_id = x.episode_id and ec.character_id = sc.character_id and ec.is_active);

insert into crv.credit_character (credit_id, episode_character_id)
select ec.credit_id, ech.episode_character_id
  from _tpc c join _tpe x on x.num = c.num
  join crv.person p on p.slug = c.person
  join crv.episode_credit ec on ec.episode_id = x.episode_id and ec.person_id = p.person_id and ec.role_id = 1 and ec.is_active
  join crv.episode_character ech on ech.episode_id = x.episode_id and ech.name_used = c.character and ech.is_active
 where c.character is not null
   and not exists (select 1 from crv.credit_character cc where cc.credit_id = ec.credit_id and cc.episode_character_id = ech.episode_character_id and cc.is_active);

-- ---------------------------------------------------------------- citations
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence)
select r.source_id, 'episode', x.episode_id::text, null, z.loc, z.conf
  from _tpe x
  join (values
    ( 5, 'RadioGOLDINdex', '#1383', 'confirmed'), (11, 'RadioGOLDINdex', '#387', 'confirmed'),
    (13, 'RadioGOLDINdex', '#1382', 'confirmed'), (14, 'RadioGOLDINdex', '#1381', 'confirmed'),
    ( 5, 'thornesmith.net: The Adventures of Topper', null, 'probable'),
    ( 6, 'thornesmith.net: The Adventures of Topper', null, 'probable'),
    ( 7, 'thornesmith.net: The Adventures of Topper', null, 'disputed'),
    (13, 'thornesmith.net: The Adventures of Topper', null, 'probable'),
    (14, 'thornesmith.net: The Adventures of Topper', null, 'probable')
  ) as z(num, src, loc, conf) on z.num = x.num
  join crv.reference_source r on r.title = z.src and r.is_active
on conflict do nothing;

insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence)
select r.source_id, 'show', s.show_id::text, null, null, 'confirmed'
  from crv.show s, crv.reference_source r
 where s.slug = 'adventures-of-topper'
   and r.title in ('en.wikipedia.org: The Adventures of Topper', 'Variety, June 13, 1945: radio review, "The Adventures of Topper"', 'thornesmith.net: The Adventures of Topper')
on conflict do nothing;

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'show_character', sc.character_id::text, null, 'confirmed'
  from crv.show_character sc join crv.show s on s.show_id = sc.show_id and s.slug = 'adventures-of-topper',
       crv.reference_source r
 where r.title = 'en.wikipedia.org: The Adventures of Topper' and sc.is_active
on conflict do nothing;

do $$ begin
  if (select count(*) from crv.episode e join crv.show s using (show_id) where s.slug = 'adventures-of-topper' and e.is_active) <> 15 then
    raise exception 'Topper should have 15 episodes';
  end if;
end $$;

select crv.queue_rebuild('show', 'adventures-of-topper', 'episode log (V0056)');

commit;
