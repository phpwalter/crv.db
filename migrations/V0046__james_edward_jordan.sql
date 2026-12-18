-- V0046: James Edwards and James Edward Jordan are different people (Walter, 2026-12-18)
--
-- V0045 renamed #4593 (James Edwards, one 1948 Ellery Queen credit) to James Edward Jordan.
-- That was wrong: #4593 goes back to James Edwards, and the James Edward Jordan record is
-- #2389, Jim Jordan of Fibber McGee and Molly, renamed with Jim Jordan as his stage name.
-- Slugs are kept. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person set full_name = 'James Edwards', given_name = 'James', middle_name = null, family_name = 'Edwards'
 where person_id = 4593 and full_name <> 'James Edwards';

update crv.person set full_name = 'James Edward Jordan', given_name = 'James', middle_name = 'Edward', family_name = 'Jordan'
 where person_id = 2389 and full_name <> 'James Edward Jordan';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select 2389, 'Jim Jordan', 1
 where not exists (select 1 from crv.person_alias a where a.person_id = 2389 and lower(a.alias_name) = 'jim jordan' and a.is_active);

do $$ begin
  if (select full_name from crv.person where person_id = 4593) <> 'James Edwards'
     or (select full_name from crv.person where person_id = 2389) <> 'James Edward Jordan' then raise exception 'names not set'; end if;
end $$;

select crv.queue_rebuild('person', x::text, 'renamed (V0046)') from unnest(array[2389, 4593]) as x;

commit;
