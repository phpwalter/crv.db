-- V0077: Cloak and Dagger and I Love Adventure synopses; Cloak and Dagger #21-22 credits
-- (Walter, 2026-12-20: "continue on to the next batch of shows"; Adventure, smaller logged shows first)
--
-- Cloak and Dagger: 18 of 22 synopses, in our own words, from The Great Detectives of Old Time Radio
-- (greatdetectives.net, episode summaries) and RadioGOLDINdex notes quoted on podcast pages. No reliable plot for
-- #2 The Trojan Horse, #9 The Secret Box, #11 Recommendation from Rommel, #22 Windfall.
-- #1 alternate titles "File 2218" and "Frank Baker's Story" (Walter's otrDoc log; OTRR; Radio Archives).
-- #21 and #22 had no credits: added from the episode list at thegbcc.selfip.info (Cloak and Dagger), existing
-- people only. New people named there, not loaded (list for Walter): Mel Ferrer, Herbert Berghof ("Birdhof"),
-- Francis Robinson, Bill McShure (#21); Boris Aplin, Paul Arnold, Jerry Jerrod (#22).
-- Note for Walter: that list dates #21/#22 Friday October 13 and 20, 1950, matching the Friday schedule after
-- the summer; this log (Haendiges, otrDoc, The Great Detectives) has Sunday October 15 and 22. Not changed.
--
-- I Love Adventure: all 13 broadcasts, from oldtimeradiodownloads (RadioGOLDINdex synopses, cut short on the
-- page) and Goldtime Radio's "I Love a Sequel" (Jack works alone in the first episode, for the Twenty-One Old Men).
-- Walter's D: logs (Haendiges, otrDoc) have titles and dates only.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, v.t, v.u, date '2026-12-20' from (values
  ('The Great Detectives of Old Time Radio: Cloak and Dagger', 'https://www.greatdetectives.net/detectives/tag/cloak-and-dagger'),
  ('RadioGOLDINdex notes on podcast pages (Boxcars711, Podbean, iVoox): Cloak and Dagger', null),
  ('thegbcc.selfip.info: Cloak and Dagger', 'https://thegbcc.selfip.info/w-dr/Cloak_and_Dagger.html'),
  ('oldtimeradiodownloads.com: I Love Adventure', 'https://oldtimeradiodownloads.com/thriller/i-love-adventure'),
  ('Goldtime Radio (worldradiohistory.com): I Love a Sequel', 'https://worldradiohistory.com/GOLDTIME-RADIO/i-love-adventure.html')
) as v(t, u)
 where not exists (select 1 from crv.reference_source r where r.title = v.t and r.is_active);

