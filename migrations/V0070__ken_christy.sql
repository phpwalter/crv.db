-- V0070: Ken Christy's birth name (Walter, 2026-12-19)
--   #67 Ken Christy: alias "Robert Kenneth Christy" (Birth name; shown on the page's "Born" line).
--   His bio was only "Born Robert Kenneth Christy.", which the Born line now says, so it is cleared.
--   His dates (1894-11-23 - 1962-07-23) were already recorded and match Walter's note and Wikipedia.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select 67, 'Robert Kenneth Christy', (select alias_type_id from crv.person_alias_type where code = 'birth_name')
 where not exists (select 1 from crv.person_alias a where a.person_id = 67 and lower(a.alias_name) = 'robert kenneth christy' and a.is_active);

update crv.person set bio = null where person_id = 67 and bio = 'Born Robert Kenneth Christy.';

do $$ begin
  if (select count(*) from crv.person_alias where person_id = 67 and is_active and alias_name = 'Robert Kenneth Christy') <> 1 then
    raise exception 'V0070: birth name missing';
  end if;
  if (select bio from crv.person where person_id = 67) = 'Born Robert Kenneth Christy.' then raise exception 'V0070: bio not cleared'; end if;
end $$;

select crv.queue_rebuild('person', '67', 'birth name (V0070)');

commit;
