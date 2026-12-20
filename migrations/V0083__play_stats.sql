-- V0083: play statistics (Walter, 2026-12-20: "this looks great. also, put in random values for testing and
-- presentation review")
--
-- A separate schema, stats, owned by crv_owner, reached only through api.* functions (security definer), the same
-- as the catalog.
--   stats.play_event     raw events from the player (start / progress / complete), append-only, monthly partitions.
--                        listener_id is a random browser id now and becomes the account id when accounts arrive.
--                        IPs are never stored: ip_hash is sha256(daily salt || ip), the salt kept one day.
--   stats.episode_daily  one row per episode per day, written by stats.rollup_day().
--   stats.episode_total  lifetime totals and rank within the show, written by stats.refresh_totals(); pages read this.
--   stats.show_total     view: plays per show.
-- Counting rules (stats.rollup_day): a play is a listener reaching 60 seconds (or completing); the same listener on
-- the same episode within 30 minutes counts once; user agents that look like bots are ignored.
-- Ranks: only episodes with 25+ plays are ranked, within their show.
-- Nightly job (to schedule later): select stats.rollup_day(current_date - 1); select stats.refresh_totals();
--
-- SAMPLE DATA: stats.seed_sample() fills episode_daily with random, clearly marked rows (is_sample = true) for the
-- surviving episodes over the last two years, so the pages can be built and reviewed. This migration seeds once.
-- Remove it all with: select stats.clear_sample();
-- Safe to run more than once.

begin;

create schema if not exists stats authorization crv_owner;
comment on schema stats is 'Play statistics: raw player events, daily and lifetime totals. Reached through api.* functions.';

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
create table if not exists stats.play_event (
  event_id     bigint generated always as identity,
  episode_id   bigint      not null references crv.episode (episode_id),
  listener_id  uuid        not null,
  event        text        not null check (event in ('start', 'progress', 'complete')),
  position_s   integer     check (position_s between 0 and 86400),
  occurred_at  timestamptz not null default now(),
  ip_hash      text,
  user_agent   text,
  api_key_id   bigint,
  primary key (event_id, occurred_at)
) partition by range (occurred_at);
alter table stats.play_event owner to crv_owner;
create index if not exists play_event_episode_time_ix on stats.play_event (episode_id, occurred_at);
comment on table stats.play_event is 'Raw player events, append-only, partitioned by month. No raw IP addresses.';

create table if not exists stats.play_event_default partition of stats.play_event default;
alter table stats.play_event_default owner to crv_owner;

create table if not exists stats.daily_salt (
  day   date primary key,
  salt  text not null
);
alter table stats.daily_salt owner to crv_owner;
comment on table stats.daily_salt is 'One random salt per day for hashing IP addresses; rows older than two days are removed.';

create table if not exists stats.episode_daily (
  episode_id  bigint  not null references crv.episode (episode_id),
  day         date    not null,
  plays       integer not null default 0,
  completes   integer not null default 0,
  listeners   integer not null default 0,
  seconds     bigint  not null default 0,
  is_sample   boolean not null default false,
  primary key (episode_id, day)
);
alter table stats.episode_daily owner to crv_owner;
create index if not exists episode_daily_day_ix on stats.episode_daily (day);
comment on table stats.episode_daily is 'Counted plays per episode per day (stats.rollup_day). is_sample marks test data.';

create table if not exists stats.episode_total (
  episode_id  bigint primary key references crv.episode (episode_id),
  plays       bigint  not null default 0,
  completes   bigint  not null default 0,
  listeners   bigint  not null default 0,
  seconds     bigint  not null default 0,
  show_rank   integer,
  first_play  date,
  last_play   date,
  is_sample   boolean not null default false,
  updated_at  timestamptz not null default now()
);
alter table stats.episode_total owner to crv_owner;
comment on table stats.episode_total is 'Lifetime totals per episode and rank within its show (25+ plays only); rebuilt by stats.refresh_totals().';

create or replace view stats.show_total as
select e.show_id,
       sum(t.plays)::bigint                               as plays,
       sum(t.completes)::bigint                           as completes,
       count(*) filter (where t.plays >= 25)              as ranked_episodes,
       bool_or(t.is_sample)                               as is_sample
  from stats.episode_total t
  join crv.episode e on e.episode_id = t.episode_id and e.is_active
 group by e.show_id;
alter view stats.show_total owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Partitions: one per month, created ahead
-- ---------------------------------------------------------------------------
create or replace function stats.ensure_partitions(months_ahead integer default 12)
returns integer language plpgsql security definer set search_path to 'stats', 'pg_temp' as $$
declare m date; n integer := 0; nm text;
begin
  for i in 0..months_ahead loop
    m := (date_trunc('month', current_date) + make_interval(months => i))::date;
    nm := 'play_event_' || to_char(m, 'YYYY_MM');
    if to_regclass('stats.' || nm) is null then
      execute format('create table stats.%I partition of stats.play_event for values from (%L) to (%L)',
                     nm, m, (m + interval '1 month')::date);
      execute format('alter table stats.%I owner to crv_owner', nm);
      n := n + 1;
    end if;
  end loop;
  return n;
end $$;
alter function stats.ensure_partitions(integer) owner to crv_owner;
select stats.ensure_partitions(12);

-- ---------------------------------------------------------------------------
-- Nightly roll-up and lifetime totals
-- ---------------------------------------------------------------------------
create or replace function stats.rollup_day(p_day date)
returns integer language plpgsql security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
declare n integer;
begin
  delete from stats.episode_daily where day = p_day and not is_sample;
  insert into stats.episode_daily (episode_id, day, plays, completes, listeners, seconds)
  select x.episode_id, p_day,
         count(distinct (x.listener_id, x.slot)) filter (where x.max_pos >= 60 or x.completed),
         count(distinct x.listener_id) filter (where x.completed),
         count(distinct x.listener_id),
         coalesce(sum(x.max_pos), 0)
    from (select e.episode_id, e.listener_id,
                 floor(extract(epoch from e.occurred_at) / 1800) as slot,
                 max(coalesce(e.position_s, 0))                as max_pos,
                 bool_or(e.event = 'complete')                 as completed
            from stats.play_event e
           where e.occurred_at >= p_day and e.occurred_at < p_day + 1
             and coalesce(e.user_agent, '') !~* '(bot|crawl|spider|slurp|preview|monitor)'
           group by 1, 2, 3) x
   group by x.episode_id
  on conflict (episode_id, day) do update
     set plays = episode_daily.plays + excluded.plays, completes = episode_daily.completes + excluded.completes,
         listeners = episode_daily.listeners + excluded.listeners, seconds = episode_daily.seconds + excluded.seconds;
  get diagnostics n = row_count;
  delete from stats.daily_salt where day < current_date - 1;
  return n;
end $$;
alter function stats.rollup_day(date) owner to crv_owner;

create or replace function stats.refresh_totals()
returns integer language plpgsql security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
declare n integer;
begin
  delete from stats.episode_total;
  insert into stats.episode_total (episode_id, plays, completes, listeners, seconds, first_play, last_play, is_sample)
  select d.episode_id, sum(d.plays), sum(d.completes), sum(d.listeners), sum(d.seconds),
         min(d.day) filter (where d.plays > 0), max(d.day) filter (where d.plays > 0), bool_or(d.is_sample)
    from stats.episode_daily d
   group by d.episode_id;
  get diagnostics n = row_count;
  update stats.episode_total t set show_rank = r.rk
    from (select t2.episode_id, rank() over (partition by e.show_id order by t2.plays desc) as rk
            from stats.episode_total t2 join crv.episode e on e.episode_id = t2.episode_id and e.is_active
           where t2.plays >= 25) r
   where r.episode_id = t.episode_id;
  return n;
end $$;
alter function stats.refresh_totals() owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Sample data
-- ---------------------------------------------------------------------------
create or replace function stats.seed_sample(p_seed double precision default 0.42)
returns integer language plpgsql security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
declare n integer;
begin
  perform setseed(p_seed);
  delete from stats.episode_daily where is_sample;
  with show_pop as (
         select s.show_id, 0.15 + 0.85 * power(random(), 1.5) as f from crv.show s where s.is_active),
       ep as (
         select e.episode_id, floor(sp.f * 6000 * power(random(), 3))::integer as p
           from crv.episode e join show_pop sp on sp.show_id = e.show_id
          where e.is_active and e.survives),
       k as (
         select episode_id, p, least(p, 40) as k from ep where p > 0),
       rows_ as (
         select k.episode_id, k.p, k.k, g.i,
                (current_date - 1 - floor((g.i - 1) * (730.0 / k.k) + random() * greatest(730.0 / k.k - 1, 0))::integer) as day
           from k, generate_series(1, k.k) as g(i)),
       split as (
         select episode_id, day, (p / k) + case when i = 1 then p % k else 0 end as plays from rows_)
  insert into stats.episode_daily (episode_id, day, plays, completes, listeners, seconds, is_sample)
  select episode_id, day, plays,
         round(plays * (0.35 + 0.45 * random()))::integer,
         greatest(1, round(plays * (0.70 + 0.25 * random())))::integer,
         (plays * (900 + floor(random() * 900)))::bigint,
         true
    from split
  on conflict (episode_id, day) do nothing;
  get diagnostics n = row_count;
  perform stats.refresh_totals();
  return n;
end $$;
alter function stats.seed_sample(double precision) owner to crv_owner;
comment on function stats.seed_sample(double precision) is 'TEST DATA: random daily plays for surviving episodes, marked is_sample. Remove with stats.clear_sample().';

create or replace function stats.clear_sample()
returns integer language plpgsql security definer set search_path to 'stats', 'pg_temp' as $$
declare n integer;
begin
  delete from stats.episode_daily where is_sample;
  get diagnostics n = row_count;
  perform stats.refresh_totals();
  return n;
end $$;
alter function stats.clear_sample() owner to crv_owner;

-- ---------------------------------------------------------------------------
-- API: write events, read counts
-- ---------------------------------------------------------------------------
drop function if exists api.record_play(bigint, uuid, text, integer, text, text, bigint);
create function api.record_play(p_episode_id bigint, p_listener_id uuid, p_event text, p_position_s integer,
                                p_ip text default null, p_user_agent text default null, p_api_key_id bigint default null)
returns boolean language plpgsql security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
declare v_salt text;
begin
  if p_event not in ('start', 'progress', 'complete') then return false; end if;
  if not exists (select 1 from crv.episode where episode_id = p_episode_id and is_active) then return false; end if;
  if p_ip is not null then
    select salt into v_salt from stats.daily_salt where day = current_date;
    if v_salt is null then
      insert into stats.daily_salt (day, salt) values (current_date, encode(sha256(gen_random_uuid()::text::bytea), 'hex'))
      on conflict (day) do nothing;
      select salt into v_salt from stats.daily_salt where day = current_date;
    end if;
  end if;
  insert into stats.play_event (episode_id, listener_id, event, position_s, ip_hash, user_agent, api_key_id)
  values (p_episode_id, p_listener_id, p_event, least(greatest(coalesce(p_position_s, 0), 0), 86400),
          case when p_ip is null then null else encode(sha256(convert_to(v_salt || p_ip, 'UTF8')), 'hex') end,
          left(p_user_agent, 300), p_api_key_id);
  return true;
end $$;
alter function api.record_play(bigint, uuid, text, integer, text, text, bigint) owner to crv_owner;
comment on function api.record_play(bigint, uuid, text, integer, text, text, bigint) is 'Player event (start/progress/complete). The IP is hashed with a daily salt, never stored.';
revoke all on function api.record_play(bigint, uuid, text, integer, text, text, bigint) from public;
grant execute on function api.record_play(bigint, uuid, text, integer, text, text, bigint) to crv_app, crv_owner;

drop function if exists api.show_play_stats(text);
create function api.show_play_stats(p_show_slug text)
returns table (episode_id bigint, episode_number integer, title text, released date,
               plays bigint, completes bigint, listeners bigint, show_rank integer, is_sample boolean)
language sql stable security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
  select e.episode_id, e.episode_number, e.title, e.released,
         coalesce(t.plays, 0), coalesce(t.completes, 0), coalesce(t.listeners, 0), t.show_rank, coalesce(t.is_sample, false)
    from crv.show s
    join crv.episode e on e.show_id = s.show_id and e.is_active
    left join stats.episode_total t on t.episode_id = e.episode_id
   where s.slug = p_show_slug and s.is_active
   order by t.show_rank nulls last, e.released, e.episode_number;
$$;
alter function api.show_play_stats(text) owner to crv_owner;
comment on function api.show_play_stats(text) is 'Lifetime plays and rank for every active episode of a show; ranked first. The page decides the 25-play threshold.';
revoke all on function api.show_play_stats(text) from public;
grant execute on function api.show_play_stats(text) to crv_app, crv_owner;

drop function if exists api.play_stats_by_show();
create function api.play_stats_by_show()
returns table (show_id bigint, slug text, plays bigint, completes bigint, ranked_episodes bigint, is_sample boolean)
language sql stable security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
  select s.show_id, s.slug, coalesce(st.plays, 0), coalesce(st.completes, 0), coalesce(st.ranked_episodes, 0), coalesce(st.is_sample, false)
    from crv.show s left join stats.show_total st on st.show_id = s.show_id
   where s.is_active
   order by coalesce(st.plays, 0) desc, s.slug;
$$;
alter function api.play_stats_by_show() owner to crv_owner;
comment on function api.play_stats_by_show() is 'Lifetime plays per active show, for show pages and the nightly stats files.';
revoke all on function api.play_stats_by_show() from public;
grant execute on function api.play_stats_by_show() to crv_app, crv_owner;

-- ---------------------------------------------------------------------------
-- Seed once
-- ---------------------------------------------------------------------------
select stats.seed_sample(0.42) where not exists (select 1 from stats.episode_daily where is_sample);

do $$ begin
  if (select count(*) from stats.episode_total) = 0 then raise exception 'V0083: no totals'; end if;
  if not exists (select 1 from stats.episode_total where show_rank = 1) then raise exception 'V0083: no ranks'; end if;
  if to_regclass('stats.play_event_' || to_char(current_date, 'YYYY_MM')) is null then raise exception 'V0083: partition'; end if;
end $$;

commit;
