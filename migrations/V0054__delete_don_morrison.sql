-- V0054: hard delete the old "Don Morrison" person record (#3164)
--
-- A hard delete, by Walter's explicit request (the usual rule is is_active = false). V0053 merged it into
-- Donald Morrison (#3269): every credit moved there and "Don Morrison" is his Stage name alias, which
-- crv.find_person still matches. What was left on #3164: its row, its crv.person_merge note, and one
-- switched-off Dangerous Assignment show credit that duplicated Donald's. Those three go. Anything else
-- hanging off #3164 stops this (the check below, then foreign keys) rather than vanishing unnoticed.
-- The legacy import tables (migrate.*) hold nothing for it.
--
-- no_delete triggers are switched off for this transaction only and back on before commit.
-- Safe to run more than once: with the record gone it does nothing.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

do $$
begin
    if not exists (select 1 from crv.person where person_id = 3164) then
        raise notice 'V0054: person 3164 is already gone';
        return;
    end if;
    if (select full_name from crv.person where person_id = 3164) <> 'Don Morrison'
       or (select is_active from crv.person where person_id = 3164)
       or exists (select 1 from crv.episode_credit where person_id = 3164)
       or exists (select 1 from crv.show_credit where person_id = 3164 and is_active)
       or exists (select 1 from crv.person_alias where person_id = 3164)
       or exists (select 1 from crv.person_identifier where person_id = 3164)
       or exists (select 1 from crv.person_image where person_id = 3164)
       or exists (select 1 from crv.image where owner_person_id = 3164)
       or exists (select 1 from crv.source_work_credit where person_id = 3164)
       or exists (select 1 from crv.person_merge where into_person_id = 3164) then
        raise exception 'V0054: person 3164 is not the merged-away Don Morrison with nothing left on it; review before deleting';
    end if;
end
$$;

alter table crv.show_credit  disable trigger no_delete;
alter table crv.person_merge disable trigger no_delete;
alter table crv.person       disable trigger no_delete;

delete from crv.show_credit  where person_id = 3164 and not is_active;
delete from crv.person_merge where merged_person_id = 3164;
delete from crv.person       where person_id = 3164 and full_name = 'Don Morrison' and not is_active;

alter table crv.show_credit  enable trigger no_delete;
alter table crv.person_merge enable trigger no_delete;
alter table crv.person       enable trigger no_delete;

commit;
