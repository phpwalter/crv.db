-- V0049: Walter's answers to the Anthology questions (2026-12-18)
--
-- People: Athena Lord -> Athena Lorde; Herman Mankiewicz -> Herman J. Mankiewicz (alias Herman Mankiewicz);
--   new Bill Stern, Richard Davids, Edward Keane, John Arthur Kennedy (alias John Kennedy). Credits V0047 held back
--   for Albert Morin, Ben Star, Athena Lorde and Bill Stern are loaded; credits V0047 gave to Richard Davis,
--   Eddie Kane and John Milton Kennedy under the other spellings move to the new people.
-- Columbia Workshop ends 1951-11-21. Four Columbia and Cavalcade titles cleaned up.
-- New shows: The Mercury Summer Theatre (CBS 1946, 15 episodes) and Lux Radio Theatre (South Africa) (24 plays).
-- I Love Adventure: the 1945 audition (episode 7 is its re-production) and the 1950 recording Murder in Turquoise Pass.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.person set full_name = 'Athena Lorde', family_name = 'Lorde' where slug = 'athena-lord' and full_name <> 'Athena Lorde';
update crv.person set full_name = 'Herman J. Mankiewicz', given_name = 'Herman', middle_name = 'J', family_name = 'Mankiewicz'
 where slug = 'herman-mankiewicz' and full_name <> 'Herman J. Mankiewicz';
insert into crv.person (full_name, given_name, middle_name, family_name, suffix, notes)
select v.n, v.g, v.m, v.f, v.x, 'Added V0049.' from (values
  ('Anabell Linder', 'Anabell', null, 'Linder', null),
  ('Anthony James', 'Anthony', null, 'James', null),
  ('Bernard Duffield', 'Bernard', null, 'Duffield', null),
  ('Bill Stern', 'Bill', null, 'Stern', null),
  ('Dan Ridgeway', 'Dan', null, 'Ridgeway', null),
  ('Edward Keane', 'Edward', null, 'Keane', null),
  ('Ernest Dawson', 'Ernest', null, 'Dawson', null),
  ('Fred Stone', 'Fred', null, 'Stone', null),
  ('Hedley Rennie', 'Hedley', null, 'Rennie', null),
  ('Hugh Kemp', 'Hugh', null, 'Kemp', null),
  ('Ian Hamiltone', 'Ian', null, 'Hamiltone', null),
  ('Joe Stewartson', 'Joe', null, 'Stewartson', null),
  ('John Arthur Kennedy', 'John', 'Arthur', 'Kennedy', null),
  ('Lucien Moraweck', 'Lucien', null, 'Moraweck', null),
  ('Maureen Adair', 'Maureen', null, 'Adair', null),
  ('Michael Atkinson', 'Michael', null, 'Atkinson', null),
  ('Richard Davids', 'Richard', null, 'Davids', null),
  ('Sheila Holiday', 'Sheila', null, 'Holiday', null),
  ('Valerie Miller', 'Valerie', null, 'Miller', null)) as v(n, g, m, f, x)
 where not exists (select 1 from crv.person p where lower(p.full_name) = lower(v.n) and p.is_active);
insert into crv.person_alias (person_id, alias_name, alias_type_id)
select p.person_id, v.a, 7 from (values ('herman-mankiewicz', 'Herman Mankiewicz'), (null, 'John Kennedy')) as v(slug, a)
  join crv.person p on p.is_active and (p.slug = v.slug or (v.slug is null and p.full_name = 'John Arthur Kennedy'))
 where not exists (select 1 from crv.person_alias x where x.person_id = p.person_id and lower(x.alias_name) = lower(v.a) and x.is_active);

