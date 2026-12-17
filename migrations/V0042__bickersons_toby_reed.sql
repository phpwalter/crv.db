-- V0042: Toby Reed, announcer on The Bickersons
--
-- Walter's list (2026-12-17) names Marvin Miller, Toby Reed and John Holbrook as The Bickersons' announcers.
-- Miller and Holbrook were already credited (V0031); Toby Reed is a new person with an Announcer show credit.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person (full_name, given_name, family_name, notes)
select 'Toby Reed', 'Toby', 'Reed', 'Added as a Bickersons announcer (V0042).'
 where not exists (select 1 from crv.person where lower(full_name) = 'toby reed' and is_active);

insert into crv.show_credit (show_id, person_id, role_id)
select s.show_id, p.person_id, r.role_id
  from crv.show s
  join lateral (select person_id from crv.person where lower(full_name) = 'toby reed' and is_active order by person_id limit 1) p on true
  join crv.credit_role r on r.role_name = 'Announcer'
 where s.slug = 'bickersons'
   and not exists (select 1 from crv.show_credit c where c.show_id = s.show_id and c.person_id = p.person_id and c.role_id = r.role_id and c.is_active);

select crv.queue_rebuild('show', 'bickersons', 'announcer credited');

commit;
