-- V0005: genre names to match the site
--
--   Detective/Police -> Detective
--   Sci-Fi           -> Science Fiction
--   Western          -> Westerns
--   new: Soaps, Variety
--
-- Renames keep genre_id, so every show and episode link stays as it is.
-- canonical_key follows the name (lower case). URL slugs come from the name:
-- detective, science-fiction, westerns, soaps, variety.
--
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.genre set genre_name = 'Detective',       canonical_key = 'detective'       where canonical_key = 'detective/police';
update crv.genre set genre_name = 'Science Fiction', canonical_key = 'science fiction' where canonical_key = 'sci-fi';
update crv.genre set genre_name = 'Westerns',        canonical_key = 'westerns'        where canonical_key = 'western';

-- Genre ids were loaded with explicit values; move the identity past them first.
select setval(pg_get_serial_sequence('crv.genre', 'genre_id'), (select max(genre_id) from crv.genre));

insert into crv.genre (genre_name, canonical_key)
select v.name, v.key
  from (values ('Soaps', 'soaps'), ('Variety', 'variety')) as v (name, key)
 where not exists (select 1 from crv.genre g where g.canonical_key = v.key);

commit;
