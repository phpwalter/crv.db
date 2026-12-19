-- V0074: two Topper writers (Walter, 2026-12-19: "add Alan Sands (wrote the audition script) and Elizabeth Cobb (scripts)")
-- Both named in "The Adventures of Topper (1945) episode descriptions from newspapers" (manystrangetales.blogspot.com).
-- New people; series credits as Writer, since the source does not tie them to particular broadcasts.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person (full_name, given_name, family_name, notes)
select v.f, v.g, v.l, 'Added at Walter''s request (V0074): ' || v.n from (values
  ('Alan Sands', 'Alan', 'Sands', 'wrote the audition script for The Adventures of Topper (1945).'),
  ('Elizabeth Cobb', 'Elizabeth', 'Cobb', 'wrote scripts for The Adventures of Topper (1945).')
) as v(f, g, l, n)
 where not exists (select 1 from crv.person p where lower(p.full_name) = lower(v.f) and p.is_active);

insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, p.person_id, r.role_id, v.n
  from (values ('Alan Sands', 'Wrote the audition script'), ('Elizabeth Cobb', 'Scripts')) as v(f, n)
  join crv.person p on lower(p.full_name) = lower(v.f) and p.is_active
  join crv.show s on s.slug = 'adventures-of-topper'
  join crv.credit_role r on r.code = 'writer'
 where not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = p.person_id and x.role_id = r.role_id and x.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'show_credit', c.show_credit_id::text, null, 'probable'
  from crv.show_credit c join crv.person p using (person_id) join crv.show s using (show_id),
       crv.reference_source r
 where s.slug = 'adventures-of-topper' and p.full_name in ('Alan Sands', 'Elizabeth Cobb') and c.is_active
   and r.title = 'manystrangetales.blogspot.com: The Adventures of Topper (1945) episode descriptions from newspapers' and r.is_active
   and not exists (select 1 from crv.citation x where x.source_id = r.source_id and x.table_name = 'show_credit' and x.record_id = c.show_credit_id::text and x.is_active);

do $$ begin
  if (select count(*) from crv.show_credit c join crv.person p using (person_id) join crv.show s using (show_id)
       where s.slug = 'adventures-of-topper' and p.full_name in ('Alan Sands', 'Elizabeth Cobb') and c.is_active) <> 2 then
    raise exception 'V0074: Topper writer credits missing';
  end if;
end $$;

select crv.queue_rebuild('show', 'adventures-of-topper', 'writers added (V0074)');

commit;