-- episodes are found by show and number, or by show, date and title
create temp table v49_cr (show_slug text, n int, released date, title text, slug text, new_name text, role_id smallint, from_slug text) on commit drop;
insert into v49_cr values
  ('big-story', 144, date '1950-01-11', 'Gambling and Divorce Can Mean Murder', 'athena-lord', null, 1, null),
  ('cavalcade-of-america', 417, date '1945-01-08', 'Name, Rank, Serial Number', null, 'John Arthur Kennedy', 1, 'john-milton-kennedy'),
  ('cavalcade-of-america', 542, date '1947-11-17', 'Hurry Up"yost', null, 'Bill Stern', 1, null),
  ('cavalcade-of-america', 725, date '1952-01-01', 'Sixteen Sticks in a Bundle', null, 'Richard Davids', 11, 'richard-davis'),
  ('cbs-radio-workshop', 73, date '1957-06-23', 'Meditations on Ecclesiastes', null, 'John Arthur Kennedy', 1, 'john-milton-kennedy'),
  ('first-nighter', 822, date '1953-09-01', 'The Honest Dope', 'ben-starr', null, 5, null),
  ('lux', 133, date '1937-05-17', 'Another Language', null, 'Edward Keane', 1, 'eddie-kane'),
  ('lux', 873, date '1954-03-15', 'Jeopardy', 'alberto-morin', null, 1, null),
  ('lux', 911, date '1955-02-15', 'The Treasure of the Sierra Madre', 'alberto-morin', null, 1, null);
create temp table v49_cr_ep on commit drop as
select c.*, e.episode_id, p.person_id from v49_cr c join crv.show s on s.slug = c.show_slug
  join crv.episode e on e.show_id = s.show_id and e.is_active and ((c.n is not null and e.episode_number = c.n) or (c.n is null and e.released = c.released and e.title is not distinct from c.title))
  join crv.person p on p.is_active and (p.slug = c.slug or (c.slug is null and p.full_name = c.new_name));
-- moved credits (other spellings)
update crv.episode_credit x set person_id = c.person_id from v49_cr_ep c join crv.person f on f.slug = c.from_slug
 where c.from_slug is not null and x.episode_id = c.episode_id and x.person_id = f.person_id and x.role_id = c.role_id
   and not exists (select 1 from crv.episode_credit y where y.episode_id = c.episode_id and y.person_id = c.person_id and y.role_id = c.role_id);
-- credits held back in V0047
insert into crv.episode_credit (episode_id, person_id, role_id)
select c.episode_id, c.person_id, c.role_id from v49_cr_ep c where c.from_slug is null
   and not exists (select 1 from crv.episode_credit y where y.episode_id = c.episode_id and y.person_id = c.person_id and y.role_id = c.role_id);

update crv.show set last_aired = date '1951-11-21', last_aired_precision = 'day' where slug = 'columbia' and last_aired is distinct from date '1951-11-21';
update crv.episode e set title = v.t from crv.show s, (values ('cavalcade-of-america', 542, 'Hurry Up Yost'),
    ('columbia', 71, 'Alice''s Adventures Through the Looking Glass (Part 1)'), ('columbia', 240, 'Old Testament Trilogy, Part 1: Samson'),
    ('columbia', 241, 'Old Testament Trilogy, Part 2: Esther'), ('columbia', 242, 'Old Testament Trilogy, Part 3: Job')) as v(slug, n, t)
 where s.show_id = e.show_id and s.slug = v.slug and e.episode_number = v.n and e.title is distinct from v.t;

-- new shows
insert into crv.show (title, slug, sort_title, format_id, country_code, language_code, first_aired, first_aired_precision, last_aired, last_aired_precision, description, notes)
select v.* from (values
  ('The Mercury Summer Theatre', 'mercury-summer-theatre', 'Mercury Summer Theatre, The', 1, 'US', 'en', date '1946-06-07', 'day', date '1946-09-13', 'day',
   'The Mercury Summer Theatre was Orson Welles''s 1946 summer series for Pabst on CBS: fifteen half-hour adaptations, from Around the World in Eighty Days to King Lear, which Welles produced, directed and starred in.',
   'Split from The Mercury Theatre on the Air at Walter''s request (V0049).'),
  ('Lux Radio Theatre (South Africa)', 'lux-radio-theatre-south-africa', 'Lux Radio Theatre (South Africa)', 1, 'ZA', 'en', date '1967-01-01', 'year', date '1971-01-01', 'year',
   'The South African Lux Radio Theatre presented full-length plays with South African casts; the Haendiges log lists twenty-four of them, a few dated between 1967 and 1971.',
   'From the South African series in the Haendiges Lux log (V0049).')
) as v(title, slug, sort_title, format_id, country_code, language_code, fa, fap, la, lap, description, notes)
 where not exists (select 1 from crv.show s where s.slug = v.slug);
