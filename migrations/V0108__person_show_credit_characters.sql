-- V0108: characters from show-level credits on person pages (Walter, 2026-12-24: "yes" to person pages matching the
-- show pages after V0107). crv.credit_note_characters() reads a performer's note as V0107 does: the text after "As "
-- and before the first ";", split on ", " ("As Batman, Inspector Henderson; source" -> {Batman, Inspector Henderson}).
-- crv.person_detail_by_id adds it to each show credit as "characters" (null when there are none). The rest of the
-- function is unchanged. Safe to run more than once.

begin;

create or replace function crv.credit_note_characters(p_notes text, p_is_performer boolean)
 returns text[]
 language sql
 immutable
as $function$
    select case when p_is_performer and p_notes like 'As %' then
             nullif(array(select btrim(t.part)
                            from unnest(string_to_array(split_part(substr(p_notes, 4), ';', 1), ', ')) with ordinality as t(part, k)
                           where btrim(t.part) <> ''
                           order by t.k), '{}'::text[])
           end;
$function$;

comment on function crv.credit_note_characters(text, boolean) is
  'Characters named in a performer''s show-credit note: "As X, Y; source" -> {X, Y}. Null for other notes and non-performers (V0108).';

create or replace function crv.person_detail_by_id(p_person_id bigint)
 returns jsonb
 language sql
 stable
as $function$
select jsonb_build_object(
  'person_id', p.person_id, 'slug', p.slug, 'folder_name', p.folder_name,
  'full_name', p.full_name, 'sort_name', p.sort_name,
  'given_name', p.given_name, 'middle_name', p.middle_name, 'family_name', p.family_name, 'suffix', p.suffix,
  'born', p.born, 'born_precision', p.born_precision, 'died', p.died, 'died_precision', p.died_precision, 'bio', p.bio,
  'aliases', (select jsonb_agg(jsonb_build_object('name', a.alias_name, 'type', t.type_name) order by a.alias_name)
                from crv.person_alias a join crv.person_alias_type t on t.alias_type_id = a.alias_type_id
               where a.person_id = p.person_id and a.is_active and t.is_displayed),
  'links', (select jsonb_agg(jsonb_build_object('source', l.source, 'id', l.external_id, 'url', l.url) order by l.source)
              from crv.person_identifier_link_v l where l.person_id = p.person_id),
  'portrait', (select jsonb_build_object('image_path', v.image_path, 'thumb_path', v.thumb_path, 'credit', v.credit,
                                         'may_publish', v.may_publish,
                                         'file_name', i.file_name, 'taken_year', v.taken_year,
                                         'taken_year_circa', v.taken_year_circa, 'rights', v.rights_name)
                 from crv.person_portrait_v v join crv.image i on i.image_id = v.image_id
                where v.person_id = p.person_id),
  'credit_summary', (select jsonb_object_agg(z.role_name, z.n)
                       from (select r.role_name, count(*) as n
                               from crv.episode_credit c
                               join crv.credit_role r on r.role_id = c.role_id
                               join crv.episode e on e.episode_id = c.episode_id
                              where c.person_id = p.person_id and c.is_active and e.is_active
                              group by r.role_name) z),
  'show_credits', (select jsonb_agg(jsonb_build_object('show_id', s.show_id, 'show', s.title, 'show_slug', s.slug,
                                                       'role', r.role_name, 'role_code', r.code, 'is_performer', r.is_performer,
                                                       'start', c.start_date, 'end', c.end_date,
                                                       'characters', to_jsonb(crv.credit_note_characters(c.notes, r.is_performer)))
                                    order by s.sort_title, r.role_id)
                     from crv.show_credit c
                     join crv.show s on s.show_id = c.show_id
                     join crv.credit_role r on r.role_id = c.role_id
                    where c.person_id = p.person_id and c.is_active and s.is_active),
  'episode_credits', (select jsonb_agg(q.x order by q.sort_show, q.released nulls last, q.num nulls last)
                        from (select s.sort_title as sort_show, e.released, e.episode_number as num,
                                     jsonb_build_object('episode_id', e.episode_id, 'show', s.title, 'show_slug', s.slug,
                                                        'number', e.episode_number,
                                                        'title', e.title, 'released', e.released,
                                                        'released_precision', e.released_precision,
                                                        'role', r.role_name, 'role_code', r.code, 'is_performer', r.is_performer,
                                                        'credited_as', al.alias_name,
                                                        'characters', (select jsonb_agg(ech.name_used)
                                                                         from crv.credit_character cc
                                                                         join crv.episode_character ech on ech.episode_character_id = cc.episode_character_id and ech.is_active
                                                                        where cc.credit_id = c.credit_id and cc.is_active)) as x
                                from crv.episode_credit c
                                join crv.show_episode_v e on e.episode_id = c.episode_id
                                join crv.show s on s.show_id = e.show_id
                                join crv.credit_role r on r.role_id = c.role_id
                                left join crv.person_alias al on al.alias_id = c.credited_alias_id
                               where c.person_id = p.person_id and c.is_active) q),
  'source_works', (select jsonb_agg(jsonb_build_object('source_work_id', w.source_work_id, 'title', w.title, 'type', w.work_type,
                                                       'year', w.published_year, 'role', r.role_name)
                                    order by w.published_year nulls last, w.sort_title)
                     from crv.source_work_credit c
                     join crv.source_work w on w.source_work_id = c.source_work_id
                     join crv.credit_role r on r.role_id = c.role_id
                    where c.person_id = p.person_id and c.is_active and w.is_active),
  'sources', crv.citations_for('person', p.person_id::text))
from crv.person p
where p.person_id = coalesce((select pm.into_person_id from crv.person_merge pm where pm.merged_person_id = p_person_id and pm.is_active), p_person_id) and p.is_active
$function$;

do $$ begin
  if not exists (select 1 from jsonb_array_elements(api.person_detail_by_slug('elvia-allman') -> 'show_credits') x
                  where x ->> 'show_slug' = 'abbott-and-costello' and x -> 'characters' ? 'Mrs. Niles') then
    raise exception 'V0108: Elvia Allman as Mrs. Niles missing';
  end if;
  if crv.credit_note_characters('As "Sapper"', false) is not null then
    raise exception 'V0108: non-performer note read as characters';
  end if;
end $$;

commit;
