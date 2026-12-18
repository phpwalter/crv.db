-- V0055: CBS Radio Mystery Theater #398 "Fireball" (1975-12-18): Walter's corrected synopsis.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.episode e
   set synopsis = 'The wife of a defense contractor is convinced the new blacksmith he hired is actually the god of fire, Vulcan. After an accident leaves the contractor lame, he starts to believe it too.'
  from crv.show s
 where s.show_id = e.show_id and s.slug = 'cbs-radio-mystery-theater'
   and e.episode_number = 398 and e.title = 'Fireball' and e.released = date '1975-12-18';

select crv.queue_rebuild('show', 'cbs-radio-mystery-theater', 'Fireball synopsis (V0055)');

commit;