insert into crv.show_genre (show_id, genre_id)
select s.show_id, 4 from crv.show s where s.slug in ('mercury-summer-theatre', 'lux-radio-theatre-south-africa')
   and not exists (select 1 from crv.show_genre x where x.show_id = s.show_id and x.genre_id = 4);
insert into crv.show_credit (show_id, person_id, role_id, billing_order, notes)
select s.show_id, p.person_id, v.r, v.b, v.n from (values (8, 1, null), (7, 2, null), (1, 1, 'Starred in the series')) as v(r, b, n)
  join crv.show s on s.slug = 'mercury-summer-theatre' join crv.person p on p.slug = 'orson-welles' and p.is_active
 where not exists (select 1 from crv.show_credit x where x.show_id = s.show_id and x.person_id = p.person_id and x.role_id = v.r and x.is_active);
insert into crv.show_network_run (show_id, network_id, start_date, start_precision, end_date, end_precision, transmission_type, frequency, notes)
select s.show_id, 4, date '1946-06-07', 'day', date '1946-09-13', 'day', 'original', 'weekly', 'CBS (Pabst Blue Ribbon)' from crv.show s
 where s.slug = 'mercury-summer-theatre' and not exists (select 1 from crv.show_network_run r where r.show_id = s.show_id);

create temp table v49_ep (k int, show_slug text, n int, status text, title text, released date, prec text, kind smallint, notes text, net bigint, survives boolean) on commit drop;
insert into v49_ep values
  (1, 'mercury-summer-theatre', 1, 'confirmed', 'Around the World in Eighty Days', date '1946-06-07', 'day', 1, 'Haendiges log: Ed Roberts, Mary Healy', 4, true),
  (2, 'mercury-summer-theatre', 2, 'confirmed', 'The Count of Monte Cristo', date '1946-06-14', 'day', 1, null, 4, true),
  (3, 'mercury-summer-theatre', 3, 'confirmed', 'The Hitch-hiker', date '1946-06-21', 'day', 1, null, 4, true),
  (4, 'mercury-summer-theatre', 4, 'confirmed', 'Jane Eyre', date '1946-06-28', 'day', 1, 'Haendiges log: Alice Frost', 4, true),
  (5, 'mercury-summer-theatre', 5, 'confirmed', 'A Passenger to Bali', date '1946-07-05', 'day', 1, null, 4, true),
  (6, 'mercury-summer-theatre', 6, 'confirmed', 'The Search for Henri Lefevre', date '1946-07-12', 'day', 1, null, 4, true),
  (7, 'mercury-summer-theatre', 7, 'confirmed', 'Life with Adam', date '1946-07-19', 'day', 1, 'Haendiges log: Fletcher Markle, Grace Matthews, Mercedes McCambridge, Betty Gardin, Helen Renire', 4, true),
  (8, 'mercury-summer-theatre', 8, 'confirmed', 'The Moat Farm Murder', date '1946-07-26', 'day', 1, null, 4, true),
  (9, 'mercury-summer-theatre', 9, 'confirmed', 'The Golden Honeymoon; Romeo and Juliet', date '1946-08-02', 'day', 1, 'Haendiges log: Author 1: Ring Lardner  Author 2: William Shakespeare  Stars: Mercedes McCambridge', 4, true),
  (10, 'mercury-summer-theatre', 10, 'confirmed', 'Hell on Ice', date '1946-08-09', 'day', 1, null, 4, true),
  (11, 'mercury-summer-theatre', 11, 'confirmed', 'Abednego, the Slave', date '1946-08-16', 'day', 1, 'Haendiges log: Agnes Moorehead', 4, true),
  (12, 'mercury-summer-theatre', 12, 'confirmed', 'I''m a Fool; The Tell-Tale Heart', date '1946-08-23', 'day', 1, 'Haendiges log: "I''m a Fool",  "Tell-Tale Heart" Author: Edgar Allan Poe', 4, true),
  (13, 'mercury-summer-theatre', 13, 'confirmed', 'Moby Dick', date '1946-08-30', 'day', 1, null, 4, true),
  (14, 'mercury-summer-theatre', 14, 'confirmed', 'The Apple Tree', date '1946-09-06', 'day', 1, null, 4, true),
  (15, 'mercury-summer-theatre', 15, 'confirmed', 'King Lear', date '1946-09-13', 'day', 1, null, 4, true),
  (16, 'lux-radio-theatre-south-africa', null, 'unknown', 'The Big Knife', null, null, 1, null, null, true),
  (17, 'lux-radio-theatre-south-africa', null, 'unknown', 'Brief Encounter', null, null, 1, null, null, true),
  (18, 'lux-radio-theatre-south-africa', null, 'unknown', 'The Desperate Hours', null, null, 1, null, null, true),
  (19, 'lux-radio-theatre-south-africa', null, 'unknown', 'Home at Seven', null, null, 1, null, null, true),
  (20, 'lux-radio-theatre-south-africa', null, 'unknown', 'The Man Upstairs', null, null, 1, null, null, true),
  (21, 'lux-radio-theatre-south-africa', null, 'unknown', 'Meyerling Affair', null, null, 1, null, null, true),
  (22, 'lux-radio-theatre-south-africa', null, 'unknown', 'The Night Run', null, null, 1, null, null, true),
  (23, 'lux-radio-theatre-south-africa', null, 'unknown', 'Night Was Our Friend', null, null, 1, null, null, true),
  (24, 'lux-radio-theatre-south-africa', null, 'unknown', 'Non-stop to Victoria', null, null, 1, null, null, true),
  (25, 'lux-radio-theatre-south-africa', null, 'unknown', 'Out of the Rain', null, null, 1, null, null, true),
  (26, 'lux-radio-theatre-south-africa', null, 'unknown', 'Public Prosecutor', null, null, 1, null, null, true),
  (27, 'lux-radio-theatre-south-africa', null, 'unknown', 'Return', null, null, 1, null, null, true),
  (28, 'lux-radio-theatre-south-africa', null, 'unknown', 'Sailor Beware', null, null, 1, null, null, true),
  (29, 'lux-radio-theatre-south-africa', null, 'unknown', 'The Story of Jacqueline', null, null, 1, null, null, true),
  (30, 'lux-radio-theatre-south-africa', null, 'unknown', 'Stranger in the House', null, null, 1, null, null, true),
  (31, 'lux-radio-theatre-south-africa', null, 'unknown', 'Take Care on Wednesday', null, null, 1, null, null, true),
  (32, 'lux-radio-theatre-south-africa', null, 'unknown', 'You''re Not the Woman I Married', null, null, 1, null, null, true),
  (33, 'lux-radio-theatre-south-africa', null, 'unknown', 'The Late Edwina Black', date '1970-03-16', 'day', 1, null, null, true),
  (34, 'lux-radio-theatre-south-africa', null, 'unknown', 'Sacred Flame', date '1967-11-13', 'day', 1, null, null, true),
  (35, 'lux-radio-theatre-south-africa', null, 'unknown', 'Sound of Murder', date '1969-06-10', 'day', 1, null, null, true),
  (36, 'lux-radio-theatre-south-africa', null, 'unknown', 'The Well Dressed Man', date '1969-06-16', 'day', 1, null, null, true),
  (37, 'lux-radio-theatre-south-africa', null, 'unknown', 'Dodo in Love', date '1968-06-05', 'day', 1, null, null, true),
  (38, 'lux-radio-theatre-south-africa', null, 'unknown', 'Trap for a Lonely Man', date '1969-10-20', 'day', 1, null, null, true),
  (39, 'lux-radio-theatre-south-africa', null, 'unknown', 'Hallelujah Corner', date '1971-07-12', 'day', 1, null, null, true),
  (40, 'i-love-adventure', null, 'unknown', 'Grandma, What Big Teeth You Have', date '1945-05-21', 'day', 2, 'Audition, made while the series was still called I Love a Mystery; the script was redone as episode 7 (Haendiges log)', null, null),
  (41, 'i-love-adventure', null, 'unknown', 'Murder in Turquoise Pass', date '1950-08-31', 'day', 1, 'Known from one RadioGOLDINdex recording (its no. 9), with a New York cast', null, true);
