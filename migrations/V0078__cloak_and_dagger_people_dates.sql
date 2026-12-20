-- V0078: Cloak and Dagger #21-22, new people and Friday dates (Walter, 2026-12-20: "add new people. use Herbert
-- Berghof"; "use friday dates")
--   New people (episode list at thegbcc.selfip.info): Mel Ferrer, Herbert Berghof (listed there as "Birdhof"),
--   Francis Robinson, Bill McShure (#21 "Wine of Freedom"); Boris Aplin, Paul Arnold, Jerry Jerrod (#22 "Windfall").
--   Credited as actors, billed after the existing cast.
--   Dates: #21 Friday October 13, 1950 and #22 Friday October 20, 1950 (the Friday schedule after the summer),
--   replacing Sunday October 15 and 22. Broadcast rows follow.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person (full_name, given_name, family_name, notes)
select v.f, v.g, v.l, 'Added at Walter''s request (V0078): Cloak and Dagger, 1950.' from (values
  ('Mel Ferrer', 'Mel', 'Ferrer'), ('Herbert Berghof', 'Herbert', 'Berghof'), ('Francis Robinson', 'Francis', 'Robinson'),
  ('Bill McShure', 'Bill', 'McShure'), ('Boris Aplin', 'Boris', 'Aplin'), ('Paul Arnold', 'Paul', 'Arnold'), ('Jerry Jerrod', 'Jerry', 'Jerrod')
) as v(f, g, l)
 where not exists (select 1 from crv.person p where lower(p.full_name) = lower(v.f) and p.is_active);

insert into crv.person_alias (person_id, alias_name, alias_type_id, notes)
select p.person_id, 'Herbert Birdhof', (select alias_type_id from crv.person_alias_type where code = 'misspelling'), 'As listed for Cloak and Dagger, October 1950'
  from crv.person p
 where lower(p.full_name) = 'herbert berghof' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Herbert Birdhof' and a.is_active);

insert into crv.episode_credit (episode_id, person_id, role_id, billing_order)
select e.episode_id, p.person_id, (select role_id from crv.credit_role where code = 'actor'), v.b
  from (values (21, 'Mel Ferrer', 10), (21, 'Herbert Berghof', 11), (21, 'Francis Robinson', 12), (21, 'Bill McShure', 13),
               (22, 'Boris Aplin', 10), (22, 'Paul Arnold', 11), (22, 'Jerry Jerrod', 12)) as v(num, f, b)
  join crv.show s on s.slug = 'cloak-and-dagger'
  join crv.episode e on e.show_id = s.show_id and e.episode_number = v.num and e.is_active
  join crv.person p on lower(p.full_name) = lower(v.f) and p.is_active
 where not exists (select 1 from crv.episode_credit x where x.episode_id = e.episode_id and x.person_id = p.person_id and x.is_active);

update crv.episode e set released = v.d, released_precision = 'day',
       notes = concat_ws(' ', e.notes, 'V0078: dated Friday ' || to_char(v.d, 'FMMonth FMDD, YYYY') || ' (previously Sunday ' || to_char(e.released, 'FMMonth FMDD') || ').')
  from (values (21, date '1950-10-13'), (22, date '1950-10-20')) as v(num, d), crv.show s
 where s.slug = 'cloak-and-dagger' and e.show_id = s.show_id and e.episode_number = v.num and e.released <> v.d;

update crv.broadcast b set air_date = e.released
  from crv.episode e join crv.show s using (show_id)
 where s.slug = 'cloak-and-dagger' and b.episode_id = e.episode_id and e.episode_number in (21, 22) and b.air_date <> e.released;

do $$ begin
  if (select count(*) from crv.episode_credit c join crv.episode e using (episode_id) join crv.show s using (show_id) join crv.person p using (person_id)
       where s.slug = 'cloak-and-dagger' and p.full_name in ('Mel Ferrer','Herbert Berghof','Francis Robinson','Bill McShure','Boris Aplin','Paul Arnold','Jerry Jerrod') and c.is_active) <> 7 then
    raise exception 'V0078: new credits missing';
  end if;
  if (select released from crv.episode e join crv.show s using (show_id) where s.slug = 'cloak-and-dagger' and e.episode_number = 22) <> date '1950-10-20' then
    raise exception 'V0078: dates not changed';
  end if;
end $$;

select crv.queue_rebuild('show', 'cloak-and-dagger', 'people and dates (V0078)');

commit;
