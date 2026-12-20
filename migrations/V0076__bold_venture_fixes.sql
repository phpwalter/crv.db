-- V0076: Bold Venture fixes (Walter, 2026-12-20: "fix all")
--
-- Resolves the conflicts flagged in V0075, following the majority of sources (OTRR Series Helps, OTRR/Dick Judge
-- log, oldtimeradiodownloads, OTRCAT, Wikipedia), plus two data glitches:
--  1. #1/#2 swapped: every source puts "Deadly Merchandise" (gun running, Mario) on March 26 and the Kuan Yin statue
--     on April 2. The two episode rows trade numbers and dates; each keeps its own titles, synopsis and credits.
--     "Deadly Merchandise" is dropped as an alternate title of the statue episode.
--  2. #38 retitled "Voodoo Vendetta" (its plot, the Alice Ramsey story); "Bring Me the Body of Slate Shannon"
--     becomes an alternate title of #69 "Slate's Stolen Identity", where the other sources place it.
--  3. "Revenge Is Sweet" (the Joe Ralston robbery) is its own episode: moved from #51 to the untitled #53
--     (March 24, 1952, as Wikipedia and OTRCAT date it), with its synopsis and citations. #51 keeps
--     "The Spectre of El Indio" and has no synopsis yet. OTRR and oldtimeradiodownloads date Revenge March 10 (noted).
--  4. OTRCAT/Wikipedia place "Mystery of the Mary K", "Twelve Year Promise" and "Haven's Venezuelan Isle" at
--     #16, #18 and #54; OTRR, oldtimeradiodownloads and this log agree on #57, #35 and #52. Kept; noted on each.
--  5. Jester Hairston credited under Music only on #11, #38, #47: changed to Actor as King Moses, as on his
--     other 41 episodes (King Moses is the hotel's calypso singer).
--  6. Alternate title "I'm Going To die" corrected to "I'm Going to Die".
-- Old alternate titles are switched off, not deleted. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

-- 1. swap #1 and #2 (episode ids 16535 statue, 16536 gun running)
do $$ begin
  if (select episode_number from crv.episode where episode_id = 16536) = 2 then
    update crv.episode set episode_number = 9001 where episode_id = 16535;
    update crv.episode set episode_number = 1, released = date '1951-03-26' where episode_id = 16536;
    update crv.episode set episode_number = 2, released = date '1951-04-02' where episode_id = 16535;
  end if;
end $$;
update crv.episode_title set is_active = false, notes = 'Belongs to #1 Deadly Merchandise (V0076)'
 where episode_id = 16535 and title = 'Deadly Merchandise' and is_active;
update crv.episode set notes = concat_ws(' ', notes, 'V0076: numbered #1 (March 26, 1951) per OTRR, OTRCAT, Wikipedia; previously #2.')
 where episode_id = 16536 and coalesce(notes, '') not like '%V0076%';
update crv.episode set notes = concat_ws(' ', notes, 'V0076: numbered #2 (April 2, 1951) per OTRR, OTRCAT, Wikipedia; previously #1.')
 where episode_id = 16535 and coalesce(notes, '') not like '%V0076%';

-- 2. #38 Voodoo Vendetta; Bring Me the Body -> #69
update crv.episode set title = 'Voodoo Vendetta',
       notes = concat_ws(' ', notes, 'V0076: retitled from "Bring Me The Body Of Slate Shannon", which the sources give to #69.')
 where episode_id = 16572 and title <> 'Voodoo Vendetta';
update crv.episode_title set is_active = false, notes = 'Now the main title (V0076)'
 where episode_id = 16572 and title = 'Voodoo Vendetta' and is_active;
insert into crv.episode_title (episode_id, title, title_type_id)
select 16603, 'Bring Me The Body Of Slate Shannon', 1
 where not exists (select 1 from crv.episode_title where episode_id = 16603 and title = 'Bring Me The Body Of Slate Shannon' and is_active);

-- 3. Revenge Is Sweet: #51 (16585) -> #53 (16587)
update crv.episode set title = 'Revenge Is Sweet',
       synopsis = coalesce(nullif(btrim(synopsis), ''), (select synopsis from crv.episode where episode_id = 16585)),
       notes = concat_ws(' ', notes, 'V0076: "Revenge Is Sweet" (Joe Ralston) moved here from #51; dated March 24, 1952 by Wikipedia and OTRCAT, March 10 by OTRR and oldtimeradiodownloads.')
 where episode_id = 16587 and title is distinct from 'Revenge Is Sweet';
update crv.citation set record_id = '16587'
 where table_name = 'episode' and record_id = '16585' and column_name = 'synopsis' and is_active;
update crv.episode set synopsis = null,
       notes = concat_ws(' ', notes, 'V0076: the Joe Ralston synopsis and alternate titles moved to #53 "Revenge Is Sweet".')
 where episode_id = 16585 and synopsis like '%Joe Ralston%';
update crv.episode_title set is_active = false, notes = 'Moved to #53 (V0076)'
 where episode_id = 16585 and title in ('Joe Ralston''s Robbery', 'Revenge Is Sweet') and is_active;
insert into crv.episode_title (episode_id, title, title_type_id)
select 16587, 'Joe Ralston''s Robbery', 1
 where not exists (select 1 from crv.episode_title where episode_id = 16587 and title = 'Joe Ralston''s Robbery' and is_active);

-- 4. numbering notes
update crv.episode set notes = concat_ws(' ', notes, v.n)
  from (values (16591, 'V0076: OTRCAT and Wikipedia number this #16 (July 9, 1951); OTRR and oldtimeradiodownloads agree with #57.'),
               (16569, 'V0076: OTRCAT and Wikipedia number this #18 (July 23, 1951); OTRR and oldtimeradiodownloads agree with #35.'),
               (16586, 'V0076: OTRCAT and Wikipedia place "Haven''s Venezuelan Isle" at #53/#54 (March 31, 1952); OTRR and oldtimeradiodownloads agree with #52.')) as v(id, n)
 where crv.episode.episode_id = v.id and coalesce(crv.episode.notes, '') not like '%V0076%';

-- 5. Jester Hairston: Music -> Actor as King Moses on #11, #38, #47
update crv.episode_credit c set role_id = (select role_id from crv.credit_role where code = 'actor')
  from crv.episode e
 where c.episode_id = e.episode_id and e.show_id = 32 and e.episode_number in (11, 38, 47)
   and c.person_id = 2385 and c.role_id = (select role_id from crv.credit_role where code = 'music') and c.is_active
   and not exists (select 1 from crv.episode_credit x where x.episode_id = c.episode_id and x.person_id = 2385
                     and x.role_id = (select role_id from crv.credit_role where code = 'actor') and x.is_active);
insert into crv.episode_character (episode_id, character_id, name_used)
select e.episode_id, sc.character_id, 'King Moses'
  from crv.episode e join crv.show_character sc on sc.show_id = e.show_id and sc.character_name = 'King Moses' and sc.is_active
 where e.show_id = 32 and e.episode_number in (11, 38, 47) and e.is_active
   and not exists (select 1 from crv.episode_character x where x.episode_id = e.episode_id and x.character_id = sc.character_id and x.is_active);
insert into crv.credit_character (credit_id, episode_character_id)
select c.credit_id, ech.episode_character_id
  from crv.episode e
  join crv.episode_credit c on c.episode_id = e.episode_id and c.person_id = 2385 and c.is_active
       and c.role_id = (select role_id from crv.credit_role where code = 'actor')
  join crv.episode_character ech on ech.episode_id = e.episode_id and ech.name_used = 'King Moses' and ech.is_active
 where e.show_id = 32 and e.episode_number in (11, 38, 47)
   and not exists (select 1 from crv.credit_character x where x.credit_id = c.credit_id and x.episode_character_id = ech.episode_character_id and x.is_active);

-- 6. capitalisation
update crv.episode_title set title = 'I''m Going to Die' where title = 'I''m Going To die' and is_active;

do $$ begin
  if (select episode_number from crv.episode where episode_id = 16536) <> 1 then raise exception 'V0076: swap failed'; end if;
  if (select title from crv.episode where episode_id = 16572) <> 'Voodoo Vendetta' then raise exception 'V0076: #38 title'; end if;
  if (select title from crv.episode where episode_id = 16587) <> 'Revenge Is Sweet' or (select synopsis from crv.episode where episode_id = 16587) is null then raise exception 'V0076: #53'; end if;
  if exists (select 1 from crv.episode_credit c join crv.episode e using (episode_id)
              where e.show_id = 32 and c.person_id = 2385 and c.is_active and c.role_id = (select role_id from crv.credit_role where code = 'music')) then
    raise exception 'V0076: Hairston music credits remain';
  end if;
end $$;

select crv.queue_rebuild('show', 'bold-venture', 'fixes (V0076)');

commit;
