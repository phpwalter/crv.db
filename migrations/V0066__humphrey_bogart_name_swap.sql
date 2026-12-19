-- V0066: Humphrey Bogart's name and alias swapped (Walter, 2026-12-19)
--   #58 Humphrey DeForest Bogart -> Humphrey Bogart
--       alias "Humphrey DeForest Bogart" (Birth name; shown on the page's "Born" line)
--       alias "Humphrey Bogart" (Stage name, from V0061) switched off: it is the primary name again
--       alias "Bogie" (Nickname) unchanged
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person set full_name = 'Humphrey Bogart', given_name = 'Humphrey', middle_name = null, family_name = 'Bogart'
 where person_id = 58 and full_name <> 'Humphrey Bogart';

update crv.person_alias set is_active = false
 where person_id = 58 and alias_name = 'Humphrey Bogart' and is_active;

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select 58, 'Humphrey DeForest Bogart', (select alias_type_id from crv.person_alias_type where code = 'birth_name')
 where not exists (select 1 from crv.person_alias a where a.person_id = 58 and lower(a.alias_name) = 'humphrey deforest bogart' and a.is_active);

do $$ begin
  if (select full_name from crv.person where person_id = 58) <> 'Humphrey Bogart' then raise exception 'V0066: rename failed'; end if;
  if (select string_agg(alias_name, '|' order by alias_name) from crv.person_alias where person_id = 58 and is_active)
     is distinct from 'Bogie|Humphrey DeForest Bogart' then raise exception 'V0066: aliases not as expected'; end if;
end $$;

select crv.queue_rebuild('person', '58', 'name swapped (V0066)');

commit;
