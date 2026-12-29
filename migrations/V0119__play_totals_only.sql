-- V0119: play counts are simple totals (Walter, 2026-12-29: "count plays in your own database as simple totals")
--
-- V0083 planned raw player events with a random id per browser and hashed IP addresses. None were ever stored.
-- Now a play adds 1 to its episode's row for the day, and nothing about the visitor is received or kept.
--   stats.episode_daily   episode, day, plays (the only thing written when someone listens)
--   stats.episode_total   lifetime plays and ranks, rebuilt from it by stats.refresh_totals() as before
-- Gone: stats.play_event, stats.daily_salt, stats.rollup_day, stats.ensure_partitions, and the completes, listeners
-- and seconds columns, which could only be filled by following a visitor. stats.seed_sample goes too, since it
-- filled those columns.
-- The sample plays stay until select stats.clear_sample(); is run.
-- What counts as a play is up to the player: 60 seconds heard, once per page visit.
-- Nightly job (to schedule at launch): select stats.refresh_totals();
-- Safe to run more than once.

begin;
set local lock_timeout = '5s';

-- Stop if real events were stored after all.
do $$
declare v_found boolean;
begin
    if to_regclass('stats.play_event') is not null then
        execute 'select exists (select 1 from stats.play_event)' into v_found;
        if v_found then raise exception 'V0119: stats.play_event is not empty'; end if;
    end if;
end $$;

drop function if exists api.record_play(bigint, uuid, text, integer, text, text, bigint);
drop function if exists stats.rollup_day(date);
drop function if exists stats.ensure_partitions(integer);
drop function if exists stats.seed_sample(double precision);
drop table if exists stats.play_event;
drop table if exists stats.daily_salt;

-- These three read the dropped columns; they are created again below.
drop function if exists api.show_play_stats(text);
drop function if exists api.play_stats_by_show();
drop view if exists stats.show_total;

alter table stats.episode_daily drop column if exists completes, drop column if exists listeners, drop column if exists seconds;
alter table stats.episode_total drop column if exists completes, drop column if exists listeners, drop column if exists seconds;
comment on schema stats is 'Play statistics: plays per episode per day, and lifetime totals. Nothing about visitors. Reached through api.* functions.';
comment on table stats.episode_daily is 'Plays per episode per day, added by api.record_play. is_sample marks test data.';

create view stats.show_total as
select e.show_id,
       sum(t.plays)::bigint                  as plays,
       count(*) filter (where t.plays >= 25) as ranked_episodes,
       bool_or(t.is_sample)                  as is_sample
  from stats.episode_total t
  join crv.episode e on e.episode_id = t.episode_id and e.is_active
 group by e.show_id;
alter view stats.show_total owner to crv_owner;

create or replace function stats.refresh_totals()
returns integer language plpgsql security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
declare n integer;
begin
  delete from stats.episode_total;
  insert into stats.episode_total (episode_id, plays, first_play, last_play, is_sample)
  select d.episode_id, sum(d.plays),
         min(d.day) filter (where d.plays > 0), max(d.day) filter (where d.plays > 0), bool_or(d.is_sample)
    from stats.episode_daily d
   group by d.episode_id;
  get diagnostics n = row_count;
  update stats.episode_total t set show_rank = r.show_rk, site_rank = r.site_rk
    from (select t2.episode_id,
                 rank() over (partition by e.show_id order by t2.plays desc) as show_rk,
                 rank() over (order by t2.plays desc)                        as site_rk
            from stats.episode_total t2 join crv.episode e on e.episode_id = t2.episode_id and e.is_active
           where t2.plays >= 25) r
   where r.episode_id = t.episode_id;
  return n;
end $$;
alter function stats.refresh_totals() owner to crv_owner;

create or replace function api.record_play(p_episode_id bigint)
returns boolean language plpgsql security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
begin
  if not exists (select 1 from crv.episode where episode_id = p_episode_id and is_active) then return false; end if;
  insert into stats.episode_daily as d (episode_id, day, plays) values (p_episode_id, current_date, 1)
  on conflict (episode_id, day) do update set plays = d.plays + 1;
  return true;
end $$;
alter function api.record_play(bigint) owner to crv_owner;
comment on function api.record_play(bigint) is 'Adds one play to the episode''s total for today. False when there is no such episode.';
revoke all on function api.record_play(bigint) from public;
grant execute on function api.record_play(bigint) to crv_app, crv_owner;

create function api.show_play_stats(p_show_slug text)
returns table (episode_id bigint, episode_number integer, title text, released date,
               plays bigint, show_rank integer, site_rank integer, site_ranked bigint, is_sample boolean)
language sql stable security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
  select e.episode_id, e.episode_number, e.title, e.released,
         coalesce(t.plays, 0), t.show_rank, t.site_rank,
         (select count(*) from stats.episode_total x where x.site_rank is not null),
         coalesce(t.is_sample, false)
    from crv.show s
    join crv.episode e on e.show_id = s.show_id and e.is_active
    left join stats.episode_total t on t.episode_id = e.episode_id
   where s.slug = p_show_slug and s.is_active
   order by t.show_rank nulls last, e.released, e.episode_number;
$$;
alter function api.show_play_stats(text) owner to crv_owner;
comment on function api.show_play_stats(text) is 'Lifetime plays, rank in the show and rank on the site for every active episode of a show; ranked first. The page decides the 25-play threshold.';
revoke all on function api.show_play_stats(text) from public;
grant execute on function api.show_play_stats(text) to crv_app, crv_owner;

create function api.play_stats_by_show()
returns table (show_id bigint, slug text, plays bigint, ranked_episodes bigint, is_sample boolean)
language sql stable security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
  select s.show_id, s.slug, coalesce(st.plays, 0), coalesce(st.ranked_episodes, 0), coalesce(st.is_sample, false)
    from crv.show s left join stats.show_total st on st.show_id = s.show_id
   where s.is_active
   order by coalesce(st.plays, 0) desc, s.slug;
$$;
alter function api.play_stats_by_show() owner to crv_owner;
comment on function api.play_stats_by_show() is 'Lifetime plays per active show.';
revoke all on function api.play_stats_by_show() from public;
grant execute on function api.play_stats_by_show() to crv_app, crv_owner;

-- Stop, and undo everything above, if anything that could follow a visitor is left.
do $$ begin
    if exists (select 1 from information_schema.columns
                where table_schema = 'stats' and column_name ~ '(listener|ip_hash|user_agent|salt)')
       or not has_function_privilege('crv_app', 'api.record_play(bigint)', 'execute') then
        raise exception 'V0119: play totals not set up';
    end if;
end $$;

commit;
