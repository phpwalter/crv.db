-- V0100: Tudor Owen is Tudur Owen (Walter, 2026-12-21: "Tudor Owen should be 'Tudur Owen' with [Tudor Owen] as an
-- alias"). The billed name "Tudor Owen" becomes a stage-name alias; slug and image folder stay (RESEARCH.md 7.5).
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person set full_name = 'Tudur Owen', given_name = 'Tudur', sort_name = 'Owen, Tudur'
 where slug = 'tudor-owen' and is_active and full_name <> 'Tudur Owen';

insert into crv.person_alias (person_id, alias_name, alias_type_id, notes)
select p.person_id, 'Tudor Owen', (select alias_type_id from crv.person_alias_type where code = 'stage_name'), 'Billed as Tudor Owen'
  from crv.person p
 where p.slug = 'tudor-owen' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Tudor Owen' and a.is_active);

do $$ begin
  if not exists (select 1 from crv.person p join crv.person_alias a using (person_id)
                  where p.slug = 'tudor-owen' and p.full_name = 'Tudur Owen' and a.alias_name = 'Tudor Owen' and a.is_active) then
    raise exception 'V0100: rename or alias missing';
  end if;
end $$;

select crv.queue_rebuild('person', 'tudor-owen', 'rename (V0100)');

commit;
