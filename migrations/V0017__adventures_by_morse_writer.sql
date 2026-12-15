-- V0017: Carlton E. Morse as writer of every Adventures by Morse episode
--
-- The series is Morse's own (it carries his name),
-- but its 52 episodes had no writer credits, so its Writers page would be empty.
-- Credits him on each active episode that has no writer yet. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, is_uncredited, is_confirmed, notes)
select e.episode_id, p.person_id, r.role_id, 1, false, true, 'Morse wrote every episode of the series'
  from crv.episode e
  join crv.show s on s.show_id = e.show_id and s.slug = 'adventures-by-morse'
  join crv.person p on p.slug = 'carlton-e-morse'
  join crv.credit_role r on r.code = 'writer'
 where e.is_active
   and not exists (select 1 from crv.episode_credit c
                    where c.episode_id = e.episode_id and c.role_id = r.role_id and c.is_active);

commit;
