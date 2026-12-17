-- V0027: api.set_person_identifier, so a person's IDs on outside sites (IMDb, Wikidata, ...) can
-- be set through the API (crv.person_identifier, crv.external_source; shown on person pages).
--
--   api.set_person_identifier(slug, source code, external id, notes)
--     -> (person_slug, source, external_id, url, replaced_id, changed)
--
-- One active ID per person and source: a different one switches the old row off (returned as
-- replaced_id). An ID already held by another person is refused (CV409). Setting an ID the person
-- already has changes nothing (changed = false). IMDb IDs must look like nm1234567 and Wikidata IDs
-- like Q12345. Needs a user (crv.require_user). Queues the person's page for rebuild.
-- Safe to run more than once.

begin;

create or replace function api.set_person_identifier(
    p_slug text, p_source text, p_external_id text, p_notes text default null)
returns table (person_slug text, source text, external_id text, url text, replaced_id text, changed boolean)
language plpgsql security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    v_person   bigint;
    v_source   smallint;
    v_template text;
    v_id       text := btrim(coalesce(p_external_id, ''));
    v_owner    bigint;
    v_active   boolean;
    v_old      text;
begin
    perform crv.require_user();

    select p.person_id into v_person from crv.person p where p.slug = p_slug and p.is_active;
    if v_person is null then
        raise exception 'Person "%" not found', p_slug using errcode = 'CV404';
    end if;
    select s.source_id, s.url_template into v_source, v_template
      from crv.external_source s where s.code = p_source and s.is_active;
    if v_source is null then
        raise exception 'unknown source "%"', p_source using errcode = 'CV400';
    end if;
    if v_id = '' then
        raise exception 'an external id is required' using errcode = 'CV400';
    end if;
    if p_source = 'imdb' and v_id !~ '^nm[0-9]{7,8}$' then
        raise exception 'an IMDb person id looks like nm0469608, not "%"', v_id using errcode = 'CV400';
    end if;
    if p_source = 'wikidata' and v_id !~ '^Q[0-9]+$' then
        raise exception 'a Wikidata id looks like Q11880745, not "%"', v_id using errcode = 'CV400';
    end if;

    select x.person_id, x.is_active into v_owner, v_active
      from crv.person_identifier x where x.source_id = v_source and x.external_id = v_id;
    if v_owner is not null and v_owner <> v_person then
        raise exception '% id % already belongs to %', p_source, v_id,
            (select p.slug from crv.person p where p.person_id = v_owner) using errcode = 'CV409';
    end if;

    -- One active id per person and source: a different one is switched off, not deleted.
    select x.external_id into v_old from crv.person_identifier x
     where x.person_id = v_person and x.source_id = v_source and x.is_active and x.external_id <> v_id
     limit 1;
    update crv.person_identifier x set is_active = false
     where x.person_id = v_person and x.source_id = v_source and x.is_active and x.external_id <> v_id;

    if v_owner is null then
        insert into crv.person_identifier (person_id, source_id, external_id, notes)
        values (v_person, v_source, v_id, nullif(btrim(p_notes), ''));
    elsif not v_active then
        update crv.person_identifier x set is_active = true, notes = coalesce(nullif(btrim(p_notes), ''), x.notes)
         where x.source_id = v_source and x.external_id = v_id;
    end if;

    if v_owner is null or not v_active or v_old is not null then
        perform crv.queue_rebuild('person', v_person::text, p_source || ' id set');
    end if;
    return query select p_slug, p_source, v_id, replace(v_template, '{id}', v_id), v_old,
                        (v_owner is null or not v_active or v_old is not null);
end
$$;

grant execute on function api.set_person_identifier(text, text, text, text) to crv_app, crv_owner;

commit;
