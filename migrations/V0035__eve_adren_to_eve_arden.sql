-- V0035: the "Eve Adren" portrait belongs to Eve Arden
--
-- new_people.ps1 made a person "Eve Adren" from the misspelled file adren.eve.png (person 3405, folder adren-eve).
-- The portrait moves to Eve Arden (slug eve-arden) as an extra, non-primary portrait: her existing primary stays.
-- The duplicate record is switched off (no hard delete). Its image files move to people/arden-eve in crv.assets.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

-- the image now belongs to Eve Arden (its path follows the owner's folder)
update crv.image i
   set owner_person_id = arden.person_id
  from crv.person arden
 where arden.slug = 'eve-arden' and i.image_id = '69da404e-075b-4f66-83ea-974d29f20c10'
   and i.owner_person_id is distinct from arden.person_id;

-- link it to Eve Arden after her existing portraits
insert into crv.person_image (person_id, image_id, is_primary, sort_order)
select arden.person_id, '69da404e-075b-4f66-83ea-974d29f20c10', false,
       coalesce((select max(sort_order) from crv.person_image x where x.person_id = arden.person_id), 0) + 1
  from crv.person arden
 where arden.slug = 'eve-arden'
   and not exists (select 1 from crv.person_image x where x.person_id = arden.person_id
                    and x.image_id = '69da404e-075b-4f66-83ea-974d29f20c10');

-- switch off the duplicate person (its own portrait link goes off with it)
update crv.person set is_active = false where slug = 'eve-adren' and is_active;

select crv.queue_rebuild('person', person_id::text, 'portrait moved from Eve Adren') from crv.person where slug = 'eve-arden';

commit;
