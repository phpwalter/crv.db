-- V0037: Escape's re-produced pairs keep their own voice notes; Kenneth Nelson joins The Aldrich Family
--
-- 1. Escape ran "Leiningen vs The Ants" (#24, #25) and "The Vanishing Lady" (#30, #31) twice in a week; the cast
--    lists were copied to both productions, so each carried the other's note. Per Walter (2026-12-17):
--      #24  Lou Merrill's "closing voice in show #25" is switched off (his other part stays)
--      #25  that note becomes "Closing voice"
--      #30  Hy Averback's "Signature voice in #31" is switched off; William Conrad's becomes "Signature voice"
--      #31  Hy Averback's becomes "Signature voice"; William Conrad's credit (that note was his only part) is switched off
-- 2. Kenneth Nelson, new person, Actor on The Aldrich Family (show credit).
-- Nothing is deleted. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table v37 (n int, who text, name_used text, act text, new_name text) on commit drop;
insert into v37 values
  (24, 'lou-merrill',    'closing voice in show #25', 'off',    null),
  (25, 'lou-merrill',    'closing voice in show #25', 'rename', 'Closing voice'),
  (30, 'hy-averback',    'Signature voice in #31',    'off',    null),
  (30, 'william-conrad', 'Signature voice in #30',    'rename', 'Signature voice'),
  (31, 'hy-averback',    'Signature voice in #31',    'rename', 'Signature voice'),
  (31, 'william-conrad', 'Signature voice in #30',    'credit off', null);

create temp table v37_hit on commit drop as
select v.*, ec.episode_character_id, cc.credit_character_id, x.credit_id
  from v37 v
  join crv.show s on s.slug = 'escape'
  join crv.episode e on e.show_id = s.show_id and e.episode_number = v.n
  join crv.episode_character ec on ec.episode_id = e.episode_id and ec.name_used = v.name_used and ec.is_active
  join crv.credit_character cc on cc.episode_character_id = ec.episode_character_id and cc.is_active
  join crv.episode_credit x on x.credit_id = cc.credit_id
  join crv.person p on p.person_id = x.person_id and p.slug = v.who;

update crv.episode_character ec set name_used = h.new_name
  from v37_hit h where h.act = 'rename' and ec.episode_character_id = h.episode_character_id;

update crv.credit_character cc set is_active = false
  from v37_hit h where h.act in ('off', 'credit off') and cc.credit_character_id = h.credit_character_id;
update crv.episode_character ec set is_active = false
  from v37_hit h where h.act in ('off', 'credit off') and ec.episode_character_id = h.episode_character_id;
update crv.episode_credit x set is_active = false
  from v37_hit h where h.act = 'credit off' and x.credit_id = h.credit_id;

-- Kenneth Nelson
insert into crv.person (full_name, given_name, family_name, notes)
select 'Kenneth Nelson', 'Kenneth', 'Nelson', 'Added by Walter: The Aldrich Family (V0037).'
 where not exists (select 1 from crv.person where lower(full_name) = 'kenneth nelson' and is_active);

insert into crv.show_credit (show_id, person_id, role_id)
select s.show_id, p.person_id, r.role_id
  from crv.show s
  join lateral (select person_id from crv.person where lower(full_name) = 'kenneth nelson' and is_active order by person_id limit 1) p on true
  join crv.credit_role r on r.role_name = 'Actor'
 where s.slug = 'aldrich'
   and not exists (select 1 from crv.show_credit c where c.show_id = s.show_id and c.person_id = p.person_id and c.role_id = r.role_id and c.is_active);

select crv.queue_rebuild('show', v.slug, 'cast notes') from (values ('escape'), ('aldrich')) as v(slug);
select crv.queue_rebuild('person', p.person_id::text, 'Escape voice notes')
  from crv.person p where p.slug in ('lou-merrill', 'hy-averback', 'william-conrad');

commit;
