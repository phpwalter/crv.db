-- V0021: Little Orphan Annie and The Adventures of Superman move from Adventure to Children
--
-- Each show keeps one active genre: the Adventure link is switched off (not deleted)
-- and Children is added, or switched back on if it was there before. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

-- Both shows and the genre must exist, or nothing changes.
do $$
begin
    if (select count(*) from crv.show where slug in ('little-orphan-annie', 'superman') and is_active) <> 2
       or not exists (select 1 from crv.genre where canonical_key = 'children' and is_active) then
        raise exception 'V0021: little-orphan-annie, superman or the children genre is missing';
    end if;
end
$$;

update crv.show_genre sg set is_active = false
  from crv.show s, crv.genre g
 where sg.show_id = s.show_id and sg.genre_id = g.genre_id
   and s.slug in ('little-orphan-annie', 'superman') and g.canonical_key <> 'children' and sg.is_active;

update crv.show_genre sg set is_active = true
  from crv.show s, crv.genre g
 where sg.show_id = s.show_id and sg.genre_id = g.genre_id
   and s.slug in ('little-orphan-annie', 'superman') and g.canonical_key = 'children' and not sg.is_active;

insert into crv.show_genre (show_id, genre_id)
select s.show_id, g.genre_id
  from crv.show s, crv.genre g
 where s.slug in ('little-orphan-annie', 'superman') and g.canonical_key = 'children'
   and not exists (select 1 from crv.show_genre x where x.show_id = s.show_id and x.genre_id = g.genre_id);

select crv.queue_rebuild('show', s.slug, 'genre changed to Children')
  from crv.show s where s.slug in ('little-orphan-annie', 'superman');

commit;
