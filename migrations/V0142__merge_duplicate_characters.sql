-- V0142: two characters entered twice under different spellings become one each
--
-- Walter, 2026-12-30, agreed to keep "Beany Martin" (Superman) and "Marion Kerby" (Adventures of Topper).
--   Beany Martin: V0109 matched characters by exact name, so RadioGOLDINdex's "Beanie Martin" became a second character.
--     Wikipedia and OTRR's cast list have "Beany"; both spellings are the Daily Planet copy boy played by Jackson Beck.
--   Marion Kerby: "Marian Kerby" was noted as a likely duplicate in V0060.
-- Episode links move to the kept character and keep the spelling their source used (name_used).
-- The other spelling becomes an alternate name. The duplicate is hidden, not deleted.
-- Safe to run again. Queues a page rebuild for each show it changes. Does not depend on V0140 or V0141.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table _m on commit drop as
select v.slug, s.show_id, v.keep, v.dup,
       (select c.character_id from crv.show_character c where c.show_id = s.show_id and c.character_name = v.keep and c.is_active) as keep_id,
       (select c.character_id from crv.show_character c where c.show_id = s.show_id and c.character_name = v.dup and c.is_active) as dup_id
  from (values ('superman', 'Beany Martin', 'Beanie Martin'),
               ('adventures-of-topper', 'Marion Kerby', 'Marian Kerby')) as v(slug, keep, dup)
  left join crv.show s on s.slug = v.slug;

do $$ begin
  if exists (select 1 from _m where keep_id is null) then raise exception 'a character to keep is missing'; end if;
end $$;

-- links first: hiding a character also hides the episode links it still has
update crv.episode_character e set character_id = m.keep_id from _m m where e.character_id = m.dup_id;

insert into crv.character_alias (character_id, alias_name, alias_type_id, notes)
select m.keep_id, m.dup, t.alias_type_id, 'Alternate spelling'
  from _m m join crv.character_alias_type t on t.code = 'other'
 where not exists (select 1 from crv.character_alias a where a.character_id = m.keep_id and lower(a.alias_name) = lower(m.dup) and a.is_active);

update crv.show_character c set is_active = false from _m m where c.character_id = m.dup_id;

select crv.queue_rebuild('show', slug, 'V0142 duplicate character merged') from _m where dup_id is not null;

do $$ begin
  if exists (select 1 from _m m
              where exists (select 1 from crv.show_character c where c.show_id = m.show_id and c.character_name = m.dup and c.is_active)
                 or exists (select 1 from crv.episode_character e where e.character_id = m.dup_id)
                 or not exists (select 1 from crv.character_alias a where a.character_id = m.keep_id and a.alias_name = m.dup and a.is_active))
  then raise exception 'characters not merged'; end if;
end $$;

commit;