insert into crv.episode (show_id, episode_number, number_status, title, released, released_precision, kind_id, notes, survives)
select s.show_id, x.n, x.status, x.title, x.released, x.prec, x.kind, x.notes, x.survives from v49_ep x join crv.show s on s.slug = x.show_slug
 where not exists (select 1 from crv.episode e where e.show_id = s.show_id and e.title is not distinct from x.title
         and e.released is not distinct from x.released and e.kind_id = x.kind) order by x.k;
create temp table v49_map on commit drop as select x.k, e.episode_id, e.show_id from v49_ep x join crv.show s on s.slug = x.show_slug
  join crv.episode e on e.show_id = s.show_id and e.title is not distinct from x.title and e.released is not distinct from x.released and e.kind_id = x.kind;
insert into crv.broadcast (show_id, episode_id, air_date, network_id, status, airing_type)
select m.show_id, m.episode_id, x.released, x.net, 'aired', 'original' from v49_ep x join v49_map m using (k)
 where x.net is not null and x.prec = 'day' and not exists (select 1 from crv.broadcast b where b.episode_id = m.episode_id and b.air_date = x.released);
create temp table v49_ecr (k int, slug text, new_name text, role_id smallint, billing smallint, notes text) on commit drop;
insert into v49_ecr values
  (1, 'orson-welles', null, 8, 1, null),
  (1, 'orson-welles', null, 7, 2, null),
  (1, 'orson-welles', null, 1, 3, null),
  (1, 'jules-verne', null, 11, 4, null),
  (2, 'orson-welles', null, 8, 1, null),
  (2, 'orson-welles', null, 7, 2, null),
  (2, 'orson-welles', null, 1, 3, null),
  (2, 'alexandre-dumas', null, 11, 4, null),
  (2, 'bernard-herrmann', null, 9, 5, null),
  (3, 'orson-welles', null, 8, 1, null),
  (3, 'orson-welles', null, 7, 2, null),
  (3, 'orson-welles', null, 1, 3, null),
  (3, 'lucille-fletcher', null, 5, 4, null),
  (3, 'bernard-herrmann', null, 9, 5, null),
  (3, 'ken-roberts', null, 4, 6, null),
  (4, 'orson-welles', null, 8, 1, null),
  (4, 'orson-welles', null, 7, 2, null),
  (4, 'orson-welles', null, 1, 3, null),
  (4, 'norman-corwin', null, 6, 4, null),
  (4, 'orson-welles', null, 3, 5, null),
  (4, 'alice-frost', null, 1, 6, null),
  (4, 'ken-roberts', null, 4, 7, null),
  (4, 'bernard-herrmann', null, 9, 8, null),
  (5, 'orson-welles', null, 8, 1, null),
  (5, 'orson-welles', null, 7, 2, null),
  (5, 'orson-welles', null, 1, 3, null),
  (5, 'alfred-shirley', null, 1, 4, null),
  (5, 'bernard-herrmann', null, 9, 5, null),
  (5, 'ellis-st-joseph', null, 5, 6, null),
  (5, 'everett-sloane', null, 1, 7, null),
  (5, 'guy-spaull', null, 1, 8, null),
  (5, 'jim-ameche', null, 1, 9, null),
  (5, 'orson-welles', null, 3, 10, null),
  (5, 'stefan-schnabel', null, 1, 11, null),
  (6, 'orson-welles', null, 8, 1, null),
  (6, 'orson-welles', null, 7, 2, null),
  (6, 'orson-welles', null, 1, 3, null),
  (6, 'orson-welles', null, 3, 4, null),
  (6, 'lucille-fletcher', null, 5, 5, null),
  (6, 'mercedes-mccambridge', null, 1, 6, null),
  (6, 'jim-ameche', null, 4, 7, null),
  (6, 'bernard-herrmann', null, 9, 8, null),
  (7, 'orson-welles', null, 8, 1, null),
  (7, 'orson-welles', null, 7, 2, null),
  (7, 'orson-welles', null, 1, 3, null),
  (7, 'orson-welles', null, 3, 4, null),
  (7, 'fletcher-markle', null, 8, 5, null),
  (7, 'fletcher-markle', null, 7, 6, null),
  (7, 'fletcher-markle', null, 1, 7, null),
  (7, 'grace-matthews', null, 1, 8, null),
  (7, null, 'Hugh Kemp', 5, 9, null),
  (7, 'betty-garde', null, 1, 10, null),
  (7, null, 'Hedley Rennie', 1, 11, null),
  (7, 'jim-ameche', null, 4, 12, null),
  (7, 'bernard-herrmann', null, 9, 13, null),
  (8, 'orson-welles', null, 8, 1, null),
  (8, 'orson-welles', null, 7, 2, null),
  (8, 'orson-welles', null, 1, 3, null),
  (8, 'orson-welles', null, 3, 4, null),
  (8, 'mercedes-mccambridge', null, 1, 5, null),
  (8, 'norman-corwin', null, 5, 6, null),
  (8, 'jim-ameche', null, 4, 7, null),
  (8, 'bernard-herrmann', null, 9, 8, null),
  (9, 'orson-welles', null, 8, 1, null),
  (9, 'orson-welles', null, 7, 2, null),
  (9, 'orson-welles', null, 1, 3, null),
  (9, 'orson-welles', null, 3, 4, null),
  (9, 'ring-lardner', null, 11, 5, null),
  (9, 'william-shakespeare', null, 11, 6, null),
  (9, 'mercedes-mccambridge', null, 1, 7, null),
  (9, 'jim-ameche', null, 4, 8, null),
  (10, 'orson-welles', null, 8, 1, null),
  (10, 'orson-welles', null, 7, 2, null),
  (10, 'orson-welles', null, 1, 3, null),
  (10, 'orson-welles', null, 3, 4, null),
  (10, 'elliott-reid', null, 1, 5, null),
  (10, 'lurene-tuttle', null, 1, 6, null),
  (10, 'jimmy-wallington', null, 4, 7, null),
  (10, 'john-brown', null, 1, 8, null),
  (10, 'edward-ellsberg', null, 11, 9, null),
  (11, 'orson-welles', null, 8, 1, null),
  (11, 'orson-welles', null, 7, 2, null),
  (11, 'orson-welles', null, 1, 3, null),
  (11, 'jimmy-wallington', null, 4, 4, null),
  (11, 'orson-welles', null, 3, 5, null),
  (11, 'william-johnstone', null, 1, 6, null),
  (11, 'carl-frank', null, 1, 7, null),
  (11, 'lud-gluskin', null, 1, 8, null),
  (11, null, 'Lucien Moraweck', 9, 9, null),
  (11, 'elliott-reid', null, 1, 10, null),
  (11, 'john-brown', null, 1, 11, null),
  (12, 'orson-welles', null, 8, 1, null),
  (12, 'orson-welles', null, 7, 2, null),
  (12, 'orson-welles', null, 1, 3, null),
  (12, 'orson-welles', null, 3, 4, null),
  (12, 'jimmy-wallington', null, 4, 5, null),
  (12, 'sherwood-anderson', null, 11, 6, null),
  (12, 'edgar-allan-poe', null, 11, 7, null),
  (13, 'orson-welles', null, 8, 1, null),
  (13, 'orson-welles', null, 7, 2, null),
  (13, 'orson-welles', null, 1, 3, null),
  (13, 'jimmy-wallington', null, 4, 4, null),
  (13, 'herman-melville', null, 11, 5, null),
  (13, null, 'Bernard Duffield', 6, 6, null),
  (14, 'orson-welles', null, 8, 1, null),
  (14, 'orson-welles', null, 7, 2, null),
  (14, 'orson-welles', null, 1, 3, null),
  (14, 'john-galsworthy', null, 11, 4, null),
  (14, 'orson-welles', null, 3, 5, null),
  (14, 'jimmy-wallington', null, 4, 6, null),
  (14, null, 'Ernest Dawson', 11, 7, null),
  (15, 'orson-welles', null, 8, 1, null),
  (15, 'orson-welles', null, 7, 2, null),
  (15, 'orson-welles', null, 1, 3, null),
  (15, 'william-shakespeare', null, 11, 4, null),
  (15, 'agnes-moorehead', null, 1, 5, null),
  (15, 'edgar-barrier', null, 1, 6, null),
  (15, 'elliott-reid', null, 1, 7, null),
  (15, 'lurene-tuttle', null, 1, 8, null),
  (15, 'norman-field', null, 1, 9, null),
  (15, 'john-brown', null, 2, 10, null),
  (17, null, 'Valerie Miller', 1, 1, null),
  (17, null, 'Michael Atkinson', 1, 2, null),
  (22, null, 'Joe Stewartson', 1, 1, null),
  (22, null, 'Anabell Linder', 1, 2, null),
  (30, null, 'Anthony James', 1, 1, null),
  (30, null, 'Sheila Holiday', 1, 2, null),
  (38, null, 'Dan Ridgeway', 1, 1, null),
  (38, null, 'Fred Stone', 1, 2, null),
  (38, null, 'Maureen Adair', 1, 3, null),
  (38, null, 'Ian Hamiltone', 1, 4, null),
  (41, 'luis-van-rooten', null, 1, 1, null),
  (41, 'tony-randall', null, 1, 2, null),
  (41, 'russell-thorson', null, 1, 3, null),
  (41, 'jim-boles', null, 1, 4, null),
  (41, 'robert-dryden', null, 1, 5, null),
  (41, 'carlton-e-morse', null, 5, 6, 'created the series'),
  (41, 'carlton-e-morse', null, 8, 7, null);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order, notes)
