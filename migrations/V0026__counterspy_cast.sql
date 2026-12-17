-- V0026: Counterspy's two stars as show credits
--
-- Don MacLaughlin (person 993) as David Harding and Mandel Kramer (person 550) as Harry Peters,
-- Actor credits billed 1 and 2, the character in notes (show credits have no character field;
-- the characters themselves are V0025). Dates left open: sources agree MacLaughlin took over from
-- House Jameson after the first broadcast but give no date. Matched by name, not id, so this
-- runs on any copy. A credit the show already has is left alone. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.show_credit (show_id, person_id, role_id, billing_order, notes)
select s.show_id, p.person_id, r.role_id, v.billing, v.notes
  from (values ('Don MacLaughlin', 1, 'as David Harding'),
               ('Mandel Kramer',   2, 'as Harry Peters')) as v(name, billing, notes)
  join crv.person p      on p.full_name = v.name and p.is_active
  join crv.show s        on s.slug = 'counterspy'
  join crv.credit_role r on r.role_name = 'Actor'
 where not exists (select 1 from crv.show_credit c
                    where c.show_id = s.show_id and c.person_id = p.person_id and c.role_id = r.role_id and c.is_active);

select crv.queue_rebuild('show', 'counterspy', 'cast credited');

commit;
