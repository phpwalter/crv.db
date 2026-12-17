-- V0041: Amos 'n' Andy announcers
--
-- From Walter's list (2026-12-17, after Wikipedia's Amos 'n' Andy article): Bill Hay, Del Sharbutt, Harlow Wilcox,
-- Carlton KaDell (Walter's list spells it Carleton), Art Gilmore, John Lake, Ken Carpenter, Ken Niles.
-- Bill Hay and John Lake are new people; the rest are on file. Show credits, role Announcer, billed in list order.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person (full_name, given_name, family_name, notes)
select v.n, v.g, v.f, 'Added as an Amos ''n'' Andy announcer (V0041).'
  from (values ('Bill Hay', 'Bill', 'Hay'), ('John Lake', 'John', 'Lake')) as v(n, g, f)
 where not exists (select 1 from crv.person p where lower(p.full_name) = lower(v.n) and p.is_active);

insert into crv.show_credit (show_id, person_id, role_id, billing_order)
select s.show_id, p.person_id, r.role_id, v.b
  from (values ('Bill Hay', 1), ('Del Sharbutt', 2), ('Harlow Wilcox', 3), ('Carlton KaDell', 4),
               ('Art Gilmore', 5), ('John Lake', 6), ('Ken Carpenter', 7), ('Ken Niles', 8)) as v(n, b)
  join crv.show s on s.slug = 'amos-and-andy'
  join lateral (select person_id from crv.person p where p.is_active and lower(p.full_name) = lower(v.n) order by person_id limit 1) p on true
  join crv.credit_role r on r.role_name = 'Announcer'
 where not exists (select 1 from crv.show_credit c where c.show_id = s.show_id and c.person_id = p.person_id and c.role_id = r.role_id and c.is_active);

do $$ begin
  if (select count(*) from crv.show_credit c join crv.show s using(show_id) join crv.credit_role r using(role_id)
       where s.slug = 'amos-and-andy' and r.role_name = 'Announcer' and c.is_active) < 8
  then raise exception 'V0041: not every announcer was credited'; end if;
end $$;

select crv.queue_rebuild('show', 'amos-and-andy', 'announcers credited');

commit;
