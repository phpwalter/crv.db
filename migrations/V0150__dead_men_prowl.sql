-- V0150: the fifth Adventures by Morse serial is "Dead Men Prowl", not "The Dead Come to Life"
--
-- Walter, 2027-01-02: 'should use the the title "Dead Men Prowl"'. It is the name the recordings announce in every chapter
--   (review note 111, closed here) and already the title of its first chapter. The old name came from the migrated log.
-- Only the serial's title changes; the ten chapters (episodes 27 to 36) keep their own titles.
-- To undo: set the title back on that story_arc row and review note 111 back to open.
-- Safe to run again. Queues page rebuilds for the show, its ten chapters and the people credited on them.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table _renamed on commit drop as
with changed as (
  update crv.story_arc a set title = 'Dead Men Prowl'
    from crv.show s
   where s.show_id = a.show_id and s.slug = 'adventures-by-morse' and a.title = 'The Dead Come to Life'
  returning a.arc_id, s.slug)
select * from changed;

update migrate.review r
   set status = 'accepted_source', resolution = 'Serial renamed to Dead Men Prowl (V0150)', resolved_at = now()
  from crv.show s
 where s.show_id = r.show_id and s.slug = 'adventures-by-morse' and r.status = 'open'
   and r.field = 'story_arc.title' and r.source_value = 'Dead Men Prowl';

select crv.queue_rebuild('show', slug, 'V0150 serial renamed') from _renamed;
select crv.queue_rebuild('episode', e.episode_id::text, 'V0150 serial renamed')
  from _renamed join crv.episode e using (arc_id) where e.is_active;
select crv.queue_rebuild('person', p.slug, 'V0150 serial renamed')
  from (select distinct c.person_id from _renamed join crv.episode e using (arc_id) join crv.episode_credit c using (episode_id)
         where e.is_active and c.is_active) x join crv.person p using (person_id);

do $$ begin
  if (select count(*) from crv.story_arc a join crv.show s using (show_id)
       where s.slug = 'adventures-by-morse' and a.title = 'Dead Men Prowl' and a.is_active) <> 1
     or exists (select 1 from crv.story_arc a join crv.show s using (show_id)
                 where s.slug = 'adventures-by-morse' and a.title = 'The Dead Come to Life')
  then raise exception 'expected exactly one serial called Dead Men Prowl'; end if;
end $$;

commit;
