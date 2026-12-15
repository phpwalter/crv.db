-- V0009: cast and crew of a show, for show pages
--
--   api.show_people(slug)   everyone credited on the show itself or on its episodes,
--                           one row per person and role: episode count, years,
--                           characters played, primary portrait.
--
-- Safe to run more than once.

begin;

create or replace function api.show_people(p_slug text)
returns table (person_id bigint, slug text, full_name text, sort_name text, folder_name text,
               role_code text, role_name text, is_performer boolean,
               episodes bigint, first_year integer, last_year integer, show_credit boolean,
               characters text[], portrait_file text)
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
    with ep as (
        select c.person_id, c.role_id,
               count(distinct c.episode_id) as episodes,
               min(extract(year from e.released))::integer as first_year,
               max(extract(year from e.released))::integer as last_year
          from crv.episode_credit c
          join crv.episode e on e.episode_id = c.episode_id and e.is_active
         where e.show_id = v_show and c.is_active
         group by c.person_id, c.role_id
    ), sc as (
        select distinct c.person_id, c.role_id
          from crv.show_credit c
         where c.show_id = v_show and c.is_active
    ), who as (
        select coalesce(ep.person_id, sc.person_id) as person_id, coalesce(ep.role_id, sc.role_id) as role_id,
               coalesce(ep.episodes, 0) as episodes, ep.first_year, ep.last_year, sc.person_id is not null as show_credit
          from ep full join sc on sc.person_id = ep.person_id and sc.role_id = ep.role_id
    ), played as (
        select c.person_id, c.role_id,
               array_agg(distinct coalesce(ch.character_name, ec.name_used)
                         order by coalesce(ch.character_name, ec.name_used)) as characters
          from crv.credit_character cc
          join crv.episode_credit c on c.credit_id = cc.credit_id and c.is_active
          join crv.episode e on e.episode_id = c.episode_id and e.is_active and e.show_id = v_show
          join crv.episode_character ec on ec.episode_character_id = cc.episode_character_id and ec.is_active
          left join crv.show_character ch on ch.character_id = ec.character_id
         where cc.is_active and coalesce(ch.character_name, ec.name_used) is not null
         group by c.person_id, c.role_id
    )
    select p.person_id, p.slug, p.full_name, p.sort_name, p.folder_name,
           r.code, r.role_name, r.is_performer,
           w.episodes, w.first_year, w.last_year, w.show_credit,
           pl.characters,
           (select i.file_name from crv.person_image pi join crv.image i on i.image_id = pi.image_id
             where pi.person_id = p.person_id and pi.is_primary and pi.is_active and i.is_active limit 1)
      from who w
      join crv.person p on p.person_id = w.person_id and p.is_active
      join crv.credit_role r on r.role_id = w.role_id
      left join played pl on pl.person_id = w.person_id and pl.role_id = w.role_id
     order by r.is_performer desc, w.show_credit desc, w.episodes desc, p.sort_name;
end
$$;
alter function api.show_people(text) owner to crv_owner;
comment on function api.show_people(text) is
  'Cast and crew of a show by slug: one row per person and role from show and episode credits, with episode count, years, characters played and primary portrait. Performers first, then by episodes. CV404 for an unknown show.';
revoke all on function api.show_people(text) from public;
grant execute on function api.show_people(text) to crv_app, crv_owner;

commit;
