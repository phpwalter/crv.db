-- V0137: applications to help curate are deleted after 3 months, unless the person became a curator (Walter, 2026-12-29)
--
--   api.delete_old_applications()   deletes them for good and returns how many; meant to run once a day
--                                   (crv.api: php bin/delete-old-applications.php)
--
-- The one exception to "no hard deletes": the privacy policy promises this, and an inactive row would still hold the
-- person's name and e-mail address. The table goes on refusing to delete every other row.
-- If it is run again, run V0138 after it, which replaces its trigger.
-- Already on the live database, applied there as V0118 before other files in main took that number.

begin;

drop trigger if exists no_delete on crv.curator_application;
create or replace trigger no_early_delete before delete on crv.curator_application
    for each row when (old.status = 'accepted' or old.created_at > now() - interval '3 months')
    execute function crv.block_delete();
comment on trigger no_early_delete on crv.curator_application is
  'Refuses to delete an application that was accepted or is less than 3 months old.';

create or replace function api.delete_old_applications()
returns integer
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    v_deleted integer;
begin
    delete from crv.curator_application
     where status <> 'accepted' and created_at <= now() - interval '3 months';
    get diagnostics v_deleted = row_count;
    return v_deleted;
end
$$;
alter function api.delete_old_applications() owner to crv_owner;
comment on function api.delete_old_applications() is
  'Daily job: deletes curator applications sent 3 or more months ago, except accepted ones. Returns how many.';
revoke all on function api.delete_old_applications() from public;
grant execute on function api.delete_old_applications() to crv_app, crv_owner;

do $$ begin
  if not has_function_privilege('crv_app', 'api.delete_old_applications()', 'execute')
     or exists (select 1 from pg_trigger where tgrelid = 'crv.curator_application'::regclass and tgname = 'no_delete') then
    raise exception 'V0137: deleting old applications is not set up';
  end if;
end $$;

commit;
