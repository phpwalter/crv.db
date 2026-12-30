-- V0138: people who apply to help curate confirm that they are 18 or older (Walter, 2026-12-29)
--
--   crv.curator_application.adult_confirmed_at   when the box was ticked; no date of birth is asked for or kept
--   api.apply_curator                            takes the answer as a new last argument, and refuses anything but true
--
-- The API and the form must be updated together with this. It also lets an application marked 'declined' be deleted at
-- once, whatever its age (V0137 waits 3 months): the privacy policy promises deletion on request, and for anyone under 18.
-- Needs V0137. Safe to run more than once.
-- Already on the live database, applied there as V0120 before other files in main took that number.

begin;

alter table crv.curator_application add column if not exists adult_confirmed_at timestamptz;
comment on column crv.curator_application.adult_confirmed_at is
  'When the person confirmed being 18 or older. Empty: sent before the form asked.';

create or replace trigger no_early_delete before delete on crv.curator_application
    for each row when (old.status = 'accepted' or (old.status = 'new' and old.created_at > now() - interval '3 months'))
    execute function crv.block_delete();
comment on trigger no_early_delete on crv.curator_application is
  'Refuses to delete an accepted application, or a new one less than 3 months old. To delete one on request, mark it declined first.';

drop function if exists api.apply_curator(text, text, text, text[], text);
create or replace function api.apply_curator(p_name text, p_email text, p_shows text, p_helps_with text[], p_about text, p_is_adult boolean)
returns table (application_id bigint)
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    v_email text := lower(btrim(p_email));
begin
    if nullif(btrim(p_name), '') is null then
        raise exception 'Please give your name.' using errcode = 'CV400';
    end if;
    if v_email is null or v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
        raise exception 'Please give a valid e-mail address.' using errcode = 'CV400';
    end if;
    if nullif(btrim(p_shows), '') is null then
        raise exception 'Please name at least one show.' using errcode = 'CV400';
    end if;
    if p_is_adult is not true then
        raise exception 'Please confirm that you are 18 or older.' using errcode = 'CV400';
    end if;
    if (select count(*) from crv.curator_application a
         where lower(a.email) = v_email and a.created_at > now() - interval '24 hours') >= 3 then
        raise exception 'We already have your applications from today. Please try again tomorrow.' using errcode = 'CV429';
    end if;
    if (select count(*) from crv.curator_application a where a.created_at > now() - interval '24 hours') >= 200 then
        raise exception 'We can''t take more applications today. Please try again tomorrow.' using errcode = 'CV429';
    end if;

    perform crv.act_as_api_user();
    return query
    insert into crv.curator_application (name, email, shows, helps_with, about, adult_confirmed_at)
    values (btrim(p_name), v_email, btrim(p_shows), coalesce(p_helps_with, '{}'), nullif(btrim(p_about), ''), now())
    returning curator_application.application_id;
end
$$;
alter function api.apply_curator(text, text, text, text[], text, boolean) owner to crv_owner;
comment on function api.apply_curator(text, text, text, text[], text, boolean) is
  'Public form: records an application to help curate a show, from someone who confirms being 18 or older. Limits: 3 per e-mail and 200 in all per day.';
revoke all on function api.apply_curator(text, text, text, text[], text, boolean) from public;
grant execute on function api.apply_curator(text, text, text, text[], text, boolean) to crv_app, crv_owner;

do $$ begin
  if to_regprocedure('api.apply_curator(text, text, text, text[], text)') is not null
     or not has_function_privilege('crv_app', 'api.apply_curator(text, text, text, text[], text, boolean)', 'execute') then
    raise exception 'V0138: the age confirmation is not set up';
  end if;
end $$;

commit;
