-- V0135: api functions run as crv_owner, not the superuser
--
-- V0016, V0019 and V0027 left six SECURITY DEFINER functions owned by root,
-- so they run with superuser rights. The other api functions belong to crv_owner. These six and episode_audio
-- could also be executed by PUBLIC. crv_app keeps its own grant, so crv.api works as before.
-- No function body and no data changes. Safe to run more than once.
-- Already on the live database, applied there as V0116 before other files in main took that number.

begin;

-- Fail quickly instead of queueing behind a long-running call.
set local lock_timeout = '5s';

alter function api.aired_on_day(text, integer, integer) owner to crv_owner;
alter function api.show_categories(text) owner to crv_owner;
alter function api.show_episode_categories(text) owner to crv_owner;
alter function api.show_character_portraits(text) owner to crv_owner;
alter function api.set_person_identifier(text, text, text, text) owner to crv_owner;
alter function api.set_character_portrait(bigint, uuid, text, integer, integer, bigint, text, text, text, text, text)
    owner to crv_owner;

revoke all on function
    api.aired_on_day(text, integer, integer),
    api.show_categories(text),
    api.show_episode_categories(text),
    api.show_character_portraits(text),
    api.set_person_identifier(text, text, text, text),
    api.set_character_portrait(bigint, uuid, text, integer, integer, bigint, text, text, text, text, text),
    api.episode_audio(bigint)
from public;

grant execute on function
    api.aired_on_day(text, integer, integer),
    api.show_categories(text),
    api.show_episode_categories(text),
    api.show_character_portraits(text),
    api.set_person_identifier(text, text, text, text),
    api.set_character_portrait(bigint, uuid, text, integer, integer, bigint, text, text, text, text, text),
    api.episode_audio(bigint)
to crv_app, crv_owner;

-- Stop, and undo everything above, if any api function still has another owner, is open to PUBLIC,
-- or can't be reached by the API.
do $$
declare v_bad text;
begin
    select string_agg(p.oid::regprocedure::text, ', ') into v_bad
      from pg_proc p
     where p.pronamespace = 'api'::regnamespace
       and (p.proowner <> 'crv_owner'::regrole
            or has_function_privilege('public', p.oid, 'execute')
            or not has_function_privilege('crv_app', p.oid, 'execute'));
    if v_bad is not null then
        raise exception 'api functions with the wrong owner or grants: %', v_bad;
    end if;
end $$;

commit;
