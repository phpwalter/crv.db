-- V0071: David Friedkin's dates (Walter, 2026-12-19)
--   #3311 David Friedkin: born 1912-03-08 (Kansas City, Missouri), died 1976-10-15 (Los Angeles).
--   Walter's note, confirmed by Wikipedia, "David Friedkin". Fills only empty dates. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set born = coalesce(born, date '1912-03-08'), born_precision = coalesce(born_precision, 'day'),
       died = coalesce(died, date '1976-10-15'), died_precision = coalesce(died_precision, 'day')
 where person_id = 3311 and (born is null or died is null);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select (select source_type_id from crv.reference_source_type where type_name = 'Website'),
       'en.wikipedia.org: David Friedkin', 'https://en.wikipedia.org/wiki/David_Friedkin', date '2026-12-19'
 where not exists (select 1 from crv.reference_source where url = 'https://en.wikipedia.org/wiki/David_Friedkin' and is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'person', '3311', c.col, 'confirmed'
  from crv.reference_source r, (values ('born'), ('died')) as c(col)
 where r.url = 'https://en.wikipedia.org/wiki/David_Friedkin' and r.is_active
   and not exists (select 1 from crv.citation ci where ci.table_name = 'person' and ci.record_id = '3311'
                     and ci.column_name = c.col and ci.source_id = r.source_id and ci.is_active);

do $$ begin
  if (select born from crv.person where person_id = 3311) is distinct from date '1912-03-08'
     or (select died from crv.person where person_id = 3311) is distinct from date '1976-10-15' then
    raise exception 'V0071: dates not recorded as expected';
  end if;
end $$;

select crv.queue_rebuild('person', '3311', 'dates (V0071)');

commit;
