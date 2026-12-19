-- V0068: "Anthony Barrett" is an alias of Tony Barrett; merge, then hard delete (Walter, 2026-12-19)
--
--   #337 Anthony Barrett (7 Escape credits, 1950-54) merges into #335 Tony Barrett.
--   "Anthony Barrett" becomes a Stage name alias, and the moved credits keep it as their "credited as" name.
--   #337's portrait moves with it as an extra picture; Tony's primary portrait (Walter's, 2026-12-19) stays primary.
--   Then the empty #337 record and its crv.person_merge note are hard deleted, by Walter's explicit request
--   (as V0054 did for Don Morrison). Anything else still on #337 stops the delete instead of vanishing.
--   no_delete triggers are off for this transaction only. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

drop table if exists _ab;
create temp table _ab on commit drop as
select c.credit_id id from crv.episode_credit c where c.person_id = 337 and c.is_active;

-- one primary portrait per person: #337's picture moves over as an extra
update crv.person_image set is_primary = false
 where person_id = 337 and image_id = '6cf25d84-f104-44f9-a358-7260ce4449a0' and is_primary;

select crv.merge_person(335, 337, true, 'Walter: "Anthony Barrett" is an alias for "Tony Barrett"')
 where exists (select 1 from crv.person where person_id = 337 and is_active);

update crv.person_alias a
   set alias_type_id = (select alias_type_id from crv.person_alias_type where code = 'stage_name'),
       notes = 'Billed as Anthony Barrett'
 where a.person_id = 335 and a.alias_name = 'Anthony Barrett' and a.is_active;

update crv.episode_credit c set credited_alias_id = a.alias_id
  from _ab d, crv.person_alias a
 where c.credit_id = d.id and c.person_id = 335 and a.person_id = 335 and a.alias_name = 'Anthony Barrett' and a.is_active
   and c.credited_alias_id is null;

do $$
begin
    if not exists (select 1 from crv.person where person_id = 337) then
        raise notice 'V0068: person 337 is already gone';
        return;
    end if;
    if (select full_name from crv.person where person_id = 337) <> 'Anthony Barrett'
       or (select is_active from crv.person where person_id = 337)
       or exists (select 1 from crv.episode_credit where person_id = 337)
       or exists (select 1 from crv.show_credit where person_id = 337 and is_active)
       or exists (select 1 from crv.person_alias where person_id = 337)
       or exists (select 1 from crv.person_identifier where person_id = 337)
       or exists (select 1 from crv.person_image where person_id = 337)
       or exists (select 1 from crv.image where owner_person_id = 337)
       or exists (select 1 from crv.source_work_credit where person_id = 337)
       or exists (select 1 from crv.person_merge where into_person_id = 337) then
        raise exception 'V0068: person 337 is not the merged-away Anthony Barrett with nothing left on it; review before deleting';
    end if;
end
$$;

alter table crv.show_credit  disable trigger no_delete;
alter table crv.person_merge disable trigger no_delete;
alter table crv.person       disable trigger no_delete;

delete from crv.show_credit  where person_id = 337 and not is_active;
delete from crv.person_merge where merged_person_id = 337;
delete from crv.person       where person_id = 337 and full_name = 'Anthony Barrett' and not is_active;

alter table crv.show_credit  enable trigger no_delete;
alter table crv.person_merge enable trigger no_delete;
alter table crv.person       enable trigger no_delete;

do $$ begin
  if exists (select 1 from crv.person where person_id = 337) then raise exception 'V0068: 337 still present'; end if;
  if (select count(*) from crv.person_image where person_id = 335 and is_primary) <> 1 then raise exception 'V0068: Tony Barrett must have one primary portrait'; end if;
  if (select count(*) from crv.person_alias where person_id = 335 and is_active and alias_name = 'Anthony Barrett') <> 1 then raise exception 'V0068: alias missing'; end if;
end $$;

select crv.queue_rebuild('person', '335', 'Anthony Barrett merged (V0068)');
select crv.queue_rebuild('show', 'escape', 'Anthony Barrett merged (V0068)');

commit;
