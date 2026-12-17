-- V0040: Eddie Bracken is Edward Vincent Bracken
--
-- Per Walter (2026-12-17): "Eddie Bracken" becomes an alias of Edward Vincent Bracken. The intake script had
-- already made a separate person "Edward Vincent Bracken" (slug edward-vincent-bracken) from his portrait.
-- One record is kept: the original (slug eddie-bracken, with his credits and IMDb/Wikidata links) takes the full
-- name, gets "Eddie Bracken" as a stage-name alias and the portrait as its primary; the duplicate is switched off.
-- The image files move from people/bracken-edward-vincent to people/bracken-eddie in crv.assets.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set full_name = 'Edward Vincent Bracken', given_name = 'Edward', middle_name = 'Vincent', family_name = 'Bracken',
       sort_name = 'Bracken, Edward Vincent'
 where slug = 'eddie-bracken' and full_name <> 'Edward Vincent Bracken';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select p.person_id, 'Eddie Bracken', t.alias_type_id
  from crv.person p join crv.person_alias_type t on t.type_name = 'Stage name'
 where p.slug = 'eddie-bracken' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Eddie Bracken');

-- the portrait: owned by and linked to the kept record (primary when he has none)
update crv.image i
   set owner_person_id = keep.person_id
  from crv.person keep
 where keep.slug = 'eddie-bracken' and i.image_id = 'c5ed4ef3-7188-4fea-bebb-bd05ede9bc8b'
   and i.owner_person_id is distinct from keep.person_id;

insert into crv.person_image (person_id, image_id, is_primary, sort_order)
select keep.person_id, 'c5ed4ef3-7188-4fea-bebb-bd05ede9bc8b',
       not exists (select 1 from crv.person_image x where x.person_id = keep.person_id and x.is_primary and x.is_active),
       coalesce((select max(sort_order) from crv.person_image x where x.person_id = keep.person_id), 0) + 1
  from crv.person keep
 where keep.slug = 'eddie-bracken'
   and not exists (select 1 from crv.person_image x where x.person_id = keep.person_id
                    and x.image_id = 'c5ed4ef3-7188-4fea-bebb-bd05ede9bc8b');

-- the duplicate goes off (its portrait link with it)
update crv.person set is_active = false where slug = 'edward-vincent-bracken' and is_active;

select crv.queue_rebuild('person', person_id::text, 'Edward Vincent Bracken') from crv.person where slug = 'eddie-bracken';

commit;
