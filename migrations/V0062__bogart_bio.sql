-- V0062: clear Humphrey DeForest Bogart's bio (Walter, 2026-12-19)
-- His bio was only "Born Humphrey DeForest Bogart.", which repeats his name since V0061. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person set bio = null
 where person_id = 58 and bio = 'Born Humphrey DeForest Bogart.';

do $$ begin
  if (select bio from crv.person where person_id = 58) = 'Born Humphrey DeForest Bogart.' then raise exception 'V0062: bio not cleared'; end if;
end $$;

select crv.queue_rebuild('person', '58', 'bio cleared (V0062)');

commit;
