-- V0149: episodes tagged Historical show the tag again; the genre stays off the genre list
--
-- Walter, 2027-01-02: "if these were Historical, they should remain so". V0148 switched the whole genre off, which also took
--   the tag off 81 episodes of CBS Radio Mystery Theater.
-- New crv.genre.is_listed: false = the genre can still tag shows and episodes, but api.list_genres() leaves it out, so it has
--   no menu entry, tile or page. The site prints such a tag as plain text, without a link.
-- Historical becomes active again and unlisted. The three shows V0148 hid stay hidden. Safe to run again.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

alter table crv.genre add column if not exists is_listed boolean not null default true;
comment on column crv.genre.is_listed is 'In the genre list (menu, tiles, genre pages). False: still a tag on shows and episodes, shown as plain text.';

create or replace function api.list_genres()
 RETURNS TABLE(genre_id bigint, name text, slug text, description text, show_count bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select g.genre_id, g.genre_name, crv.slugify(g.genre_name), g.description,
           count(s.show_id) filter (where s.is_active and s.is_published)
      from crv.genre g
      left join crv.show_genre sg on sg.genre_id = g.genre_id and sg.is_active
      left join crv.show s on s.show_id = sg.show_id
     where g.is_active and g.is_listed
     group by g.genre_id, g.genre_name, g.description
     order by g.genre_name;
$function$;

with changed as (
  update crv.genre set is_active = true, is_listed = false
   where canonical_key = 'historical' and (not is_active or is_listed)
  returning genre_id)
select crv.queue_rebuild('episode', e.episode_id::text, 'V0149 genre tag back')
  from changed join crv.episode_genre eg using (genre_id) join crv.episode e using (episode_id) where eg.is_active and e.is_active;

do $$ begin
  if exists (select 1 from api.list_genres() where slug = 'historical')
     or not exists (select 1 from crv.genre where canonical_key = 'historical' and is_active and not is_listed)
  then raise exception 'Historical should be active and unlisted'; end if;
end $$;

commit;
