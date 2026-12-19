-- V0073: The Adventures of Topper, completed log (Walter, 2026-12-19: full logs, genre by genre, Adventure first)
--
-- Fills the twelve empty synopses from 1945 newspaper radio previews, collected with sources in
--   "The Adventures of Topper (1945) episode descriptions from newspapers", manystrangetales.blogspot.com (May 2026)
-- (Minneapolis Star, Waterbury Democrat, Pasadena Star-News, Hollywood Citizen-News, Findlay Republican-Courier,
--  Bristol Herald Courier, Bluefield Daily Telegraph, Athens Messenger, Cincinnati Enquirer, Wisconsin State Journal).
-- Previews describe what was announced, so these synopses are cited 'probable'. Written in our own words.
-- Premiere credits from the Variety review (June 13, 1945): Roland Young, Paul Mann, Frances Chaney, Hope Emerson;
-- writer Stanley Wolf; director Kirby Hawkes. Roles from the blog post: Young as Topper, Emerson as Mrs. Topper,
-- Mann and Chaney as George and Marion Kerby.
-- Stanley Wolf added as the series producer (thornesmith.net; the blog post; Variety says he "packaged" the show).
-- Alternate titles: #5 "Malveena Hires a Psychiatrist", "Topper and the Psychiatrist"; #13 "Topper's Mother-in-Law
-- Visits"; #14 "Topper and the Spiritualist" (thornesmith.net; Small House of Everything blog).
-- For Walter's review (not changed here):
--   * thornesmith.net dates "Malveena Hires a Psychiatrist" July 19; other sources and the plot put it on July 5 (#5).
--   * thornesmith.net lists "Topper Pretends to Be Dead", August 3 (a Friday; the show aired Thursdays). Its plot
--     matches #13 (August 30), whose synopsis already says Topper pretends to be dead.
--   * New people named by the blog post, not loaded: Alan Sands (wrote the audition script), Elizabeth Cobb (scripts).
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, v.t, v.u, date '2026-12-19' from (values
  ('manystrangetales.blogspot.com: The Adventures of Topper (1945) episode descriptions from newspapers', 'https://manystrangetales.blogspot.com/2026/05/'),
  ('Small House of Everything: Old Time Radio: Adventures of Topper', 'https://jerryshouseofeverything.blogspot.com/2017/05/old-time-radio-adventures-of-topper.html')
) as v(t, u)
 where not exists (select 1 from crv.reference_source r where r.title = v.t and r.is_active);

drop table if exists _ts;
create temp table _ts (num int, synopsis text) on commit drop;
insert into _ts values
 ( 1, 'In the premiere, Topper''s road to riches is crowded with forgers, jailbirds and cab drivers, and the ghostly Kerbys, who must earn their way into heaven, come along for the ride.'),
 ( 2, 'Topper sells a house, then has to evict the ghosts who refuse to move out of it.'),
 ( 3, 'Topper gives his visiting relatives, including a woman-hating uncle, the best room in the house, and finds that guests and ghosts don''t mix.'),
 ( 4, 'A trip to the racetrack turns Topper into an unlikely racing expert when a 50-to-1 long shot comes in.'),
 ( 6, 'Topper shops for a present for his wife and runs afoul of the store''s rules, with Marion Kerby in the middle of it; the week before, listeners were promised that Mrs. Topper would intercept a present meant for Marion.'),
 ( 7, 'At a high-society party Topper is caught between a society man and a blonde, two guests who turn out to be ghosts.'),
 ( 8, 'A trip to the seashore lands Topper in the middle of a bathing-beauty contest.'),
 ( 9, 'Posing as a real-estate tycoon, Topper leases a place for the Kerbys and lands in trouble with the landlord, and with a blonde tenant.'),
 (10, 'Topper spends a trying day at his farm with Mrs. Topper and the Kerbys, and can''t fool his intuitive wife about the pretty farmerette.'),
 (11, 'As heir to the Kerbys'' fortune, Topper tries to auction their stored furniture, and the ghosts'' pranks nearly break up the sale.'),
 (12, 'Topper is left to nursemaid the Kerbys'' ghost dog, and likes the animal even less afterward.'),
 (15, 'The last broadcast. The previous week''s teaser promised that Topper would find the road to heaven paved with good intentions; no description of the episode itself has been found.');

drop table if exists _tpe;
create temp table _tpe on commit drop as
select e.episode_id, e.episode_number num, e.show_id from crv.episode e join crv.show s using (show_id)
 where s.slug = 'adventures-of-topper' and e.is_active;

update crv.episode e set synopsis = t.synopsis
  from _ts t join _tpe x on x.num = t.num
 where e.episode_id = x.episode_id and (e.synopsis is null or btrim(e.synopsis) = '');

-- alternate titles
insert into crv.episode_title (episode_id, title, title_type_id)
select x.episode_id, a.alt, 1
  from (values (5, 'Malveena Hires a Psychiatrist'), (5, 'Topper and the Psychiatrist'),
               (13, 'Topper''s Mother-in-Law Visits'), (14, 'Topper and the Spiritualist')) as a(num, alt)
  join _tpe x on x.num = a.num
 where not exists (select 1 from crv.episode_title et where et.episode_id = x.episode_id and et.title = a.alt);

-- premiere credits (Variety) with roles (blog post)
drop table if exists _tpc;
create temp table _tpc (num int, person text, role text, billing int, character text) on commit drop;
insert into _tpc values
 (1, 'roland-young', 'actor', 1, 'Cosmo Topper'),
 (1, 'hope-emerson', 'actor', 2, 'Malvena Topper'),
 (1, 'frances-chaney', 'actor', 3, 'Marion Kerby'),
 (1, 'paul-mann', 'actor', 4, 'George Kerby'),
 (1, 'stanley-wolf', 'writer', null, null),
 (1, 'kirby-hawkes', 'director', null, null);

insert into crv.episode_credit (episode_id, person_id, role_id, billing_order)
select x.episode_id, p.person_id, r.role_id, c.billing
  from _tpc c join _tpe x on x.num = c.num
  join crv.person p on p.slug = c.person and p.is_active
  join crv.credit_role r on r.code = c.role
 where not exists (select 1 from crv.episode_credit ec where ec.episode_id = x.episode_id and ec.person_id = p.person_id and ec.role_id = r.role_id and ec.is_active);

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

-- Stanley Wolf, series producer
insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, p.person_id, r.role_id, 'Packaged and produced the series (thornesmith.net; Variety)'
  from crv.show s, crv.person p, crv.credit_role r
 where s.slug = 'adventures-of-topper' and p.slug = 'stanley-wolf' and p.is_active and r.code = 'producer'
   and not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = p.person_id and x.role_id = r.role_id and x.is_active);

