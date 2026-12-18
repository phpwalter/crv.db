-- V0048: three fixes found checking V0047
--
--   Lux Radio Theatre #761 "Mister 880": V0047 took RadioGOLDINdex's 1929-10-15 as a year correction;
--     that date is RadioGOLDINdex's typo. Back to the log's 1951-10-15.
--   Theater Five #78 "A Little Piece of Candle": the Haendiges log says 01-18-64, between #77 (1964-11-17)
--     and #79 (1964-11-19) of a weekday series that began 1964-08-03; set to 1964-11-18.
--   The Mercury Theatre on the Air: three RadioGOLDINdex-only episodes from 1941-42 belong to
--     Lady Esther Presents Orson Welles, which V0047 left out; switched off.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.episode e set released = date '1951-10-15', released_precision = 'day',
       notes = 'Haendiges log: Edmond Gwenn, Dana Andrews, Mala Powers'
  from crv.show s where s.show_id = e.show_id and s.slug = 'lux' and e.episode_number = 761 and e.released <> date '1951-10-15';
update crv.broadcast b set air_date = date '1951-10-15'
  from crv.episode e join crv.show s using (show_id)
 where b.episode_id = e.episode_id and s.slug = 'lux' and e.episode_number = 761 and b.air_date = date '1929-10-15';

update crv.episode e set released = date '1964-11-18', released_precision = 'day',
       notes = coalesce(e.notes || '; ', '') || 'Log date 01-18-64 is a typo (between #77 of 1964-11-17 and #79 of 1964-11-19)'
  from crv.show s where s.show_id = e.show_id and s.slug = 'theater-five' and e.episode_number = 78 and e.released <> date '1964-11-18';
update crv.broadcast b set air_date = date '1964-11-18'
  from crv.episode e join crv.show s using (show_id)
 where b.episode_id = e.episode_id and s.slug = 'theater-five' and e.episode_number = 78 and b.air_date = date '1964-01-18';

update crv.episode e set is_active = false,
       notes = coalesce(e.notes || '; ', '') || 'Lady Esther Presents Orson Welles (1941-42), not The Mercury Theatre on the Air (V0048)'
  from crv.show s where s.show_id = e.show_id and s.slug = 'mercury-theatre' and e.is_active
   and e.episode_number is null and e.released between date '1941-01-01' and date '1942-12-31';

select crv.queue_rebuild('show', x, 'dates fixed (V0048)') from unnest(array['lux', 'theater-five', 'mercury-theatre']) as x;

commit;
