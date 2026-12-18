-- V0044: Ray Buffum, writer and director of A Man Named Jordan
--
-- RadioGOLDINdex credits Ray Buffum as writer and director on all four known 1945 recordings
-- (February 28, March 5, March 7 and April 11). Walter approved him as a new person (2026-12-18).
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person (full_name, given_name, family_name, notes)
select 'Ray Buffum', 'Ray', 'Buffum', 'Writer and director of A Man Named Jordan (RadioGOLDINdex). Added V0044.'
 where not exists (select 1 from crv.person where lower(full_name) = 'ray buffum' and is_active);

insert into crv.show_credit (show_id, person_id, role_id)
select s.show_id, p.person_id, r.role_id
  from crv.show s
  join lateral (select person_id from crv.person where lower(full_name) = 'ray buffum' and is_active order by person_id limit 1) p on true
  join crv.credit_role r on r.role_name in ('Writer', 'Director')
 where s.slug = 'a-man-named-jordan'
   and not exists (select 1 from crv.show_credit c where c.show_id = s.show_id and c.person_id = p.person_id and c.role_id = r.role_id and c.is_active);

insert into crv.episode_credit (episode_id, person_id, role_id, billing_order)
select e.episode_id, p.person_id, r.role_id, case r.role_name when 'Writer' then 2 else 3 end
  from crv.show s
  join crv.episode e on e.show_id = s.show_id and e.is_active
   and e.released in (date '1945-02-28', date '1945-03-05', date '1945-03-07', date '1945-04-11')
  join lateral (select person_id from crv.person where lower(full_name) = 'ray buffum' and is_active order by person_id limit 1) p on true
  join crv.credit_role r on r.role_name in ('Writer', 'Director')
 where s.slug = 'a-man-named-jordan'
   and not exists (select 1 from crv.episode_credit c where c.episode_id = e.episode_id and c.person_id = p.person_id and c.role_id = r.role_id);

do $$ begin
  if (select count(*) from crv.episode_credit c join crv.episode e using (episode_id) join crv.show s using (show_id)
       join crv.person p using (person_id) where s.slug = 'a-man-named-jordan' and lower(p.full_name) = 'ray buffum') <> 8
  then raise exception 'expected 8 Ray Buffum episode credits'; end if;
end $$;

select crv.queue_rebuild('show', 'a-man-named-jordan', 'Ray Buffum credited');

commit;
