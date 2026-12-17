-- V0023: crv.show.summary
--
-- A short summary of the show, written to sit beside its title art at the top of the show page
-- (a few lines; the long text stays in description). Optional; blank is not allowed, use null.
-- Safe to run more than once.

begin;

alter table crv.show add column if not exists summary text;

do $$
begin
    if not exists (select 1 from pg_constraint where conname = 'show_summary_check' and conrelid = 'crv.show'::regclass) then
        alter table crv.show add constraint show_summary_check check (summary is null or btrim(summary) <> '');
    end if;
end
$$;

comment on column crv.show.summary is
  'Short summary for the top of the show page, beside the title art (a few lines). The full text is description. Null when not written yet.';

commit;
