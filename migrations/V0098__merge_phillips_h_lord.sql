-- V0098: "Philip Lord" is Phillips Haynes Lord, July 13, 1902 - October 19, 1975 (Walter, 2026-12-21).
--
-- Kept: phillips-h-lord (6 credits). Merged: philip-lord (Gang Busters producer and writer, which duplicate the kept
-- record's own credits, so they combine) through crv.merge_person; the duplicate is switched off.
-- "Philip Lord" is a misspelling of Phillips, so it is not kept as an alias (RESEARCH.md section 1).
-- Birth name alias: Phillips Haynes Lord. Born and died set from Walter, cited to him.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

select crv.merge_person(k.person_id, m.person_id, false, 'Walter, 2026-12-21: Philip Lord is Phillips Haynes Lord')
  from crv.person k, crv.person m
 where k.slug = 'phillips-h-lord' and k.is_active and m.slug = 'philip-lord' and m.is_active;

insert into crv.person_alias (person_id, alias_name, alias_type_id, notes)
select p.person_id, 'Phillips Haynes Lord', (select alias_type_id from crv.person_alias_type where code = 'birth_name'), 'Full name (Walter, 2026-12-21)'
  from crv.person p
 where p.slug = 'phillips-h-lord' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Phillips Haynes Lord' and a.is_active);

update crv.person
   set born = date '1902-07-13', born_precision = 'day', died = date '1975-10-19', died_precision = 'day'
 where slug = 'phillips-h-lord' and is_active
   and (born is distinct from date '1902-07-13' or died is distinct from date '1975-10-19');

insert into crv.reference_source (source_type_id, title, accessed_on)
select 3, 'Walter (site owner), personal research', date '2026-12-21'
 where not exists (select 1 from crv.reference_source where title = 'Walter (site owner), personal research' and is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, confidence, notes)
select r.source_id, 'person', p.person_id::text, c.col, 'confirmed', 'Phillips Haynes Lord, 1902-07-13 to 1975-10-19'
  from crv.person p, crv.reference_source r, (values ('born'), ('died')) c(col)
 where p.slug = 'phillips-h-lord' and r.title = 'Walter (site owner), personal research' and r.is_active
   and not exists (select 1 from crv.citation x where x.source_id = r.source_id and x.table_name = 'person'
                    and x.record_id = p.person_id::text and x.column_name = c.col and x.is_active);

do $$ begin
  if exists (select 1 from crv.person where slug = 'philip-lord' and is_active) then
    raise exception 'V0098: duplicate still active';
  end if;
  if not exists (select 1 from crv.person where slug = 'phillips-h-lord' and born = date '1902-07-13' and died = date '1975-10-19') then
    raise exception 'V0098: dates not set';
  end if;
end $$;

select crv.queue_rebuild('person', 'phillips-h-lord', 'merge and dates (V0098)');

commit;
