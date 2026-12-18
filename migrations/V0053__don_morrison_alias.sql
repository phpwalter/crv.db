-- V0053: "Don Morrison" is an alias of Donald Morrison (Walter, 2026-12-18)
-- Merges person #3164 Don Morrison into #3269 Donald Morrison. The old record is switched off (not deleted)
-- and recorded in crv.person_merge, so /people/don-morrison/ resolves to Donald Morrison.
-- "Don Morrison" becomes a Stage name alias (as with Herb Vigran and Jim Jordan), and the credits that came
-- from the old record keep it as their "credited as" name.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

drop table if exists _don;
create temp table _don on commit drop as
select 'episode'::text tbl, c.credit_id id from crv.episode_credit c
  join crv.person p on p.person_id = c.person_id and p.slug = 'don-morrison' and p.is_active
 where c.is_active
union all
select 'show', c.show_credit_id from crv.show_credit c
  join crv.person p on p.person_id = c.person_id and p.slug = 'don-morrison' and p.is_active
 where c.is_active;

select crv.merge_person(k.person_id, m.person_id, true, 'Walter: "Don Morrison" is an alias for "Donald Morrison"')
  from crv.person k, crv.person m
 where k.slug = 'donald-morrison' and k.is_active and m.slug = 'don-morrison' and m.is_active;

update crv.person_alias a
   set alias_type_id = (select alias_type_id from crv.person_alias_type where code = 'stage_name'),
       notes = 'Billed as Don Morrison'
  from crv.person k
 where k.person_id = a.person_id and k.slug = 'donald-morrison' and a.alias_name = 'Don Morrison';

update crv.episode_credit c set credited_alias_id = a.alias_id
  from _don d, crv.person k join crv.person_alias a on a.person_id = k.person_id and a.alias_name = 'Don Morrison'
 where d.tbl = 'episode' and c.credit_id = d.id and k.slug = 'donald-morrison' and c.person_id = k.person_id and c.credited_alias_id is null;

update crv.show_credit c set credited_alias_id = a.alias_id
  from _don d, crv.person k join crv.person_alias a on a.person_id = k.person_id and a.alias_name = 'Don Morrison'
 where d.tbl = 'show' and c.show_credit_id = d.id and k.slug = 'donald-morrison' and c.person_id = k.person_id and c.credited_alias_id is null;

select crv.queue_rebuild('show', x, 'Don Morrison merged (V0053)')
  from unnest(array['i-love-adventure', 'dangerous-assignment', 'lux', 'rocky-jordan', 'screen-directors-playhouse']) x;

commit;
