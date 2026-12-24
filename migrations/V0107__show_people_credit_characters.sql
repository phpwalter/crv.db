-- V0107: characters from show-level credits on show and cast pages.
-- A performer's show credit can name the parts in its note: "As Mrs. Niles; Dunning, On the Air (1998), p. 20",
-- "As Batman, Inspector Henderson", "As Superman / Clark Kent". api.show_people listed characters only from episode
-- credits, so these never reached the site (Walter, 2026-12-24: "make the show and cast pages display these
-- characters"). The text after "As " and before the first ";" is split on ", "; a name with " / " or parentheses
-- stays whole. Episode characters come first, then any from the note not already there, in the note's order.
-- Replaces the function; safe to run more than once.

begin;

create or replace function api.show_people(p_slug text)
 returns table(person_id bigint, slug text, full_name text, sort_name text, folder_name text, role_code text, role_name text, is_performer boolean, episodes bigint, first_year integer, last_year integer, show_credit boolean, characters text[], portrait_file text)
 language plpgsql
 stable security definer
 set search_path to 'crv', 'public', 'pg_temp'
as $function$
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
          join crv.show_episode_v e on e.episode_id = c.episode_id and e.show_id = v_show
         where c.is_active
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
          join crv.show_episode_v e on e.episode_id = c.episode_id and e.show_id = v_show
          join crv.episode_character ec on ec.episode_character_id = cc.episode_character_id and ec.is_active
          left join crv.show_character ch on ch.character_id = ec.character_id
         where cc.is_active and coalesce(ch.character_name, ec.name_used) is not null
         group by c.person_id, c.role_id
    ), noted as (
        -- "As X, Y; source" on a performer's show credit -> X, Y (first mention kept, in the note's order)
        select n.person_id, n.role_id, array_agg(n.name order by n.ord) as characters
          from (select c.person_id, c.role_id, btrim(part) as name, min(c.show_credit_id * 1000 + k) as ord
                  from crv.show_credit c
                  join crv.credit_role r on r.role_id = c.role_id and r.is_performer
                  cross join lateral unnest(string_to_array(split_part(substr(c.notes, 4), ';', 1), ', ')) with ordinality as t(part, k)
                 where c.show_id = v_show and c.is_active and c.notes like 'As %' and btrim(part) <> ''
                 group by c.person_id, c.role_id, btrim(part)) n
         group by n.person_id, n.role_id
    )
    select p.person_id, p.slug, p.full_name, p.sort_name, p.folder_name,
           r.code, r.role_name, r.is_performer,
           w.episodes, w.first_year, w.last_year, w.show_credit,
           case when pl.characters is null and nt.characters is null then null
                else coalesce(pl.characters, '{}'::text[])
                     || coalesce(array(select x from unnest(nt.characters) with ordinality as u(x, o)
                                        where pl.characters is null or not x = any (pl.characters) order by o), '{}'::text[])
           end,
           (select i.file_name from crv.person_image pi join crv.image i on i.image_id = pi.image_id
             where pi.person_id = p.person_id and pi.is_primary and pi.is_active and i.is_active limit 1)
      from who w
      join crv.person p on p.person_id = w.person_id and p.is_active
      join crv.credit_role r on r.role_id = w.role_id
      left join played pl on pl.person_id = w.person_id and pl.role_id = w.role_id
      left join noted nt on nt.person_id = w.person_id and nt.role_id = w.role_id
     order by r.is_performer desc, w.show_credit desc, w.episodes desc, p.sort_name;
end
$function$;

do $$ begin
  if not exists (select 1 from api.show_people('abbott-and-costello') where full_name = 'Elvia Allman' and characters @> array['Mrs. Niles']) then
    raise exception 'V0107: Elvia Allman as Mrs. Niles missing';
  end if;
end $$;

commit;