drop table if exists _sy;
create temp table _sy (slug text, num int, synopsis text, src text) on commit drop;
insert into _sy values
 ('cloak-and-dagger', 1, 'Frank Baker, an American OSS agent dropped into Germany, tries to work out how he made the mistake that may cost him his life.', 'gd'),
 ('cloak-and-dagger', 3, 'OSS agent Donald Harper sets out to blow up an Italian highway and block the Germans'' escape; with the help of a beautiful woman the mission succeeds, though Harper does not live to see it.', 'rgi+gd'),
 ('cloak-and-dagger', 4, 'An OSS agent parachutes into occupied France to steal enemy plans with the help of a local resistance group.', 'gd'),
 ('cloak-and-dagger', 5, 'An OSS operative shot down in the head-hunting country of Burma battles a wily Japanese commander with the help of an Irish priest and his Kachin friends.', 'rgi'),
 ('cloak-and-dagger', 6, 'An OSS agent and an escaped political prisoner go behind enemy lines in Berlin to support an Allied bombing raid.', 'gd'),
 ('cloak-and-dagger', 7, 'An OSS agent''s mission takes him to Siam.', 'gd'),
 ('cloak-and-dagger', 8, 'An OSS operative, a cartoonist in civilian life, goes undercover in a German-occupied French village to learn whether the Nazis have hidden reinforcements in the woods ahead of the American advance.', 'rgi+gd'),
 ('cloak-and-dagger', 10, 'An OSS agent slips into occupied Holland and stays at his uncle''s house.', 'gd'),
 ('cloak-and-dagger', 12, 'A married pair of geologists travel to Tibet for the OSS to win the Dalai Lama''s favor in a contest with two Nazi officers.', 'gd'),
 ('cloak-and-dagger', 13, 'Two OSS agents are sent into Norway to blow up a bridge, and a Gestapo officer complicates their plans, but not for long.', 'rgi'),
 ('cloak-and-dagger', 14, 'An OSS agent parachutes into Germany to run an underground radio station countering Nazi propaganda.', 'gd'),
 ('cloak-and-dagger', 15, 'Two OSS agents carry forged orders for a Japanese camp commander through the jungles of Burma.', 'gd'),
 ('cloak-and-dagger', 16, 'An OSS agent in France teams with a wealthy Frenchwoman to build an escape route for downed Allied flyers.', 'gd'),
 ('cloak-and-dagger', 17, 'An OSS operative goes to liberated Paris to replace a dead friend as a spy, and as a husband, to uncover Nazis disguised as American soldiers.', 'rgi'),
 ('cloak-and-dagger', 18, 'A two-man mission into occupied France to find a German submarine base becomes a three-man mission, an OSS agent with a British officer and a former German officer.', 'rgi+gd'),
 ('cloak-and-dagger', 19, 'In Japanese-occupied Canton, a woman whose family was killed by the Japanese forms an unusual connection with the OSS.', 'rgi+gd'),
 ('cloak-and-dagger', 20, 'In partisan-held Italy, an OSS agent smuggles out two fascists carrying information for the Allies, and must deal with his partisan comrades.', 'gd'),
 ('cloak-and-dagger', 21, 'An OSS agent posing as a wine merchant in Germany organizes resistance to Hitler.', 'gd'),
 ('i-love-adventure', 1, 'Jack Packard, working alone, takes on an assignment on the China coast for the mysterious Twenty-One Old Men.', 'otrdl+wrh'),
 ('i-love-adventure', 2, 'Jack and Reggie foil a gang of stratosphere pirates who are robbing the air mail.', 'otrdl'),
 ('i-love-adventure', 3, 'Jack and Reggie foil Nazi renegades holed up on a secret island.', 'otrdl'),
 ('i-love-adventure', 4, 'The adventurers are sent into the jungles of Indochina after a pearl of great price.', 'otrdl'),
 ('i-love-adventure', 5, 'A fortune in diamonds leads Jack and Reggie on a manhunt.', 'otrdl'),
 ('i-love-adventure', 6, 'An entire girls'' finishing school has been kidnapped.', 'otrdl'),
 ('i-love-adventure', 7, 'A sinister grandmother is hypnotizing people.', 'otrdl'),
 ('i-love-adventure', 8, 'The world''s most valuable stamp hides a secret.', 'otrdl'),
 ('i-love-adventure', 9, 'A woman finds herself the target of an international ring.', 'otrdl'),
 ('i-love-adventure', 10, 'Jack and Doc track a dagger stolen from a temple.', 'otrdl'),
 ('i-love-adventure', 11, 'A young Mexican girl arrives in a wicked Los Angeles.', 'otrdl'),
 ('i-love-adventure', 12, 'Jack and Doc set out to stop a gang of highway hijackers.', 'otrdl'),
 ('i-love-adventure', 13, 'A journey between Istanbul and South America goes wrong in the affair of Ambassador Ricardo Santos.', 'otrdl');

update crv.episode e set synopsis = y.synopsis
  from _sy y join crv.show s on s.slug = y.slug
 where e.show_id = s.show_id and e.episode_number = y.num and e.is_active and (e.synopsis is null or btrim(e.synopsis) = '');

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', e.episode_id::text, 'synopsis', 'probable'
  from _sy y join crv.show s on s.slug = y.slug
  join crv.episode e on e.show_id = s.show_id and e.episode_number = y.num and e.is_active
  join crv.reference_source r on r.is_active and r.title = any (array[
        case when y.src like '%gd%' then 'The Great Detectives of Old Time Radio: Cloak and Dagger' end,
        case when y.src like '%rgi%' then 'RadioGOLDINdex notes on podcast pages (Boxcars711, Podbean, iVoox): Cloak and Dagger' end,
        case when y.src like '%otrdl%' then 'oldtimeradiodownloads.com: I Love Adventure' end,
        case when y.src like '%wrh%' then 'Goldtime Radio (worldradiohistory.com): I Love a Sequel' end])
 where not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode'
                     and c.record_id = e.episode_id::text and c.column_name = 'synopsis' and c.is_active);

