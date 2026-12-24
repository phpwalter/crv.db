-- V0104: names and credits from Walter (2026-12-24).
--   "Larry Dobkin is the stage name for Lawrence Dobkin": larry-dobkin keeps its credited name; "Lawrence Dobkin" becomes
--     a birth-name alias (RESEARCH.md: the main name stays the credited name).
--   "Gabby Hayes is the stage name for George Hayes": new person Gabby Hayes (no credits yet), "George Hayes" as birth-name
--     alias, so later sources match him under either name.
--   Dick Tracy cast and crew list: everyone on it is already credited except John Ray as director and George Gunn as
--     writer, added here and cited to Walter. (His "M.C. Brockhaussen" is on file as M. C. Brockhausen; left as is.)
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person (full_name, given_name, family_name, notes)
select 'Gabby Hayes', 'Gabby', 'Hayes', 'Added at Walter''s request (V0104): stage name of George Hayes.'
 where not exists (select 1 from crv.person p where lower(p.full_name) = 'gabby hayes' and p.is_active);

insert into crv.person_alias (person_id, alias_name, alias_type_id, notes)
select p.person_id, v.alias, (select alias_type_id from crv.person_alias_type where code = 'birth_name'), v.note
  from (values ('larry-dobkin', 'Lawrence Dobkin', 'Given name (Walter, 2026-12-24)'),
               (null, 'George Hayes', 'Given name (Walter, 2026-12-24)')) v(slug, alias, note)
  join crv.person p on p.is_active and ((v.slug is not null and p.slug = v.slug) or (v.slug is null and lower(p.full_name) = 'gabby hayes'))
 where not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = v.alias and a.is_active);

insert into crv.show_credit (show_id, person_id, role_id, notes)
select s.show_id, p.person_id, r.role_id, 'From Walter''s Dick Tracy cast and crew list'
  from (values ('john-ray', 'director'), ('george-gunn', 'writer')) v(person, role)
  join crv.show s on s.slug = 'dick-tracy'
  join crv.person p on p.slug = v.person and p.is_active
  join crv.credit_role r on r.code = v.role
 where not exists (select 1 from crv.show_credit c where c.show_id = s.show_id and c.person_id = p.person_id and c.role_id = r.role_id and c.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, confidence, notes)
select rs.source_id, 'show_credit', c.show_credit_id::text, null, 'confirmed', 'Dick Tracy cast and crew list (2026-12-24)'
  from crv.show_credit c join crv.show s on s.show_id = c.show_id and s.slug = 'dick-tracy'
  join crv.person p on p.person_id = c.person_id and p.slug in ('john-ray', 'george-gunn')
  join crv.credit_role r on r.role_id = c.role_id and r.code in ('director', 'writer')
  join crv.reference_source rs on rs.title = 'Walter (site owner), personal research' and rs.is_active
 where c.is_active and c.notes = 'From Walter''s Dick Tracy cast and crew list'
   and not exists (select 1 from crv.citation x where x.source_id = rs.source_id and x.table_name = 'show_credit' and x.record_id = c.show_credit_id::text);

do $$ begin
  if (select count(*) from crv.person_alias a join crv.person p using (person_id)
       where a.is_active and ((p.slug = 'larry-dobkin' and a.alias_name = 'Lawrence Dobkin') or (p.full_name = 'Gabby Hayes' and a.alias_name = 'George Hayes'))) <> 2 then
    raise exception 'V0104: aliases missing';
  end if;
  if (select count(*) from crv.show_credit c join crv.show s using (show_id) where s.slug = 'dick-tracy' and c.is_active
       and c.notes = 'From Walter''s Dick Tracy cast and crew list') <> 2 then
    raise exception 'V0104: Dick Tracy credits missing';
  end if;
end $$;

select crv.queue_rebuild('show', 'dick-tracy', 'credits (V0104)');
select crv.queue_rebuild('person', s, 'alias or credit (V0104)') from unnest(array['larry-dobkin', 'john-ray', 'george-gunn']) s;

commit;
