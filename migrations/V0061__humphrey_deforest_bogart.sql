-- V0061: Humphrey Bogart -> Humphrey DeForest Bogart, with aliases (Walter, 2026-12-19)
--
--   #58 Humphrey Bogart -> Humphrey DeForest Bogart
--       alias "Humphrey Bogart" (Stage name): the name in his credits
--       alias "Bogie" (Nickname)
-- The slug stays humphrey-bogart (slugs are kept on rename). Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person set full_name = 'Humphrey DeForest Bogart', given_name = 'Humphrey', middle_name = 'DeForest', family_name = 'Bogart'
 where person_id = 58 and full_name <> 'Humphrey DeForest Bogart';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select 58, v.alias, (select alias_type_id from crv.person_alias_type where type_name = v.code)
  from (values ('Humphrey Bogart', 'stage_name'), ('Bogie', 'nickname')) as v(alias, code)
 where not exists (select 1 from crv.person_alias a where a.person_id = 58 and lower(a.alias_name) = lower(v.alias) and a.is_active);

do $$ begin
  if (select full_name from crv.person where person_id = 58) <> 'Humphrey DeForest Bogart' then raise exception 'V0061: rename failed'; end if;
  if (select count(*) from crv.person_alias where person_id = 58 and is_active and alias_name in ('Humphrey Bogart', 'Bogie')) <> 2 then raise exception 'V0061: aliases incomplete'; end if;
end $$;

select crv.queue_rebuild('person', '58', 'renamed (V0061)');

commit;
