-- V0097: Jack Petruzzi and Julian Petruzzi are one man (Walter, 2026-12-21: "Jack is his stage name, Julian Joseph
-- Petruzzi is his given name").
--
-- Kept: jack-petruzzi (the credited name, 7 credits). Merged: julian-petruzzi (2 credits, Lux Radio Theatre
-- "The Kiss of Death", 1948-01-12, and a Lux show credit), through crv.merge_person; the duplicate is switched off.
-- Aliases: "Julian Joseph Petruzzi" (birth name), "Julian Petruzzi" (stage name: he was billed so on Lux).
-- Safe to run more than once: the merge runs only while the duplicate is still active.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

select crv.merge_person(k.person_id, m.person_id, false, 'Walter, 2026-12-21: Jack is his stage name; Julian Joseph Petruzzi his given name')
  from crv.person k, crv.person m
 where k.slug = 'jack-petruzzi' and k.is_active and m.slug = 'julian-petruzzi' and m.is_active;

insert into crv.person_alias (person_id, alias_name, alias_type_id, notes)
select p.person_id, v.alias, (select alias_type_id from crv.person_alias_type where code = v.code), v.note
  from crv.person p,
       (values ('Julian Joseph Petruzzi', 'birth_name', 'Given name (Walter, 2026-12-21)'),
               ('Julian Petruzzi', 'stage_name', 'Billed so on Lux Radio Theatre')) v(alias, code, note)
 where p.slug = 'jack-petruzzi' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = v.alias and a.is_active);

do $$ begin
  if exists (select 1 from crv.person where slug = 'julian-petruzzi' and is_active) then
    raise exception 'V0097: duplicate still active';
  end if;
  if (select count(*) from crv.person_alias a join crv.person p using (person_id)
       where p.slug = 'jack-petruzzi' and a.is_active and a.alias_name in ('Julian Joseph Petruzzi', 'Julian Petruzzi')) <> 2 then
    raise exception 'V0097: aliases missing';
  end if;
  if (select count(*) from crv.episode_credit c join crv.person p using (person_id) where p.slug = 'jack-petruzzi' and c.is_active) < 3 then
    raise exception 'V0097: episode credits not moved';
  end if;
end $$;

select crv.queue_rebuild('person', 'jack-petruzzi', 'merge (V0097)');

commit;
