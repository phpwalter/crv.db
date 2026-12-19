-- V0057: Bold Venture (bold-venture): series regulars linked to their characters; format and episode count
--
-- For the Bold Venture show page (Walter, 2026-12-19). Bogart, Bacall and Hairston played the same
-- parts in every broadcast of the series: Slate Shannon, Sailor Duval and King Moses (Wikipedia; the
-- show's character records). Each of their episode credits is linked to that character, so the
-- Characters, Cast and episode pages can say who played whom. Nobody else is linked.
-- 78 episodes produced (1951-1952, syndicated by Ziv). Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.show
   set format_id = (select format_id from crv.show_format where format_name = 'Series'),
       episodes_produced = 78
 where slug = 'bold-venture'
   and (format_id is distinct from (select format_id from crv.show_format where format_name = 'Series') or episodes_produced is distinct from 78);

drop table if exists _bv;
create temp table _bv (person text, character text) on commit drop;
insert into _bv values ('humphrey-bogart', 'Slate Shannon'), ('lauren-bacall', 'Sailor Duval'), ('jester-hairston', 'King Moses');

insert into crv.episode_character (episode_id, character_id, name_used)
select distinct c.episode_id, sc.character_id, sc.character_name
  from _bv b
  join crv.show s on s.slug = 'bold-venture'
  join crv.person p on p.slug = b.person and p.is_active
  join crv.episode e on e.show_id = s.show_id and e.is_active
  join crv.episode_credit c on c.episode_id = e.episode_id and c.person_id = p.person_id and c.role_id = 1 and c.is_active
  join crv.show_character sc on sc.show_id = s.show_id and sc.character_name = b.character and sc.is_active
 where not exists (select 1 from crv.episode_character x where x.episode_id = c.episode_id and x.character_id = sc.character_id and x.is_active);

insert into crv.credit_character (credit_id, episode_character_id)
select c.credit_id, x.episode_character_id
  from _bv b
  join crv.show s on s.slug = 'bold-venture'
  join crv.person p on p.slug = b.person and p.is_active
  join crv.episode e on e.show_id = s.show_id and e.is_active
  join crv.episode_credit c on c.episode_id = e.episode_id and c.person_id = p.person_id and c.role_id = 1 and c.is_active
  join crv.show_character sc on sc.show_id = s.show_id and sc.character_name = b.character and sc.is_active
  join crv.episode_character x on x.episode_id = c.episode_id and x.character_id = sc.character_id and x.is_active
 where not exists (select 1 from crv.credit_character cc where cc.credit_id = c.credit_id and cc.episode_character_id = x.episode_character_id and cc.is_active);

select crv.queue_rebuild('show', 'bold-venture', 'characters (V0057)');

commit;
