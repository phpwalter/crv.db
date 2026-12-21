-- V0094: "Eddie Firestone Jr." as a billed name of Eddie Firestone (Walter, 2026-12-21: add it as an alias).
-- The same radio actor was billed with and without "Jr."; this is a real billing, so a stage name, not a misspelling.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person_alias (person_id, alias_name, alias_type_id, notes)
select p.person_id, 'Eddie Firestone Jr.', (select alias_type_id from crv.person_alias_type where code = 'stage_name'), 'Billed with "Jr." in some radio credits'
  from crv.person p
 where p.slug = 'eddie-firestone' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Eddie Firestone Jr.' and a.is_active);

do $$ begin
  if not exists (select 1 from crv.person_alias a join crv.person p using (person_id)
                  where p.slug = 'eddie-firestone' and a.alias_name = 'Eddie Firestone Jr.' and a.is_active) then
    raise exception 'V0094: alias missing';
  end if;
end $$;

select crv.queue_rebuild('person', 'eddie-firestone', 'alias (V0094)');

commit;
