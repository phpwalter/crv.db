-- V0036: Dickie Jones is Richard Percy Jones Jr.
--
-- The person added with the Aldrich Family cast as "Dickie Jones" (Henry Aldrich, 1943-44) is Richard Percy
-- Jones Jr. (Snyder, Texas, February 25, 1927 - Northridge, Los Angeles, July 7, 2014), per the Handbook of
-- Texas (TSHA) entry "Jones, Richard Percy, Jr. [Dickie]". Full name, dates and a link to the entry go on the
-- existing record; "Dickie Jones", the name he was billed under, is kept as a stage-name alias.
-- Slug (dickie-jones) and image folder (jones-dickie) stay. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set full_name = 'Richard Percy Jones Jr.', given_name = 'Richard', middle_name = 'Percy', family_name = 'Jones',
       suffix = 'Jr.', sort_name = 'Jones, Richard Percy, Jr.',
       born = '1927-02-25', born_precision = 'day', died = '2014-07-07', died_precision = 'day',
       notes = concat_ws(' ', notes, 'Identified from the Handbook of Texas: https://www.tshaonline.org/handbook/entries/jones-richard-percy-jr-dickie-323')
 where slug = 'dickie-jones' and full_name <> 'Richard Percy Jones Jr.';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select p.person_id, 'Dickie Jones', t.alias_type_id
  from crv.person p join crv.person_alias_type t on t.type_name = 'Stage name'
 where p.slug = 'dickie-jones' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Dickie Jones');

select crv.queue_rebuild('person', person_id::text, 'identified as Richard Percy Jones Jr.') from crv.person where slug = 'dickie-jones';
select crv.queue_rebuild('show', 'aldrich', 'Dickie Jones identified');

commit;
