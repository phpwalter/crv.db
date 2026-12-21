-- V0095: "Bill Johnstone" as a stage name of William Johnstone (Walter, 2026-12-21).
-- He was billed both ways in radio credits. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person_alias (person_id, alias_name, alias_type_id, notes)
select p.person_id, 'Bill Johnstone', (select alias_type_id from crv.person_alias_type where code = 'stage_name'), 'Billed as Bill Johnstone in some radio credits'
  from crv.person p
 where p.slug = 'william-johnstone' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Bill Johnstone' and a.is_active);

do $$ begin
  if not exists (select 1 from crv.person_alias a join crv.person p using (person_id)
                  where p.slug = 'william-johnstone' and a.alias_name = 'Bill Johnstone' and a.is_active) then
    raise exception 'V0095: alias missing';
  end if;
end $$;

select crv.queue_rebuild('person', 'william-johnstone', 'alias (V0095)');

commit;
