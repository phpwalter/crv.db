-- V0146: two rare cases in V0145's hidden people, found in review
--
-- 1. A credit that was itself switched off on an unpublished show no longer makes a person hidden. Credits switched off
--    together with their show (is_active = false on the show) still do.
-- 2. The people list counts a credit on an episode whose own show is hidden when a visible show presents that episode, as the
--    person's page already does.
-- Neither case exists in the data on 2026-12-30, so nothing visible changes. Safe to run again.

begin;

create or replace view crv.hidden_person_v as
select p.person_id
  from crv.person p
 where p.is_active
   and (exists (select 1 from crv.show_credit c join crv.show s on s.show_id = c.show_id
                 where c.person_id = p.person_id and (c.is_active or not s.is_active) and not (s.is_active and s.is_published))
     or exists (select 1 from crv.episode_credit c join crv.episode e on e.episode_id = c.episode_id join crv.show s on s.show_id = e.show_id
                 where c.person_id = p.person_id and ((c.is_active and e.is_active) or not s.is_active) and not (s.is_active and s.is_published)))
   and not exists (select 1 from crv.show_credit c join crv.show s on s.show_id = c.show_id
                    where c.person_id = p.person_id and c.is_active and s.is_active and s.is_published)
   and not exists (select 1 from crv.episode_credit c join crv.show_episode_v e on e.episode_id = c.episode_id
                     join crv.show s on s.show_id = e.show_id and s.is_published
                    where c.person_id = p.person_id and c.is_active)
   and not exists (select 1 from crv.source_work_credit c join crv.source_work w on w.source_work_id = c.source_work_id
                    where c.person_id = p.person_id and c.is_active and w.is_active);

CREATE OR REPLACE FUNCTION api.list_people(p_limit integer DEFAULT 100, p_offset integer DEFAULT 0)
 RETURNS TABLE(person_id bigint, slug text, full_name text, sort_name text, folder_name text, born date, born_precision text, died date, died_precision text, portrait_file text, credits bigint, modified_at timestamp with time zone, total bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'crv', 'public', 'pg_temp'
AS $function$
    select p.person_id, p.slug, p.full_name, p.sort_name, p.folder_name,
           p.born, p.born_precision, p.died, p.died_precision,
           (select i.file_name from crv.person_image pi join crv.image i on i.image_id = pi.image_id
             where pi.person_id = p.person_id and pi.is_primary and pi.is_active and i.is_active limit 1),
           (select count(*) from crv.episode_credit c join crv.episode e on e.episode_id = c.episode_id
             where c.person_id = p.person_id and c.is_active and e.is_active
               and (exists (select 1 from crv.show s where s.show_id = e.show_id and s.is_active and s.is_published)
                 or exists (select 1 from crv.show_episode_share x join crv.show s on s.show_id = x.show_id
                             where x.episode_id = e.episode_id and x.is_active and s.is_active and s.is_published)))
         + (select count(*) from crv.show_credit c join crv.show s on s.show_id = c.show_id
             where c.person_id = p.person_id and c.is_active and s.is_active and s.is_published),
           p.modified_at,
           count(*) over ()
      from crv.person p
     where p.is_active and not exists (select 1 from crv.hidden_person_v h where h.person_id = p.person_id)
     order by p.sort_name, p.person_id
     limit least(greatest(p_limit, 1), 1000) offset greatest(p_offset, 0);
$function$;

commit;
