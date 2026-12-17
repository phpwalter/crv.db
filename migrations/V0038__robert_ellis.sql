-- V0038: Bobby Ellis is Robert Ellis
--
-- The child actor added with the fifteen-show casts as "Bobby Ellis" (Henry Aldrich 1952-53, Junior on
-- The Life of Riley) becomes Robert Ellis, as Walter asked (2026-12-17), with "Bobbie Ellis" as an alias.
-- "Bobby Ellis", the name the shows and RadioGOLDINdex bill him under, is kept as an alias too.
-- Slug (bobby-ellis) and image folder (ellis-bobby) stay. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set full_name = 'Robert Ellis', given_name = 'Robert', sort_name = 'Ellis, Robert'
 where slug = 'bobby-ellis' and full_name <> 'Robert Ellis';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select p.person_id, v.alias, t.alias_type_id
  from (values ('Bobbie Ellis'), ('Bobby Ellis')) as v(alias)
  join crv.person p on p.slug = 'bobby-ellis' and p.is_active
  join crv.person_alias_type t on t.type_name = 'Stage name'
 where not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = v.alias);

select crv.queue_rebuild('person', person_id::text, 'renamed Robert Ellis') from crv.person where slug = 'bobby-ellis';
select crv.queue_rebuild('show', v.slug, 'Robert Ellis')
  from (values ('aldrich'), ('life-of-riley'), ('duffys-tavern'), ('our-miss-brooks'), ('the-saint')) as v(slug);

commit;
