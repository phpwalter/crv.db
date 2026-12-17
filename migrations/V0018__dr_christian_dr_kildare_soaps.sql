-- V0018: Dr. Christian and The Story of Dr. Kildare move from Anthology to Soaps
--
-- Each show keeps one active genre: the Anthology link is switched off (not deleted)
-- and Soaps is added, or switched back on if it was there before. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

-- Both shows and the genre must exist, or nothing changes.
do $$
begin
    if (select count(*) from crv.show where slug in ('dr-christian', 'dr-kildare') and is_active) <> 2
       or not exists (select 1 from crv.genre where canonical_key = 'soaps' and is_active) then
        raise exception 'V0018: dr-christian, dr-kildare or the soaps genre is missing';
    end if;
end
$$;

update crv.show_genre sg set is_active = false
  from crv.show s, crv.genre g
 where sg.show_id = s.show_id and sg.genre_id = g.genre_id
   and s.slug in ('dr-christian', 'dr-kildare') and g.canonical_key <> 'soaps' and sg.is_active;

update crv.show_genre sg set is_active = true
  from crv.show s, crv.genre g
 where sg.show_id = s.show_id and sg.genre_id = g.genre_id
   and s.slug in ('dr-christian', 'dr-kildare') and g.canonical_key = 'soaps' and not sg.is_active;

insert into crv.show_genre (show_id, genre_id)
select s.show_id, g.genre_id
  from crv.show s, crv.genre g
 where s.slug in ('dr-christian', 'dr-kildare') and g.canonical_key = 'soaps'
   and not exists (select 1 from crv.show_genre x where x.show_id = s.show_id and x.genre_id = g.genre_id);

select crv.queue_rebuild('show', s.slug, 'genre changed to Soaps')
  from crv.show s where s.slug in ('dr-christian', 'dr-kildare');

commit;
