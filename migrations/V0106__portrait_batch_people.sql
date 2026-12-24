-- V0106: people for Walter's portrait batch in L:\opt (2026-12-24: "add them to persons records or create new person
-- records if needed").
--   15 people not on file, created so their portraits have a record: Andy Clyde, Ann Sheridan, Bill Griffis,
--   Florence Malon, George Sanders, Glenda Farrell, Jane Russell, Joan Leslie, John Barrymore, John Kenneth Galbraith,
--   Lola Lane, Pat Brady, Priscilla Lane, Richard Burton, Roy Rogers. (John Kenneth Galbraith is not the actor John
--   Galbraith on file; "Jesse Kirkpatrick" is Jess Kirkpatrick on file and needs no record.)
--   "Richard [Dick] Kollmar": Dick Kollmar as a nickname alias of Richard Kollmar.
-- Names as Walter gave them. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.person (full_name, given_name, middle_name, family_name, notes)
select v.f, v.g, v.m, v.l, 'Added for Walter''s portrait batch (V0106).'
  from (values ('Andy Clyde', 'Andy', null, 'Clyde'), ('Ann Sheridan', 'Ann', null, 'Sheridan'), ('Bill Griffis', 'Bill', null, 'Griffis'),
               ('Florence Malon', 'Florence', null, 'Malon'), ('George Sanders', 'George', null, 'Sanders'), ('Glenda Farrell', 'Glenda', null, 'Farrell'),
               ('Jane Russell', 'Jane', null, 'Russell'), ('Joan Leslie', 'Joan', null, 'Leslie'), ('John Barrymore', 'John', null, 'Barrymore'),
               ('John Kenneth Galbraith', 'John', 'Kenneth', 'Galbraith'), ('Lola Lane', 'Lola', null, 'Lane'), ('Pat Brady', 'Pat', null, 'Brady'),
               ('Priscilla Lane', 'Priscilla', null, 'Lane'), ('Richard Burton', 'Richard', null, 'Burton'), ('Roy Rogers', 'Roy', null, 'Rogers')) v(f, g, m, l)
 where not exists (select 1 from crv.person p where p.is_active and lower(p.full_name) = lower(v.f));

insert into crv.person_alias (person_id, alias_name, alias_type_id, notes)
select p.person_id, 'Dick Kollmar', (select alias_type_id from crv.person_alias_type where code = 'nickname'), 'From Walter''s portrait file name (2026-12-24)'
  from crv.person p
 where p.slug = 'richard-kollmar' and p.is_active
   and not exists (select 1 from crv.person_alias a where a.person_id = p.person_id and a.alias_name = 'Dick Kollmar' and a.is_active);

do $$ begin
  if (select count(*) from crv.person where is_active and notes = 'Added for Walter''s portrait batch (V0106).') <> 15 then
    raise exception 'V0106: people missing';
  end if;
end $$;

commit;
