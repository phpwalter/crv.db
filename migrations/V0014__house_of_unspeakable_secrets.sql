-- V0014: The House of Unspeakable Secrets (BBC Radio 2, 1967), filed under Comedy
--
-- An eight-part comedy thriller by Ernest Dudley starring Leslie Phillips,
-- broadcast twice weekly (Mondays and Thursdays) from 27 November to
-- 21 December 1967. Its art is already in crv.assets at
-- shows/comedy/house-of-unspeakable-secrets/.
--
-- Also adds the BBC Radio 2 network. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.network (slug, network_name, country_code, notes)
select 'bbc2', 'BBC Radio 2', 'GB', 'BBC Radio 2'
 where not exists (select 1 from crv.network where slug = 'bbc2');

insert into crv.show (title, slug, sort_title, first_aired, last_aired, format_id,
                      episodes_produced, country_code, language_code, description)
select 'The House of Unspeakable Secrets',
       'house-of-unspeakable-secrets',
       'House of Unspeakable Secrets, The',
       date '1967-11-27', date '1967-12-21',
       (select format_id from crv.show_format where code = 'serial'),
       8, 'GB', 'en',
       'The House of Unspeakable Secrets is a British radio comedy thriller written by Ernest Dudley '
    || 'and broadcast in eight parts on BBC Radio 2 between November 27 and December 21, 1967. '
    || 'Leslie Phillips stars as Hilaire, a fashionable Mayfair hairdresser whose society clients '
    || 'confide in him the secrets they keep from their husbands and lovers. None of them suspects '
    || 'that the charming stylist leads a double life as a secret agent, taking his orders from '
    || 'Major Selby, London''s top man in the intelligence world. What the salon hears, the service '
    || 'can use. Dudley, a prolific writer of radio crime and mystery, built the serial around '
    || 'Phillips''s polished, comic persona, setting espionage plotting against the gossip and vanity '
    || 'of the beauty parlour. The result is less a horror story than its title suggests: a wry, '
    || 'very British blend of spy adventure and light comedy, told in a continuing story whose '
    || 'episodes follow one another in order.'
 where not exists (select 1 from crv.show where slug = 'house-of-unspeakable-secrets');

insert into crv.show_genre (show_id, genre_id)
select s.show_id, g.genre_id
  from crv.show s, crv.genre g
 where s.slug = 'house-of-unspeakable-secrets' and g.canonical_key = 'comedy'
   and not exists (select 1 from crv.show_genre x where x.show_id = s.show_id);

insert into crv.show_network_run (show_id, network_id, start_date, start_precision, end_date, end_precision,
                                  transmission_type, air_days, schedule_notes)
select s.show_id, n.network_id, date '1967-11-27', 'day', date '1967-12-21', 'day',
       'original', array['mon', 'thu'], 'Eight parts, twice weekly'
  from crv.show s, crv.network n
 where s.slug = 'house-of-unspeakable-secrets' and n.slug = 'bbc2'
   and not exists (select 1 from crv.show_network_run r where r.show_id = s.show_id);

commit;
