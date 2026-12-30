-- V0144: the three "Other" shows leave the website
--
-- Walter, 2026-12-30: 'deactivate all "Other" shows'. These are the only published shows whose genre is Other; the other
--   shows with that genre were never published.
-- Uses is_published (V0101), which takes a show out of the site's show list, genre counts and totals. Nothing is deleted, and
--   the show and its credits stay readable by slug. is_active is left alone because it means "treated as deleted".
-- To undo: update crv.show set is_published = true where slug in (the three below).
-- Safe to run again. Queues page rebuilds for the shows it hides and the people credited on them.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table _hidden on commit drop as
with changed as (
  update crv.show set is_published = false
   where slug in ('bill-sterns-sports-newsreel', 'ripleys-believe-it-or-not', 'walter-winchell-show') and is_published
  returning show_id, slug)
select * from changed;

select crv.queue_rebuild('show', slug, 'V0144 show hidden') from _hidden;
select crv.queue_rebuild('person', p.slug, 'V0144 show hidden')
  from (select distinct c.person_id from _hidden join crv.show_credit c using (show_id) where c.is_active) x join crv.person p using (person_id);

do $$ begin
  if exists (select 1 from api.list_shows() where genre_name = 'Other') then raise exception 'an Other show is still published'; end if;
end $$;

commit;
