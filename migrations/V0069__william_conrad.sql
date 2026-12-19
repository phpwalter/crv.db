-- V0069: William Conrad's birth name and dates (Walter, 2026-12-19)
--   #315 William Conrad: alias "John William Cann Jr." (Birth name); born 1920-09-27 (Louisville, Kentucky),
--   died 1994-02-11 (Los Angeles). Walter's note, confirmed by Wikipedia, "William Conrad".
--   Fills only empty dates. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person
   set born = coalesce(born, date '1920-09-27'), born_precision = coalesce(born_precision, 'day'),
       died = coalesce(died, date '1994-02-11'), died_precision = coalesce(died_precision, 'day')
 where person_id = 315 and (born is null or died is null);

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select 315, 'John William Cann Jr.', (select alias_type_id from crv.person_alias_type where code = 'birth_name')
 where not exists (select 1 from crv.person_alias a where a.person_id = 315 and lower(a.alias_name) = 'john william cann jr.' and a.is_active);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select (select source_type_id from crv.reference_source_type where type_name = 'Website'),
       'en.wikipedia.org: William Conrad', 'https://en.wikipedia.org/wiki/William_Conrad', date '2026-12-19'
 where not exists (select 1 from crv.reference_source where url = 'https://en.wikipedia.org/wiki/William_Conrad' and is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'person', '315', c.col, 'confirmed'
  from crv.reference_source r, (values ('born'), ('died')) as c(col)
 where r.url = 'https://en.wikipedia.org/wiki/William_Conrad' and r.is_active
   and not exists (select 1 from crv.citation ci where ci.table_name = 'person' and ci.record_id = '315'
                     and ci.column_name = c.col and ci.source_id = r.source_id and ci.is_active);

do $$ begin
  if (select born from crv.person where person_id = 315) is distinct from date '1920-09-27'
     or (select died from crv.person where person_id = 315) is distinct from date '1994-02-11' then
    raise exception 'V0069: dates not recorded as expected';
  end if;
  if (select count(*) from crv.person_alias where person_id = 315 and is_active and alias_name = 'John William Cann Jr.') <> 1 then
    raise exception 'V0069: birth name missing';
  end if;
end $$;

select crv.queue_rebuild('person', '315', 'birth name and dates (V0069)');

commit;
