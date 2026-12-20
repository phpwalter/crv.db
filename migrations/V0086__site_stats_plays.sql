-- V0086: total plays in the site stats (Walter, 2026-12-20: "the HOME page needs an overall play count. add it
-- after the EPISODE count")
--   api.site_stats() gains plays: lifetime plays across every episode (stats.episode_total), for GET /v1/stats.
-- Safe to run more than once.

begin;

drop function if exists api.site_stats();
create function api.site_stats()
returns table (shows bigint, genres bigint, episodes bigint, episodes_surviving bigint, episodes_on_hand bigint,
               recordings bigint, recordings_on_hand bigint, people bigint, people_with_portraits bigint,
               characters bigint, plays bigint)
language sql stable security definer set search_path to 'crv', 'public', 'pg_temp' as $$
    select
        (select count(*) from crv.show where is_active),
        (select count(distinct sg.genre_id) from crv.show_genre sg join crv.show s on s.show_id = sg.show_id
          where sg.is_active and s.is_active),
        (select count(*) from crv.episode_list_v),
        (select count(*) from crv.episode_list_v where survives),
        (select count(*) from crv.episode_list_v where on_hand),
        (select count(*) from crv.recording where is_active),
        (select count(*) from crv.recording where is_active and is_on_hand),
        (select count(*) from crv.person where is_active),
        (select count(distinct pi.person_id) from crv.person_image pi join crv.person p on p.person_id = pi.person_id
          where pi.is_active and p.is_active),
        (select count(*) from crv.show_character where is_active),
        (select coalesce(sum(t.plays), 0)::bigint from stats.episode_total t
           join crv.episode e on e.episode_id = t.episode_id and e.is_active);
$$;
alter function api.site_stats() owner to crv_owner;
comment on function api.site_stats() is 'Home-page counts: shows, genres, episodes, recordings, people, characters and lifetime plays.';
revoke all on function api.site_stats() from public;
grant execute on function api.site_stats() to crv_app, crv_owner;

do $$ begin
  if (select plays from api.site_stats()) is null then raise exception 'V0086: plays missing'; end if;
end $$;

commit;