-- citations
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence)
select r.source_id, 'episode', x.episode_id::text, 'synopsis', 'broadcast of ' || to_char(e.released, 'YYYY-MM-DD'), 'probable'
  from _ts t join _tpe x on x.num = t.num join crv.episode e on e.episode_id = x.episode_id,
       crv.reference_source r
 where r.title = 'manystrangetales.blogspot.com: The Adventures of Topper (1945) episode descriptions from newspapers' and r.is_active
   and not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode' and c.record_id = x.episode_id::text and c.column_name = 'synopsis' and c.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence)
select r.source_id, 'episode', x.episode_id::text, null, z.loc, z.conf
  from (values (1, 'Variety, June 13, 1945: radio review, "The Adventures of Topper"', 'premiere review', 'confirmed'),
               (1, 'manystrangetales.blogspot.com: The Adventures of Topper (1945) episode descriptions from newspapers', 'cast roles', 'probable'),
               (5, 'Small House of Everything: Old Time Radio: Adventures of Topper', 'alternate title', 'probable'),
               (13, 'Small House of Everything: Old Time Radio: Adventures of Topper', 'alternate title', 'probable'),
               (14, 'Small House of Everything: Old Time Radio: Adventures of Topper', 'alternate title', 'probable')) as z(num, src, loc, conf)
  join _tpe x on x.num = z.num
  join crv.reference_source r on r.title = z.src and r.is_active
 where not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode' and c.record_id = x.episode_id::text and c.locator is not distinct from z.loc and c.is_active);

do $$ begin
  if exists (select 1 from crv.episode e join crv.show s using (show_id)
              where s.slug = 'adventures-of-topper' and e.is_active and (e.synopsis is null or btrim(e.synopsis) = '')) then
    raise exception 'V0073: a Topper episode still has no synopsis';
  end if;
  if (select count(*) from crv.episode_credit c join crv.episode e using (episode_id) join crv.show s using (show_id)
       where s.slug = 'adventures-of-topper' and e.episode_number = 1 and c.is_active) < 6 then
    raise exception 'V0073: premiere credits missing';
  end if;
end $$;

select crv.queue_rebuild('show', 'adventures-of-topper', 'Topper log completed (V0073)');

commit;
