-- V0065: Jester Hairston -> Jester Joseph Hairston (Walter, 2026-12-19)
--   #2385 Jester Hairston -> Jester Joseph Hairston; alias "Jester Hairston" (Stage name), the name in his credits.
-- The slug stays jester-hairston (slugs are kept on rename). Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person set full_name = 'Jester Joseph Hairston', given_name = 'Jester', middle_name = 'Joseph', family_name = 'Hairston'
 where person_id = 2385 and full_name <> 'Jester Joseph Hairston';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select 2385, 'Jester Hairston', (select alias_type_id from crv.person_alias_type where code = 'stage_name')
 where not exists (select 1 from crv.person_alias a where a.person_id = 2385 and lower(a.alias_name) = 'jester hairston' and a.is_active);

do $$ begin
  if (select full_name from crv.person where person_id = 2385) <> 'Jester Joseph Hairston' then raise exception 'V0065: rename failed'; end if;
  if (select count(*) from crv.person_alias where person_id = 2385 and is_active and alias_name = 'Jester Hairston') <> 1 then raise exception 'V0065: alias missing'; end if;
end $$;

select crv.queue_rebuild('person', '2385', 'renamed (V0065)');

commit;
