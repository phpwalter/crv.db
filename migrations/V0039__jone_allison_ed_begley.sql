-- V0039: Jone Allison; Ed Begley is Edward James Begley Sr.
--
-- Per Walter (2026-12-17):
--   "Joan Alison" becomes Jone Allison, the actress's own spelling (the misspelling is not kept as an alias).
--   "Ed Begley" becomes Edward James Begley Sr., with "Ed Begley", the name he was billed under, as a stage-name alias.
-- Slugs (joan-alison, ed-begley) and image folders stay. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set full_name = 'Jone Allison', given_name = 'Jone', family_name = 'Allison', sort_name = 'Allison, Jone'
 where slug = 'joan-alison' and full_name <> 'Jone Allison';

update crv.person
   set full_name = 'Edward James Begley Sr.', given_name = 'Edward', middle_name = 'James', family_name = 'Begley',
       suffix = 'Sr.', sort_name = 'Begley, Edward James, Sr.'
 where slug = 'ed-begley' and full_name <> 'Edward James Begley Sr.';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select p.person_id, 'Ed Begley', t.alias_type_id
  from crv.person p join crv.person_alias_type t on t.type_name = 'Stage name'
 where p.slug = 'ed-begley' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Ed Begley');

select crv.queue_rebuild('person', person_id::text, 'name corrected') from crv.person where slug in ('joan-alison', 'ed-begley');

commit;
