-- V0012: two CBS Radio Mystery Theater synopses with ">" / "<" typed for "." / ","
--
--   1322 The Last Duel
--   1386 Resident Killer   (also "societ" -> "society")
--
-- Each synopsis changes only if it still matches the text being corrected.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.episode
   set synopsis = 'A Lieutenant challenges a subordinate to a duel when he catches him playing cards. Many years pass and many events transpire between the two shots.'
 where episode_id = 2215
   and synopsis = 'A Lieutenant challenges a subordinate to a duel when he catches him playing cards> many years pass and many events transpire between the two shots';

update crv.episode
   set synopsis = 'Five hundred years in the future man has eliminated violence and violent thoughts in society. A violent man is reprogrammed to have placid thoughts, but when they need violence to protect society, will they be able to change him back?'
 where episode_id = 2279
   and synopsis = 'Five hundred years in the future man has eliminated violence and violent thoughts in societ> A violent man is reprogrammed to have placid thoughts> but when they need violence to protect society< will they be able to change him back?';

-- Their episode pages need rebuilding.
select crv.queue_rebuild('episode', episode_id::text, 'synopsis typos fixed')
  from crv.episode where episode_id in (2215, 2279);

commit;
