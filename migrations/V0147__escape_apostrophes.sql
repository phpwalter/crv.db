-- V0147: 26 character names on Escape get their apostrophes back
--
-- Walter, 2026-12-31, asked to fix the garbled apostrophes on Escape's cast page. The first load (2026-12-10) read
-- UTF-8 text as Windows-1252, so "O'Grady" became "Oâ€™Grady". A check of the names, titles and texts of shows, episodes,
-- people and characters found it only in episode_character.name_used. The straight apostrophe is what the other names use.
-- Safe to run again. Queues a page rebuild for Escape.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.episode_character set name_used = replace(name_used, 'â€™', '''') where name_used like '%â€™%';

select crv.queue_rebuild('show', 'escape', 'V0147 apostrophes');

do $$ begin
  if exists (select 1 from crv.episode_character where name_used like '%â€%') then raise exception 'garbled names are left'; end if;
end $$;

commit;