select m.episode_id, p.person_id, c.role_id, c.billing, c.notes from v49_ecr c join v49_map m using (k)
  join crv.person p on p.is_active and (p.slug = c.slug or (c.slug is null and p.full_name = c.new_name))
 where not exists (select 1 from crv.episode_credit y where y.episode_id = m.episode_id and y.person_id = p.person_id and y.role_id = c.role_id);
insert into crv.recording (show_id, episode_id, file_path, file_bytes, source_name, mime_type, is_on_hand, notes)
select m.show_id, m.episode_id, v.p, v.b, 'Walter''s MP3 collection', 'audio/mpeg', true, 'Matched by date in the file name (V0049).' from (values
  (3, 'D:\OTR\Shows\Drama\Mercury Summer Theater\Mercury Summer Theater - [46.06.21] The Hitchhiker.mp3', 14124138),
  (4, 'D:\OTR\Shows\Large Format Files\Mercury Summer Theatre\1946-06-28 Jane Eyre.mp3', 27145728),
  (5, 'D:\OTR\Shows\Large Format Files\Mercury Summer Theatre\1946-07-05 A Passenger To B.mp3', 27587521)) as v(k, p, b) join v49_map m using (k)
 where not exists (select 1 from crv.recording r where r.show_id = m.show_id and r.file_path = v.p);
