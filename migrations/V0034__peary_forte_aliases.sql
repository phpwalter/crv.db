-- V0034: Harold Peary's name, and nickname aliases for Peary and Joseph Forte
--
-- Hal Peary becomes Harold Peary, the name he was billed under on Fibber McGee and Molly and The Great Gildersleeve;
-- "Hal Peary" is kept as his nickname alias. Joseph Forte gets "Joe Forte" as a nickname alias.
-- Slugs and image folders stay (hal-peary / peary-hal): a slug is kept when a name changes so links stay valid.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set full_name = 'Harold Peary', given_name = 'Harold', sort_name = 'Peary, Harold'
 where slug = 'hal-peary' and full_name <> 'Harold Peary';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select p.person_id, v.alias, t.alias_type_id
  from (values ('hal-peary', 'Hal Peary'), ('joseph-forte', 'Joe Forte')) as v(slug, alias)
  join crv.person p on p.slug = v.slug and p.is_active
  join crv.person_alias_type t on t.type_name = 'Nickname'
 where not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = v.alias);

select crv.queue_rebuild('person', p.person_id::text, 'name and aliases updated')
  from crv.person p where p.slug in ('hal-peary', 'joseph-forte');

commit;
