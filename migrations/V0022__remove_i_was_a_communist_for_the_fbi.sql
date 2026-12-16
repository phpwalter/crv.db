-- V0022: remove the show "I Was a Communist for the FBI" (i-was-a-communist-for-the-fbi) from the database
--
-- A hard delete, by Walter's explicit request (the usual rule is is_active = false). People are
-- kept. At the time of writing the show had no episodes, credits, characters, images, airings or
-- recordings: only the show row and its Anthology genre link, plus its rows in the legacy import
-- tables (migrate.old_show, old_list_ref, old_list_ref2). Anything that did hang off the show
-- would make this stop (foreign keys), rather than vanish unnoticed.
--
-- crv.show and crv.show_genre refuse deletes (trigger no_delete); the trigger is switched off for
-- this transaction only and back on before commit. Safe to run more than once: with the show gone
-- it does nothing.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

-- Nothing the show owns beyond its genre link may exist, or nothing changes.
do $$
declare
    sid bigint := (select show_id from crv.show where slug = 'i-was-a-communist-for-the-fbi');
begin
    if sid is null then
        raise notice 'V0022: i-was-a-communist-for-the-fbi is already gone';
        return;
    end if;
    if exists (select 1 from crv.episode where show_id = sid)
       or exists (select 1 from crv.show_character where show_id = sid)
       or exists (select 1 from crv.show_credit where show_id = sid)
       or exists (select 1 from crv.image where owner_show_id = sid)
       or exists (select 1 from crv.recording where show_id = sid)
       or exists (select 1 from crv.broadcast where show_id = sid)
       or exists (select 1 from crv.show_title where show_id = sid)
       or exists (select 1 from crv.show_category where show_id = sid)
       or exists (select 1 from crv.show_network_run where show_id = sid)
       or exists (select 1 from crv.show_sponsor where show_id = sid)
       or exists (select 1 from crv.show_image where show_id = sid)
       or exists (select 1 from crv.story_arc where show_id = sid) then
        raise exception 'V0022: i-was-a-communist-for-the-fbi has more than a genre link (episodes, characters, credits, titles, images...); review before deleting';
    end if;
end
$$;

alter table crv.show       disable trigger no_delete;
alter table crv.show_genre disable trigger no_delete;

delete from crv.show_genre       where show_id in (select show_id from crv.show where slug = 'i-was-a-communist-for-the-fbi');
delete from crv.show             where slug = 'i-was-a-communist-for-the-fbi';

alter table crv.show       enable trigger no_delete;
alter table crv.show_genre enable trigger no_delete;

-- The legacy import copy, so a re-import cannot bring it back.
delete from migrate.old_list_ref  where show_id in (select show_id from migrate.old_show where slug = 'i-was-a-communist-for-the-fbi');
delete from migrate.old_list_ref2 where show_id in (select show_id from migrate.old_show where slug = 'i-was-a-communist-for-the-fbi');
delete from migrate.old_show      where slug = 'i-was-a-communist-for-the-fbi';

commit;