-- I Love Adventure episode 7 is the re-production of the audition
update crv.episode e set remake_of_episode_id = a.episode_id from crv.show s, crv.episode a
 where s.slug = 'i-love-adventure' and e.show_id = s.show_id and e.episode_number = 7 and a.show_id = s.show_id and a.kind_id = 2
   and a.released = date '1945-05-21' and e.remake_of_episode_id is null;

do $$ begin
  if (select count(*) from v49_ep) <> (select count(distinct k) from v49_map) then raise exception 'episodes not all matched'; end if;
  if exists (select 1 from v49_map group by k having count(*) > 1) then raise exception 'an episode matched twice'; end if;
  if (select count(*) from v49_cr_ep) <> 9 then raise exception 'held or split credits not all matched: %', (select count(*) from v49_cr_ep); end if;
  if exists (select 1 from v49_ecr c where not exists (select 1 from crv.person p where p.is_active and (p.slug = c.slug or (c.slug is null and p.full_name = c.new_name)))) then raise exception 'unknown person'; end if;
end $$;

select crv.queue_rebuild('show', 'mercury-summer-theatre', 'V0049');
select crv.queue_rebuild('show', 'lux-radio-theatre-south-africa', 'V0049');
select crv.queue_rebuild('show', 'i-love-adventure', 'V0049');
select crv.queue_rebuild('show', 'columbia', 'V0049');
select crv.queue_rebuild('show', 'cavalcade-of-america', 'V0049');
select crv.queue_rebuild('show', 'mercury-theatre', 'V0049');
select crv.queue_rebuild('show', 'lux', 'V0049');

commit;
