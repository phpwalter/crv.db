-- V0067: Tony Barrett's birth name and dates (Walter, 2026-12-19)
--   #335 Tony Barrett: alias "Martin Lefkowitz" (Birth name); born 1916-05-24 (New York City),
--   died 1974-11-16 (Los Angeles). Walter's note, confirmed by Wikipedia, "Tony Barrett".
--   Fills only empty dates. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set born = coalesce(born, date '1916-05-24'), born_precision = coalesce(born_precision, 'day'),
       died = coalesce(died, date '1974-11-16'), died_precision = coalesce(died_precision, 'day')
 where person_id = 335 and (born is null or died is null);

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select 335, 'Martin Lefkowitz', (select alias_type_id from crv.person_alias_type where code = 'birth_name')
 where not exists (select 1 from crv.person_alias a where a.person_id = 335 and lower(a.alias_name) = 'martin lefkowitz' and a.is_active);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select (select source_type_id from crv.reference_source_type where type_name = 'Website'),
       'en.wikipedia.org: Tony Barrett', 'https://en.wikipedia.org/wiki/Tony_Barrett', date '2026-12-19'
 where not exists (select 1 from crv.reference_source where url = 'https://en.wikipedia.org/wiki/Tony_Barrett' and is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'person', '335', c.col, 'confirmed'
  from crv.reference_source r, (values ('born'), ('died')) as c(col)
 where r.url = 'https://en.wikipedia.org/wiki/Tony_Barrett' and r.is_active
   and not exists (select 1 from crv.citation ci where ci.table_name = 'person' and ci.record_id = '335'
                     and ci.column_name = c.col and ci.source_id = r.source_id and ci.is_active);

do $$ begin
  if (select born from crv.person where person_id = 335) is distinct from date '1916-05-24'
     or (select died from crv.person where person_id = 335) is distinct from date '1974-11-16' then
    raise exception 'V0067: dates not recorded as expected';
  end if;
  if (select count(*) from crv.person_alias where person_id = 335 and is_active and alias_name = 'Martin Lefkowitz') <> 1 then
    raise exception 'V0067: birth name missing';
  end if;
end $$;

select crv.queue_rebuild('person', '335', 'birth name and dates (V0067)');

commit;
