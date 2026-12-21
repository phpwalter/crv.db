-- V0101: shows that are in the database but not on the website (Walter, 2026-12-21: add Dunning's other shows "but do
-- not make them active on the website").
--
-- crv.show.is_published: true = built into the site (every show so far); false = kept in the database, reachable by
-- slug through the API for research and admin use, but left out of the site's show list, genre counts and site
-- totals. is_active keeps its meaning (switched off = treated as deleted). Safe to run more than once.

begin;

alter table crv.show add column if not exists is_published boolean not null default true;
comment on column crv.show.is_published is 'Built into the website. False: in the database (research, admin) but not listed on the site.';

create or replace function api.list_shows()
 RETURNS TABLE(show_id bigint, title text, sort_title text, slug text, format text, genre_name text, genre_slug text, description text, first_aired date, first_aired_precision text, last_aired date, last_aired_precision text, episodes_produced integer, episodes_logged bigint, episodes_on_hand bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select s.show_id, s.title, s.sort_title, s.slug, f.format_name,
           g.genre_name, nullif(crv.slugify(g.genre_name), ''), s.description,
           s.first_aired, s.first_aired_precision, s.last_aired, s.last_aired_precision,
           s.episodes_produced, c.episodes_logged, c.episodes_on_hand
      from crv.show s
      join crv.show_format f on f.format_id = s.format_id
      left join lateral (select g.genre_name
                           from crv.show_genre sg join crv.genre g on g.genre_id = sg.genre_id and g.is_active
                          where sg.show_id = s.show_id and sg.is_active
                          order by g.genre_name limit 1) g on true
      left join crv.show_completeness_v c on c.show_id = s.show_id
     where s.is_active and s.is_published
     order by s.sort_title;
$function$;

create or replace function api.list_genres()
 RETURNS TABLE(genre_id bigint, name text, slug text, description text, show_count bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select g.genre_id, g.genre_name, crv.slugify(g.genre_name), g.description,
           count(s.show_id) filter (where s.is_active and s.is_published)
      from crv.genre g
      left join crv.show_genre sg on sg.genre_id = g.genre_id and sg.is_active
      left join crv.show s on s.show_id = sg.show_id
     where g.is_active
     group by g.genre_id, g.genre_name, g.description
     order by g.genre_name;
$function$;

create or replace function api.site_stats()
 RETURNS TABLE(shows bigint, genres bigint, episodes bigint, episodes_surviving bigint, episodes_on_hand bigint, recordings bigint, recordings_on_hand bigint, people bigint, people_with_portraits bigint, characters bigint, plays bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select
        (select count(*) from crv.show where is_active and is_published),
        (select count(distinct sg.genre_id) from crv.show_genre sg join crv.show s on s.show_id = sg.show_id
          where sg.is_active and s.is_active and s.is_published),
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
$function$;

do $$ begin
  if exists (select 1 from crv.show where is_active and not is_published) and
     (select count(*) from api.list_shows()) <> (select count(*) from crv.show where is_active and is_published) then
    raise exception 'V0101: list_shows still lists unpublished shows';
  end if;
  if (select count(*) from api.list_shows()) <> (select count(*) from crv.show where is_active and is_published) then
    raise exception 'V0101: list_shows count wrong';
  end if;
end $$;

commit;
