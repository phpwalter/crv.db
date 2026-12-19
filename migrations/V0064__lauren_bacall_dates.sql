-- V0064: Lauren Bacall's birth and death dates (Walter, 2026-12-19)
--   #3254 Lauren Bacall: born 1924-09-16 (the Bronx, New York City), died 2014-08-12 (New York City).
--   Source: Wikipedia, "Lauren Bacall". Fills only empty dates. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set born = coalesce(born, date '1924-09-16'), born_precision = coalesce(born_precision, 'day'),
       died = coalesce(died, date '2014-08-12'), died_precision = coalesce(died_precision, 'day')
 where person_id = 3254 and (born is null or died is null);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select (select source_type_id from crv.reference_source_type where type_name = 'Website'),
       'en.wikipedia.org: Lauren Bacall', 'https://en.wikipedia.org/wiki/Lauren_Bacall', date '2026-12-19'
 where not exists (select 1 from crv.reference_source where url = 'https://en.wikipedia.org/wiki/Lauren_Bacall' and is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'person', '3254', c.col, 'confirmed'
  from crv.reference_source r, (values ('born'), ('died')) as c(col)
 where r.url = 'https://en.wikipedia.org/wiki/Lauren_Bacall' and r.is_active
   and not exists (select 1 from crv.citation ci where ci.table_name = 'person' and ci.record_id = '3254'
                     and ci.column_name = c.col and ci.source_id = r.source_id and ci.is_active);

do $$ begin
  if (select born from crv.person where person_id = 3254) is distinct from date '1924-09-16'
     or (select died from crv.person where person_id = 3254) is distinct from date '2014-08-12' then
    raise exception 'V0064: dates not recorded as expected';
  end if;
  if (select count(*) from crv.citation where table_name = 'person' and record_id = '3254' and column_name in ('born', 'died') and is_active) < 2 then
    raise exception 'V0064: citations missing';
  end if;
end $$;

select crv.queue_rebuild('person', '3254', 'dates (V0064)');

commit;
