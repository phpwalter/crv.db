-- V0063: Lauren Bacall's birth name (Walter, 2026-12-19)
--   #3254 Lauren Bacall: alias "Betty Joan Perske" (Birth name). Her primary name stays Lauren Bacall.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select 3254, 'Betty Joan Perske', (select alias_type_id from crv.person_alias_type where code = 'birth_name')
 where not exists (select 1 from crv.person_alias a where a.person_id = 3254 and lower(a.alias_name) = 'betty joan perske' and a.is_active);

do $$ begin
  if (select count(*) from crv.person_alias where person_id = 3254 and is_active and alias_name = 'Betty Joan Perske') <> 1 then
    raise exception 'V0063: birth name not recorded';
  end if;
end $$;

select crv.queue_rebuild('person', '3254', 'birth name (V0063)');

commit;
