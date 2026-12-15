-- V0011: every full episode record of a show, paged
--
--   api.show_episode_details(slug, limit, offset)
--       one row per active episode, by number: the same JSON as api.episode_detail,
--       plus the total. Lets the site generator build episode pages in a few calls
--       per show instead of one call per episode.
--
-- Safe to run more than once.

begin;

create or replace function api.show_episode_details(p_slug text, p_limit integer default 200, p_offset integer default 0)
returns table (episode_id bigint, detail jsonb, total bigint)
language plpgsql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare v_show bigint;
begin
    select s.show_id into v_show from crv.show s where s.slug = p_slug and s.is_active;
    if v_show is null then
        raise exception 'Show "%" not found', p_slug using errcode = 'CV404';
    end if;
    return query
    select e.episode_id, crv.episode_detail(e.episode_id), count(*) over ()
      from crv.episode e
     where e.show_id = v_show and e.is_active
     order by e.episode_number nulls last, e.released nulls last, e.episode_id
     limit least(greatest(p_limit, 1), 500) offset greatest(p_offset, 0);
end
$$;
alter function api.show_episode_details(text, integer, integer) owner to crv_owner;
comment on function api.show_episode_details(text, integer, integer) is
  'Full episode records (as api.episode_detail) of one show by number, paged (max 500), with the total. CV404 for an unknown show.';
revoke all on function api.show_episode_details(text, integer, integer) from public;
grant execute on function api.show_episode_details(text, integer, integer) to crv_app, crv_owner;

commit;
