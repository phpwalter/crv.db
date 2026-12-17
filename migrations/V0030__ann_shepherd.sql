-- V0030: Ann Sheppard is Ann Shepherd
--
-- The actress (1907-1997; Inner Sanctum, CBSRMT) is credited as Ann Shepherd; the record had her as Sheppard.
-- Name, sort name and match key change. Her slug (ann-sheppard) and image folder (sheppard-ann) stay,
-- as slugs are kept when a name changes so links stay valid. Misspelling not kept as an alias.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set full_name = 'Ann Shepherd', family_name = 'Shepherd', sort_name = 'Shepherd, Ann', name_key = 'ann shepherd'
 where slug = 'ann-sheppard' and full_name <> 'Ann Shepherd';

select crv.queue_rebuild('person', (select person_id::text from crv.person where slug = 'ann-sheppard'), 'name corrected to Ann Shepherd');

commit;
