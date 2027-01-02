-- V0148: World News Today, You Are There and You Can't Do Business with Hitler leave the website, and so does the Historical genre
--
-- Walter, 2027-01-01: mark the three shows "as inactive and remove HISTORICAL from genre list". They are the only visible
--   shows in Historical. Done as in V0144: is_published = false, so nothing is deleted.
-- The genre is switched off (is_active = false), which takes it out of api.list_genres(). 81 episodes of CBS Radio Mystery
--   Theater are also tagged Historical. Their tags stay stored, but no longer show or link (V0145).
-- To undo: set is_published = true on the three shows and is_active = true on the genre.
-- Safe to run again. Queues page rebuilds for the shows, the people credited on them and the tagged episodes.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table _hidden on commit drop as
with changed as (
  update crv.show set is_published = false
   where slug in ('world-news-today', 'you-are-there', 'you-cant-do-business-with-hitler') and is_published
  returning show_id, slug)
select * from changed;

do $$ begin
  if exists (select 1 from crv.show s join crv.show_genre sg using (show_id) join crv.genre g using (genre_id)
              where g.canonical_key = 'historical' and sg.is_active and s.is_active and s.is_published)
  then raise exception 'a visible show is still in Historical'; end if;
end $$;

select crv.queue_rebuild('show', slug, 'V0148 show hidden') from _hidden;
select crv.queue_rebuild('person', p.slug, 'V0148 show hidden')
  from (select distinct c.person_id from _hidden join crv.show_credit c using (show_id) where c.is_active) x join crv.person p using (person_id);

with off as (update crv.genre set is_active = false where canonical_key = 'historical' and is_active returning genre_id)
select crv.queue_rebuild('episode', e.episode_id::text, 'V0148 genre switched off')
  from off join crv.episode_genre eg using (genre_id) join crv.episode e using (episode_id) where eg.is_active and e.is_active;

do $$ begin
  if exists (select 1 from api.list_genres() where slug = 'historical')
     or exists (select 1 from api.list_shows() where slug in ('world-news-today', 'you-are-there', 'you-cant-do-business-with-hitler'))
  then raise exception 'not hidden'; end if;
end $$;

commit;
