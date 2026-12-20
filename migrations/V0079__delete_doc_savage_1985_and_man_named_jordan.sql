-- V0079: hard delete two shows (Walter, 2026-12-20: "hard delete Adventures of Doc Savage and A Man Named Jordan")
--   #144 The Adventures of Doc Savage (1985, 13 episodes) and #145 A Man Named Jordan (4 episodes), with everything
--   that hangs off them: episodes, credits, character links, titles, broadcasts, recordings, story arcs, genre,
--   network runs, show credits, citations and pending rebuild rows. People are kept (they have other credits or
--   can be reused). The 1930s/40s "Doc Savage" show (#doc-savage) is not touched.
--   A hard delete, by Walter's explicit request; no_delete triggers are off for this transaction only.
-- Safe to run more than once: with the shows gone it does nothing.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

drop table if exists _ds, _de, _dc, _dch, _dech, _da, _dsc;
create temp table _ds on commit drop as
  select show_id from crv.show where show_id in (144, 145) and slug in ('adventures-of-doc-savage', 'a-man-named-jordan');
create temp table _de on commit drop as select episode_id from crv.episode where show_id in (select show_id from _ds);
create temp table _dc on commit drop as select credit_id from crv.episode_credit where episode_id in (select episode_id from _de);
create temp table _dch on commit drop as select character_id from crv.show_character where show_id in (select show_id from _ds);
create temp table _dech on commit drop as select episode_character_id from crv.episode_character
  where episode_id in (select episode_id from _de) or character_id in (select character_id from _dch);
create temp table _da on commit drop as select arc_id from crv.story_arc where show_id in (select show_id from _ds);
create temp table _dsc on commit drop as select show_credit_id from crv.show_credit where show_id in (select show_id from _ds);

do $$ begin
  if exists (select 1 from crv.episode where remake_of_episode_id in (select episode_id from _de) and episode_id not in (select episode_id from _de))
     or exists (select 1 from crv.episode_production where original_episode_id in (select episode_id from _de) and episode_id not in (select episode_id from _de))
     or exists (select 1 from crv.show_episode_share where episode_id in (select episode_id from _de)) then
    raise exception 'V0079: another show refers to these episodes; review before deleting';
  end if;
end $$;

alter table crv.citation disable trigger no_delete;
alter table crv.credit_character disable trigger no_delete;
alter table crv.episode_character disable trigger no_delete;
alter table crv.character_alias disable trigger no_delete;
alter table crv.character_image disable trigger no_delete;
alter table crv.show_character disable trigger no_delete;
alter table crv.episode_credit disable trigger no_delete;
alter table crv.episode_title disable trigger no_delete;
alter table crv.episode_genre disable trigger no_delete;
alter table crv.episode_identifier disable trigger no_delete;
alter table crv.episode_adaptation disable trigger no_delete;
alter table crv.fisher_rubric disable trigger no_delete;
alter table crv.episode_image disable trigger no_delete;
alter table crv.episode_category disable trigger no_delete;
alter table crv.broadcast disable trigger no_delete;
alter table crv.recording disable trigger no_delete;
alter table crv.image disable trigger no_delete;
alter table crv.episode disable trigger no_delete;
alter table crv.story_arc disable trigger no_delete;
alter table crv.show_genre disable trigger no_delete;
alter table crv.show_title disable trigger no_delete;
alter table crv.show_network_run disable trigger no_delete;
alter table crv.show_credit disable trigger no_delete;
alter table crv.show_sponsor disable trigger no_delete;
alter table crv.show_image disable trigger no_delete;
alter table crv.show_category disable trigger no_delete;
alter table crv.rebuild_queue disable trigger no_delete;
alter table crv.show disable trigger no_delete;

delete from crv.citation where (table_name = 'show' and record_id in (select show_id::text from _ds))
   or (table_name = 'episode' and record_id in (select episode_id::text from _de))
   or (table_name in ('episode_credit', 'credit') and record_id in (select credit_id::text from _dc))
   or (table_name = 'show_character' and record_id in (select character_id::text from _dch))
   or (table_name = 'show_credit' and record_id in (select show_credit_id::text from _dsc));
delete from crv.credit_character where credit_id in (select credit_id from _dc) or episode_character_id in (select episode_character_id from _dech);
delete from crv.episode_character where episode_character_id in (select episode_character_id from _dech);
delete from crv.character_alias where character_id in (select character_id from _dch);
delete from crv.character_image where character_id in (select character_id from _dch);
delete from crv.image where owner_character_id in (select character_id from _dch) or owner_episode_id in (select episode_id from _de) or owner_show_id in (select show_id from _ds);
delete from crv.show_character where character_id in (select character_id from _dch);
delete from crv.episode_credit where credit_id in (select credit_id from _dc);
delete from crv.episode_title where episode_id in (select episode_id from _de);
delete from crv.episode_genre where episode_id in (select episode_id from _de);
delete from crv.episode_identifier where episode_id in (select episode_id from _de);
delete from crv.episode_adaptation where episode_id in (select episode_id from _de);
delete from crv.fisher_rubric where episode_id in (select episode_id from _de);
delete from crv.episode_image where episode_id in (select episode_id from _de);
delete from crv.episode_category where episode_id in (select episode_id from _de);
delete from migrate.review where episode_id in (select episode_id from _de) or show_id in (select show_id from _ds);
delete from crv.broadcast where episode_id in (select episode_id from _de) or show_id in (select show_id from _ds);
delete from crv.recording where episode_id in (select episode_id from _de) or show_id in (select show_id from _ds);
delete from crv.episode where episode_id in (select episode_id from _de);
delete from crv.story_arc where arc_id in (select arc_id from _da);
delete from crv.show_genre where show_id in (select show_id from _ds);
delete from crv.show_title where show_id in (select show_id from _ds);
delete from crv.show_network_run where show_id in (select show_id from _ds);
delete from crv.show_credit where show_credit_id in (select show_credit_id from _dsc);
delete from crv.show_sponsor where show_id in (select show_id from _ds);
delete from crv.show_image where show_id in (select show_id from _ds);
delete from crv.show_category where show_id in (select show_id from _ds);
delete from crv.rebuild_queue where entity = 'show' and entity_id in ('adventures-of-doc-savage', 'a-man-named-jordan') and processed_at is null;
delete from crv.show where show_id in (select show_id from _ds);

alter table crv.citation enable trigger no_delete;
alter table crv.credit_character enable trigger no_delete;
alter table crv.episode_character enable trigger no_delete;
alter table crv.character_alias enable trigger no_delete;
alter table crv.character_image enable trigger no_delete;
alter table crv.show_character enable trigger no_delete;
alter table crv.episode_credit enable trigger no_delete;
alter table crv.episode_title enable trigger no_delete;
alter table crv.episode_genre enable trigger no_delete;
alter table crv.episode_identifier enable trigger no_delete;
alter table crv.episode_adaptation enable trigger no_delete;
alter table crv.fisher_rubric enable trigger no_delete;
alter table crv.episode_image enable trigger no_delete;
alter table crv.episode_category enable trigger no_delete;
alter table crv.broadcast enable trigger no_delete;
alter table crv.recording enable trigger no_delete;
alter table crv.image enable trigger no_delete;
alter table crv.episode enable trigger no_delete;
alter table crv.story_arc enable trigger no_delete;
alter table crv.show_genre enable trigger no_delete;
alter table crv.show_title enable trigger no_delete;
alter table crv.show_network_run enable trigger no_delete;
alter table crv.show_credit enable trigger no_delete;
alter table crv.show_sponsor enable trigger no_delete;
alter table crv.show_image enable trigger no_delete;
alter table crv.show_category enable trigger no_delete;
alter table crv.rebuild_queue enable trigger no_delete;
alter table crv.show enable trigger no_delete;

do $$ begin
  if exists (select 1 from crv.show where slug in ('adventures-of-doc-savage', 'a-man-named-jordan')) then
    raise exception 'V0079: shows still present';
  end if;
  if not exists (select 1 from crv.show where slug = 'doc-savage') then
    raise exception 'V0079: the 1930s Doc Savage show must remain';
  end if;
end $$;

commit;