insert into crv.episode_title (episode_id, title, title_type_id)
select e.episode_id, a.t, 1
  from crv.episode e join crv.show s using (show_id), (values ('File 2218'), ('Frank Baker''s Story')) as a(t)
 where s.slug = 'cloak-and-dagger' and e.episode_number = 1 and e.is_active
   and not exists (select 1 from crv.episode_title x where x.episode_id = e.episode_id and x.title = a.t and x.is_active);

drop table if exists _cc;
create temp table _cc (num int, person text, role text, billing int) on commit drop;
insert into _cc values
 (21, 'raymond-edward-johnson', 'actor', 1),
 (21, 'ralph-bell', 'actor', 2),
 (21, 'ian-martin', 'actor', 3),
 (21, 'karl-weber', 'announcer', null),
 (21, 'ken-field', 'writer', null),
 (21, 'sherman-marks', 'director', null),
 (22, 'raymond-edward-johnson', 'actor', 1),
 (22, 'les-tremayne', 'actor', 2),
 (22, 'bill-quinn', 'actor', 3),
 (22, 'jan-miner', 'actor', 4),
 (22, 'grant-richards', 'actor', 5),
 (22, 'charles-irving', 'actor', 6),
 (22, 'stefan-schnabel', 'actor', 7),
 (22, 'karl-weber', 'announcer', null),
 (22, 'ken-field', 'writer', null),
 (22, 'sherman-marks', 'director', null);

insert into crv.episode_credit (episode_id, person_id, role_id, billing_order)
select e.episode_id, p.person_id, r.role_id, c.billing
  from _cc c
  join crv.show s on s.slug = 'cloak-and-dagger'
  join crv.episode e on e.show_id = s.show_id and e.episode_number = c.num and e.is_active
  join crv.person p on p.slug = c.person and p.is_active
  join crv.credit_role r on r.code = c.role
 where not exists (select 1 from crv.episode_credit x where x.episode_id = e.episode_id and x.person_id = p.person_id and x.role_id = r.role_id and x.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence)
select r.source_id, 'episode', e.episode_id::text, null, 'credits', 'probable'
  from crv.show s join crv.episode e on e.show_id = s.show_id and e.episode_number in (21, 22) and e.is_active,
       crv.reference_source r
 where s.slug = 'cloak-and-dagger' and r.title = 'thegbcc.selfip.info: Cloak and Dagger' and r.is_active
   and not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode' and c.record_id = e.episode_id::text and c.locator = 'credits' and c.is_active);

do $$ begin
  if (select count(*) from crv.episode e join crv.show s using (show_id) where s.slug = 'i-love-adventure' and e.episode_number between 1 and 13 and e.is_active and coalesce(btrim(e.synopsis), '') <> '') <> 13 then
    raise exception 'V0077: I Love Adventure synopses incomplete';
  end if;
  if (select count(*) from crv.episode e join crv.show s using (show_id) where s.slug = 'cloak-and-dagger' and e.is_active and coalesce(btrim(e.synopsis), '') <> '') < 18 then
    raise exception 'V0077: Cloak and Dagger synopses incomplete';
  end if;
  if exists (select 1 from crv.episode e join crv.show s using (show_id) where s.slug = 'cloak-and-dagger' and e.episode_number in (21, 22)
              and not exists (select 1 from crv.episode_credit c where c.episode_id = e.episode_id and c.is_active)) then
    raise exception 'V0077: Cloak and Dagger #21/#22 still without credits';
  end if;
end $$;

select crv.queue_rebuild('show', x, 'synopses (V0077)') from unnest(array['cloak-and-dagger', 'i-love-adventure']) x;

commit;
