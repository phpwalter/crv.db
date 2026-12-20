-- V0085: site-wide ranks (Walter, 2026-12-20: "EPISODE Page: PLAYS has a show ranking, add a site ranking /
-- SHOW Page: remove ANTHOLOGY column, add Site Ranking")
--   stats.episode_total.site_rank   an episode's rank among every episode on the site (25+ plays only)
--   api.show_play_stats              now also returns site_rank (and the number of ranked episodes site-wide)
--   api.show_play_summary(slug)      a show's lifetime plays and its rank among all shows (25+ plays)
-- stats.refresh_totals() fills site_rank; this migration runs it once.
-- Safe to run more than once.

begin;

alter table stats.episode_total add column if not exists site_rank integer;
comment on column stats.episode_total.site_rank is 'Rank among every active episode on the site by lifetime plays (25+ plays only).';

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

drop function if exists api.show_play_stats(text);
create function api.show_play_stats(p_show_slug text)
returns table (episode_id bigint, episode_number integer, title text, released date,
               plays bigint, completes bigint, listeners bigint, show_rank integer, site_rank integer,
               site_ranked bigint, is_sample boolean)
language sql stable security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
  select e.episode_id, e.episode_number, e.title, e.released,
         coalesce(t.plays, 0), coalesce(t.completes, 0), coalesce(t.listeners, 0), t.show_rank, t.site_rank,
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

drop function if exists api.show_play_summary(text);
create function api.show_play_summary(p_show_slug text)
returns table (show_id bigint, slug text, plays bigint, site_rank bigint, ranked_shows bigint, is_sample boolean)
language sql stable security definer set search_path to 'stats', 'crv', 'pg_temp' as $$
  with totals as (
    select s.show_id, s.slug, coalesce(st.plays, 0)::bigint as plays, coalesce(st.is_sample, false) as is_sample
      from crv.show s left join stats.show_total st on st.show_id = s.show_id
     where s.is_active),
  ranked as (
    select t.*, case when t.plays >= 25 then rank() over (order by t.plays desc) end as site_rank
      from totals t)
  select r.show_id, r.slug, r.plays, r.site_rank,
         (select count(*) from totals where plays >= 25), r.is_sample
    from ranked r
   where r.slug = p_show_slug;
$$;
alter function api.show_play_summary(text) owner to crv_owner;
comment on function api.show_play_summary(text) is 'A show''s lifetime plays and its rank among all active shows (25+ plays only), with the number of ranked shows.';
revoke all on function api.show_play_summary(text) from public;
grant execute on function api.show_play_summary(text) to crv_app, crv_owner;

select stats.refresh_totals();

do $$ begin
  if not exists (select 1 from stats.episode_total where site_rank = 1) then raise exception 'V0085: no site ranks'; end if;
  if (select site_rank from api.show_play_summary('escape')) is null then raise exception 'V0085: no show rank for escape'; end if;
end $$;

commit;
