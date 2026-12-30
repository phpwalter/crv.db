-- V0139: applications to help curate that are sent at the same moment can no longer pass the daily limits
--
-- api.apply_curator counted the day's applications and then added one, so several sent at once could each see a count
-- under the limit (3 per e-mail address, 200 in all) and all be accepted. It now takes a lock before counting.
-- Nothing else about it changes. Needs V0138. Safe to run more than once.

begin;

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
    -- One application at a time from here until the caller's transaction ends, so each count sees the one before it.
    perform pg_advisory_xact_lock(hashtext('api.apply_curator'));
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

do $$ begin
  if (select prosrc !~ 'pg_advisory_xact_lock' or pg_get_userbyid(proowner) <> 'crv_owner' or not prosecdef
        from pg_proc where oid = 'api.apply_curator(text, text, text, text[], text, boolean)'::regprocedure)
     or not has_function_privilege('crv_app', 'api.apply_curator(text, text, text, text[], text, boolean)', 'execute') then
    raise exception 'V0139: the application limits are not set up';
  end if;
end $$;

commit;
