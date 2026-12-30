-- V0143: the last two "Marian Kerby" spellings on Adventures of Topper become "Marion Kerby"
--
-- Walter, 2026-12-30. V0142 kept "Marion Kerby" as the character's name. One cast credit (Frances Chaney) and the show's
--   description still had the other spelling. "Marian Kerby" stays as the character's alternate name.
-- Safe to run again. Queues page rebuilds only for what it changes.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

with credit as (
  update crv.show_credit c set notes = replace(c.notes, 'Marian Kerby', 'Marion Kerby')
    from crv.show s where s.show_id = c.show_id and s.slug = 'adventures-of-topper' and c.notes like '%Marian Kerby%'
  returning c.person_id)
select crv.queue_rebuild('person', p.slug, 'V0143 character spelling') from credit join crv.person p using (person_id);

with changed as (
  update crv.show set description = replace(description, 'Marian Kerby', 'Marion Kerby')
   where slug = 'adventures-of-topper' and description like '%Marian Kerby%'
  returning slug)
select crv.queue_rebuild('show', slug, 'V0143 character spelling') from changed;

do $$ begin
  if not exists (select 1 from crv.show s join crv.show_credit c using (show_id)
                  where s.slug = 'adventures-of-topper' and s.description like '%Marion Kerby%' and c.notes like '%Marion Kerby%')
  then raise exception 'spelling not corrected'; end if;
end $$;

commit;
