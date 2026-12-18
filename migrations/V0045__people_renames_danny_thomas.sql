-- V0045: four people from Walter's list (2026-12-18)
--
--   #800  Herb Vigran      -> Herbert Vigran, alias Herb Vigran (Stage name)
--   #2244 F. Chase Taylor  -> Frederick Chase Taylor, alias F. Chase Taylor (Stage name)
--         Walter wrote "Francis"; Wikipedia (Stoopnagle and Budd) gives Frederick Chase Taylor,
--         1897-10-04 – 1950-05-28, who signed his name F. Chase Taylor. Using Frederick; say if not.
--   #4593 James Edwards    -> James Edward Jordan (no alias: "James Edwards" is a misreading)
--         Kept apart from Jim Jordan (#2389) until Walter says they are the same man.
--   new   Danny Thomas
-- Slugs stay as they are (kept on rename). Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person set full_name = 'Herbert Vigran', given_name = 'Herbert', middle_name = null, family_name = 'Vigran'
 where person_id = 800 and full_name <> 'Herbert Vigran';

update crv.person set full_name = 'Frederick Chase Taylor', given_name = 'Frederick', middle_name = 'Chase', family_name = 'Taylor',
       born = coalesce(born, date '1897-10-04'), born_precision = coalesce(born_precision, 'day'),
       died = coalesce(died, date '1950-05-28'), died_precision = coalesce(died_precision, 'day')
 where person_id = 2244 and full_name <> 'Frederick Chase Taylor';

update crv.person set full_name = 'James Edward Jordan', given_name = 'James', middle_name = 'Edward', family_name = 'Jordan'
 where person_id = 4593 and full_name <> 'James Edward Jordan';

insert into crv.person_alias (person_id, alias_name, alias_type_id)
select v.pid, v.alias, 1 from (values (800, 'Herb Vigran'), (2244, 'F. Chase Taylor')) as v(pid, alias)
 where not exists (select 1 from crv.person_alias a where a.person_id = v.pid and lower(a.alias_name) = lower(v.alias) and a.is_active);

insert into crv.person (full_name, given_name, family_name, notes)
select 'Danny Thomas', 'Danny', 'Thomas', 'Added at Walter''s request (V0045).'
 where not exists (select 1 from crv.person where lower(full_name) = 'danny thomas' and is_active);

do $$ begin
  if (select count(*) from crv.person where person_id in (800, 2244, 4593)
        and full_name in ('Herbert Vigran', 'Frederick Chase Taylor', 'James Edward Jordan')) <> 3 then raise exception 'renames incomplete'; end if;
  if (select count(*) from crv.person_alias where person_id in (800, 2244) and is_active and alias_name in ('Herb Vigran', 'F. Chase Taylor')) <> 2 then raise exception 'aliases incomplete'; end if;
end $$;

select crv.queue_rebuild('person', x::text, 'renamed (V0045)') from unnest(array[800, 2244, 4593]) as x;

commit;
