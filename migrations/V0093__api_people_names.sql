-- V0093: api.people_names() for the research tools' name matching (RESEARCH.md section 7 and 10.7).
-- Every active person with their aliases, the shows they are credited on and their credited years, so a matcher can
-- check a new name against names, aliases and context (same era, same shows) through the API.
-- Safe to run more than once.

begin;

create or replace function api.people_names()
returns table (person_id bigint, slug text, full_name text, aliases text[], shows text[], first_year integer, last_year integer)
language sql stable security definer set search_path to 'crv', 'public', 'pg_temp' as $$
    with cr as (
        select c.person_id, s.slug, extract(year from coalesce(e.released, s.first_aired))::integer y
          from crv.episode_credit c join crv.episode e on e.episode_id = c.episode_id and e.is_active
          join crv.show s on s.show_id = e.show_id and s.is_active
         where c.is_active
        union all
        select c.person_id, s.slug, extract(year from s.first_aired)::integer
          from crv.show_credit c join crv.show s on s.show_id = c.show_id and s.is_active
         where c.is_active
    ), agg as (
        select cr.person_id, array_agg(distinct cr.slug) shows, min(cr.y) first_year, max(cr.y) last_year
          from cr group by cr.person_id
    ), al as (
        select a.person_id, array_agg(a.alias_name order by a.alias_name) aliases
          from crv.person_alias a where a.is_active group by a.person_id
    )
    select p.person_id, p.slug, p.full_name, coalesce(al.aliases, '{}'), coalesce(agg.shows, '{}'), agg.first_year, agg.last_year
      from crv.person p
      left join agg on agg.person_id = p.person_id
      left join al on al.person_id = p.person_id
     where p.is_active
     order by p.sort_name, p.person_id;
$$;
alter function api.people_names() owner to crv_owner;
revoke all on function api.people_names() from public;
grant execute on function api.people_names() to crv_app, crv_owner;

do $$ begin
  if (select count(*) from api.people_names()) < 1000 then
    raise exception 'V0093: api.people_names returned too few people';
  end if;
end $$;

commit;
