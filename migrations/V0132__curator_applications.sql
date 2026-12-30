-- V0132: applications to help curate a show, sent from the site's form (2026-12-28)
--
--   crv.curator_application   one row per application, waiting for Walter to read
--   api.apply_curator         called by POST /v1/curators (no key); 3 a day per e-mail address, 200 a day in all
--
-- An application grants nothing: it makes no user and gives no rights.
-- After V0138, never run this again on its own: it would bring back the version of api.apply_curator without the age check.
-- Already on the live database, applied there as V0113 before other files in main took that number.

begin;

create table if not exists crv.curator_application (
    application_id bigint generated always as identity primary key,
    name           text not null check (btrim(name) <> '' and length(name) <= 100),
    email          text not null check (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' and length(email) <= 254),
    shows          text not null check (btrim(shows) <> '' and length(shows) <= 500),
    helps_with     text[] not null default '{}' check (helps_with <@ '{facts,cast,recordings,pictures}'::text[]),
    about          text check (length(about) <= 3000),
    status         text not null default 'new' check (status in ('new', 'accepted', 'declined')),
    notes          text
);
comment on table crv.curator_application is 'People who asked, through the site''s form, to help curate a show. Grants nothing by itself.';
comment on column crv.curator_application.shows is 'The show or shows, as the person typed them.';
alter table crv.curator_application owner to crv_owner;
call crv.standardize_table('curator_application');
create index if not exists curator_application_email on crv.curator_application (lower(email), created_at);

create or replace function api.apply_curator(p_name text, p_email text, p_shows text, p_helps_with text[], p_about text)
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
    if (select count(*) from crv.curator_application a
         where lower(a.email) = v_email and a.created_at > now() - interval '24 hours') >= 3 then
        raise exception 'We already have your applications from today. Please try again tomorrow.' using errcode = 'CV429';
    end if;
    if (select count(*) from crv.curator_application a where a.created_at > now() - interval '24 hours') >= 200 then
        raise exception 'We can''t take more applications today. Please try again tomorrow.' using errcode = 'CV429';
    end if;

    perform crv.act_as_api_user();
    return query
    insert into crv.curator_application (name, email, shows, helps_with, about)
    values (btrim(p_name), v_email, btrim(p_shows), coalesce(p_helps_with, '{}'), nullif(btrim(p_about), ''))
    returning curator_application.application_id;
end
$$;
alter function api.apply_curator(text, text, text, text[], text) owner to crv_owner;
comment on function api.apply_curator(text, text, text, text[], text) is
  'Public form: records an application to help curate a show. Limits: 3 per e-mail and 200 in all per day.';
revoke all on function api.apply_curator(text, text, text, text[], text) from public;
grant execute on function api.apply_curator(text, text, text, text[], text) to crv_app, crv_owner;

do $$ begin
  if to_regclass('crv.curator_application') is null
     or not has_function_privilege('crv_app', 'api.apply_curator(text, text, text, text[], text)', 'execute') then
    raise exception 'V0132: curator applications not set up';
  end if;
end $$;

commit;
