-- V0080: Rocky Jordan episode log (Walter, 2026-12-20: "proceed to next batch"; then "follow The Great Detectives
-- and Wikipedia", "use Jack Moyles, with reference", "add what you can")
--
-- Synopses: 92, in our own words, from The Great Detectives of Old Time Radio (Rocky Jordan podcast, one-line
-- episode summaries): 88 of #1-97 and four 1951 shows. None found for #3 Dressed to Kill or #13 Black Ink; #5, #9,
-- #18, #28, #57, #59, #60 are not known to survive. #29 The Make Up Man (May 22, 1949) and #30 Desert Betrayal
-- (May 29) follow The Great Detectives and Wikipedia, as this log (Haendiges) already did; OTRR has them reversed.
-- Repeats: #92, #94, #96 restage the stories of #36, #32, #7 (new performances), linked by remake_of_episode_id.
--
-- Added from Walter's Jerry Haendiges and otrDoc logs (OTRR agrees):
--   * George Raft's audition, March 28, 1951, The Man from Damascus (survives), unnumbered.
--   * 1951: July 18 (log #4; until now a rebroadcast of June 27, switched off) and August 29 (log #10; only the
--     Los Angeles Times lists it, per Mystery*File).
--   * 1952 summer run, July 6 - September 7, 10 shows, titles unknown. Mystery*File found no Rocky Jordan in the
--     Los Angeles Times between August 29, 1951 and October 13, 1952; noted on each.
--   * 1952-53 run, October 13, 1952 - June 26, 1953 (Mondays, then Fridays from January 16, 1953): the 32 shows
--     not yet in this log; otrDoc titles February 20, 1953 "Four Meetings".
--   * The second 1955 audition (two 15-minute shows, August 25, 1955).
--   Existing titles for 1951-53 shows (from earlier imports) are kept.
-- Episodes after #97 are renumbered in date order: 1951 #98-107, summer 1952 #108-117, 1952-53 #118-154.
-- 1952-53 star: Jack Moyles, cited to Mystery*File (Broadcasting, October 6, 1952: Rainier Brewing on the Columbia
-- Pacific Network from October 13, 1952); the OTRR log names George Raft.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, v.t, v.u, date '2026-12-20' from (values
  ('OTRR Series Helps: Rocky Jordan', 'https://www.otrr.org/FILES/Synopsis_txt/R_Series/Rocky_Jordan.txt'),
  ('The Great Detectives of Old Time Radio: Rocky Jordan', 'https://www.greatdetectives.net/detectives/rocky-jordan/'),
  ('Mystery*File: Rocky Jordan', 'https://mysteryfile.com/blog/?p=12982')
) as v(t, u)
 where not exists (select 1 from crv.reference_source r where r.title = v.t and r.is_active);

-- 1. Synopses
drop table if exists _sy, _sy2;
create temp table _sy (num int, synopsis text) on commit drop;
insert into _sy values
 (1, 'A very tall woman turns up at the Cafe Tambourine and announces that Rocky is going to marry her, for $5,000.'),
 (2, 'A dancer whose act is drawing customers away from the Tambourine asks Rocky to protect her.'),
 (4, 'Rocky opens the newspaper to read that he has been found dead.'),
 (6, 'Three different people offer Rocky money to tell them where to find a former partner who owes him $15,000.'),
 (7, 'After a heavy loss at cards, Rocky is pressed to pay up, and then the gun that killed Ace, the man he owed, turns up in his desk.'),
 (8, 'Rocky turns down an offer of extra fire insurance, and that same night the Tambourine catches fire.'),
 (10, 'A sand diviner tells Rocky he will meet a blonde and face death.'),
 (11, 'A tall, beautiful woman asks Rocky to find her missing husband.'),
 (12, 'Three camels sent by an old friend bring Rocky nothing but trouble.'),
 (14, 'A beggar boy hides in the Tambourine and then disappears.'),
 (15, 'Rocky finds more money in his bank account than he put there, and is drawn into a jewel robbery.'),
 (16, 'A photographer comes to Rocky for help and is murdered.'),
 (17, 'An old seafaring acquaintance borrows Rocky''s boat to salvage a wreck, and a newspaper story tying Rocky to the expedition brings unwelcome visitors.'),
 (19, 'A teenage burglar Rocky turns over to the police gets away from them, only to be shot by someone else.'),
 (20, 'An old friend of Rocky''s lies wounded in hospital and will not talk to Rocky or anyone else.'),
 (21, 'A woman waiting at the Tambourine for a sailor draws the wrong kind of attention.'),
 (22, 'Rocky gets a sudden offer to buy the Tambourine, and a woman with a gun warns him not to sell.'),
 (23, 'An artist who sketches the people he meets gives Rocky a pencil portrait, and an Australian sailor beats Rocky up and steals it.'),
 (24, 'New York mobsters are forcing Cairo cafe owners to sell out cheap, and Rocky is next on their list.'),
 (25, 'A plane carrying Rocky''s shipment crashes, and when his insurance pays more than the cargo was worth, a lot of people are angry with him.'),
 (26, 'A friend asks Rocky to hide him from the police and clear him of a theft from a member of Cairo''s diplomatic corps.'),
 (27, 'A friend lends her passport to a woman who shares an enemy with Rocky; when that enemy is murdered, Rocky is the prime suspect.'),
 (29, 'A Hollywood make-up man in Cairo asks Rocky to protect him after someone takes shots at him.'),
 (30, 'A muezzin is stabbed in the street, and Rocky is found unconscious with the knife in his hand.'),
 (31, 'A missionary everyone liked is found dead at the Tambourine.'),
 (32, 'A disfigured man blames Rocky for his injuries, and offers to forgive him if Rocky tracks down a dangerous fugitive.'),
 (33, 'An old friend wants Rocky to put up money for a get-rich-quick plan to buy the Suez Canal.'),
 (34, 'Rocky samples his favorite bottled water at the importer''s, passes out, and wakes up in the desert fifty miles from Cairo.'),
 (35, 'Rocky hires a singer for the Tambourine; she is harassed at work, and then Rocky finds her dead.'),
 (36, 'A man asks Rocky to look after his unmarried daughter.'),
 (37, 'A woman warns of a bomb in a pawnshop, and after it goes off she says another will explode within hours.'),
 (38, 'A respected old man, stabbed and dying, asks Rocky to carry out his last request.'),
 (39, 'A Spanish gypsy wants to leave her people to marry an outsider, but a jealous former suitor comes after her.'),
 (40, 'An old friend hands Rocky the deed to a South African gold mine.'),
 (41, 'Rocky finds Captain Sam Sabaaya beaten in an alley, and Sabaaya will not say why.'),
 (42, 'Rocky is caught up in the robbery of a desert caravan carrying gum.'),
 (43, 'Rocky meets a woman from Istanbul who is being hunted by a dangerous man.'),
 (44, 'A man collapses dead against the window of the Tambourine.'),
 (45, 'A friend asks to stay with Rocky while a Brazilian woman is out for revenge.'),
 (46, 'A man in a boat warns Rocky and then dies.'),
 (47, 'Rocky learns he is the beneficiary of a large insurance policy taken out by a woman who claimed to be his wife.'),
 (48, 'Rocky gets a threatening phone call and learns that two other men have already been killed.'),
 (49, 'A man who refused to give his name at the Tambourine is murdered, and people suspect Rocky knew him.'),
 (50, 'A young woman being chased is waved off as a family matter, but it turns out to be a kidnapping.'),
 (51, 'A friend gets into trouble trying to sell a rare bowl on the black market.'),
 (52, 'The photographer who made postcards for Rocky disappears.'),
 (53, 'Rocky is sent a black ball, threatened, and pressed to pay gambling debts from Monte Carlo that he never ran up.'),
 (54, 'A Dutchman is found frozen to death in the desert.'),
 (55, 'A friend arriving from England vanishes with a million dollars.'),
 (56, 'Rocky is woken in the night and ordered to leave Egypt within 36 hours, with no reason given.'),
 (58, 'Veiled men are hunting the newest employee at the Tambourine.'),
 (61, 'A naive tourist from Cairo, Illinois stumbles into real intrigue in Cairo, Egypt, and Rocky has to sort it out.'),
 (62, 'Rocky refuses to give a man an alibi, and the man''s daughter is shot after leaving the Tambourine.'),
 (63, 'Rocky is accused of murdering a gangster he quarreled with, who was killed in a bank vault.'),
 (64, 'An artist pays a debt with a painting, a wealthy buyer carries it off, and Rocky finds the artist dead.'),
 (65, 'Rocky survives attempts on his life and finds a man killed by cyanide gas in a bathhouse.'),
 (66, 'Two men start following Rocky after a letter tells him an old flame is back in Cairo.'),
 (67, 'A wealthy woman offers Rocky $1,000 to break up her daughter''s affair with a gambler he knows.'),
 (68, 'Captain Sabaaya asks Rocky to get Sergeant Greco out of a jam, even though Greco recently tried to arrest Rocky on a false charge.'),
 (69, 'A doctor Rocky sent to prison in Istanbul seems to be plotting against him in Cairo, though the doctor died in prison.'),
 (70, 'The leader of Cairo''s Chinese community, a friend of Rocky''s, summons him home, kills a man in front of him, and tells him to tell anyone he likes.'),
 (71, 'An acquaintance dies at the Tambourine, and Rocky learns he was carrying a rare white scarab.'),
 (72, 'A woman tries to shoot a man at the Tambourine; he runs off before anyone can identify him.'),
 (73, 'A gunman leaves a diamond behind at the Tambourine, and Rocky is drawn into a murder.'),
 (74, 'A friend steps off a train, pretends not to know Rocky, and is killed.'),
 (75, 'A man collapses in the Tambourine and asks Rocky to find a dancer.'),
 (76, 'Captain Sabaaya sends Rocky undercover as an American buyer on the black-market drug trade.'),
 (77, 'A racketeer pressures Rocky to let him put gambling tables in the Tambourine.'),
 (78, 'A German is murdered, and his brother fears he will be next.'),
 (79, 'Rocky sees a plane go down and is chased by a man with a machine gun.'),
 (80, 'An old friend who cannot go back to the Congo after killing a man asks Rocky to run his copper mine.'),
 (81, 'A beggar is blamed for the murder of a wealthy businessman.'),
 (82, 'A man dressed as a Foreign Legionnaire is shot near Rocky''s home, the first in a string of killings.'),
 (83, 'Rocky sees a woman in a white evening gown commit a murder, but another witness says the killer was a man.'),
 (84, 'An American businessman wants Rocky to sell a beer brewed from an ancient Egyptian formula.'),
 (85, 'A man hired to kill Rocky offers to break the contract if Rocky pays him twice the fee.'),
 (86, 'A woman hires Rocky to protect her daughter, who is kidnapped and taken to a rich man''s house.'),
 (87, 'Rocky is offered $5,000 to find out who killed an Irish woman.'),
 (88, 'After Eddie Largo is killed, suspicion falls on his widow.'),
 (89, 'Rocky holds a package for a woman and is pulled into the affair of a sacred relic and a murder.'),
 (90, 'While Rocky is at the Cairo docks, a beautiful American tourist kisses him.'),
 (91, 'A gangster goes after Rocky when he refuses to join a black-market currency racket.'),
 (92, 'A father asks Rocky to protect his daughter, without telling him from what.'),
 (93, 'A reporter collapses from a drugged drink and then invites Rocky into a blackmail racket.'),
 (94, 'A disfigured man blames Rocky for his injuries, and offers to forgive him if Rocky tracks down a wanted criminal.'),
 (95, 'A woman leaves Rocky a manila envelope holding something she says is worth a great deal of money.'),
 (96, 'Rocky is implicated in the murder of a gambler named Ace, and is dealt a hand of king, queen and jack.'),
 (97, 'An American is murdered, and Sergeant Greco suspects Rocky.');
create temp table _sy2 (episode_id bigint, synopsis text) on commit drop;
insert into _sy2 values
 (17785, 'Rocky gets involved with a widow who knew a friend of his killed in a hotel fire.'),
 (17786, 'Rocky is pulled out of bed, given an injection, and told that the Cafe Tambourine has been shut down.'),
 (17787, 'Rocky''s bartender goes into hiding while Rocky tries to learn why the police are hunting for him and his yellow Fiat.'),
 (17790, 'A boat carrying liquor to the Tambourine is attacked on the Nile.');

update crv.episode e set synopsis = y.synopsis
  from _sy y where e.show_id = 17 and e.episode_number = y.num and e.is_active and coalesce(btrim(e.synopsis), '') = '';
update crv.episode e set synopsis = y.synopsis
  from _sy2 y where e.episode_id = y.episode_id and e.show_id = 17 and coalesce(btrim(e.synopsis), '') = '';

-- 2. Repeats
update crv.episode e set remake_of_episode_id = o.episode_id,
       notes = concat_ws(' ', e.notes, 'V0080: a new performance of the story first heard as #' || m.orig || '.')
  from (values (92, 36), (94, 32), (96, 7)) as m(num, orig), crv.episode o
 where e.show_id = 17 and e.episode_number = m.num and e.is_active
   and o.show_id = 17 and o.episode_number = m.orig and o.is_active
   and e.remake_of_episode_id is distinct from o.episode_id;

-- 3. New episodes (regular shows get temporary high numbers; renumbered below)
drop table if exists _new;
create temp table _new (d date, kind smallint, title text, survives boolean, note text, synopsis text) on commit drop;
insert into _new values
 (date '1951-03-28', 2, 'The Man from Damascus', true, 'George Raft''s audition (Haendiges, otrDoc); a new performance of the 1949 story.', 'A disfigured man asks Rocky to help him find a dangerous fugitive he wants revenge on.'),
 (date '1951-07-18', 1, null, null, 'Log number 4 (CBS, 1951 (George Raft)). Added in V0080.', null),
 (date '1951-08-29', 1, null, null, 'Log number 10 (CBS, 1951 (George Raft)); last show of the season. Only the Los Angeles Times lists it (Mystery*File). Added in V0080.', null),
 (date '1955-08-25', 2, 'Audition Show (second episode)', true, 'Haendiges log: the second of two 15-minute audition shows for a series reprise that never happened. Added in V0080.', null);
insert into _new
select d::date, 1, case when d::date = date '1953-02-20' then 'Four Meetings' end, null,
       case when d::date < date '1952-10-01'
            then 'CBS, summer 1952 (Haendiges, otrDoc, OTRR). Mystery*File found no Rocky Jordan in the Los Angeles Times between August 29, 1951 and October 13, 1952. Added in V0080.'
            else 'CBS (Columbia Pacific Network), 1952-53 (Haendiges, otrDoc). Added in V0080.' end, null
  from (select generate_series(date '1952-07-06', date '1952-09-07', interval '7 days') d
        union all select generate_series(date '1952-10-13', date '1953-01-05', interval '7 days')
        union all select generate_series(date '1953-01-16', date '1953-06-26', interval '7 days')) g;

insert into crv.episode (show_id, episode_number, number_status, title, synopsis, notes, survives, released, released_precision, kind_id)
select 17, case when n.kind = 1 then 20000 + row_number() over (order by n.d) end,
       case when n.kind = 1 then 'assigned' else 'unknown' end,
       n.title, n.synopsis, n.note, n.survives, n.d, 'day', n.kind
  from _new n
 where not exists (select 1 from crv.episode e where e.show_id = 17 and e.released = n.d and e.kind_id = n.kind and e.is_active
                     and (n.kind = 1 or e.title = n.title));

-- the July 18, 1951 broadcast is its own show, not a rebroadcast of June 27
update crv.broadcast set is_active = false, notes = concat_ws(' ', notes, 'V0080: July 18 is its own show (log #4).')
 where show_id = 17 and episode_id = 17784 and air_date = date '1951-07-18' and is_active;

insert into crv.broadcast (episode_id, show_id, air_date, network_id, feed, status, airing_type, airing_type_is_auto)
select e.episode_id, 17, e.released, 4, 'unspecified', 'aired', 'original', false
  from crv.episode e
 where e.show_id = 17 and e.kind_id = 1 and e.is_active and e.released >= date '1951-01-01'
   and not exists (select 1 from crv.broadcast b where b.episode_id = e.episode_id and b.is_active);

-- 4. Renumber everything after #97 in date order
update crv.episode set episode_number = episode_number + 10000
 where show_id = 17 and kind_id = 1 and is_active and released >= date '1951-01-01' and episode_number < 10000;
update crv.episode e set episode_number = 97 + r.rn
  from (select episode_id, row_number() over (order by released) rn from crv.episode
         where show_id = 17 and kind_id = 1 and is_active and released >= date '1951-01-01') r
 where e.episode_id = r.episode_id and e.episode_number is distinct from 97 + r.rn;

-- 5. Network runs
update crv.show_network_run set last_aired = date '1951-08-29' where show_network_run_id = 156 and last_aired < date '1951-08-29';
update crv.show_network_run set first_aired = date '1952-10-13' where show_network_run_id = 155 and first_aired > date '1952-10-13';
update crv.show_network_run set last_aired = date '1953-06-26' where show_network_run_id = 154 and last_aired < date '1953-06-26';
insert into crv.show_network_run (show_id, network_id, first_aired, first_aired_precision, last_aired, last_aired_precision, airing_type, frequency, notes)
select 17, 4, date '1952-07-06', 'day', date '1952-09-07', 'day', 'original', 'weekly', 'CBS, summer 1952 (Haendiges, otrDoc, OTRR; not found in the Los Angeles Times by Mystery*File)'
 where not exists (select 1 from crv.show_network_run where show_id = 17 and first_aired = date '1952-07-06' and is_active);

-- 6. Credits: George Raft on his audition; Jack Moyles on the 1952-53 run (Mystery*File)
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order)
select e.episode_id, 2291, (select role_id from crv.credit_role where code = 'actor'), 1
  from crv.episode e
 where e.show_id = 17 and e.kind_id = 2 and e.released = date '1951-03-28' and e.is_active
   and not exists (select 1 from crv.episode_credit c where c.episode_id = e.episode_id and c.person_id = 2291 and c.is_active);
insert into crv.episode_credit (episode_id, person_id, role_id, billing_order)
select e.episode_id, 179, (select role_id from crv.credit_role where code = 'actor'), 1
  from crv.episode e
 where e.show_id = 17 and e.kind_id = 1 and e.is_active and e.released between date '1952-10-13' and date '1953-06-26'
   and not exists (select 1 from crv.episode_credit c where c.episode_id = e.episode_id and c.person_id = 179 and c.is_active);

-- 7. Citations
insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', e.episode_id::text, 'synopsis', 'probable'
  from crv.episode e, crv.reference_source r
 where e.show_id = 17 and e.is_active and coalesce(btrim(e.synopsis), '') <> ''
   and r.title = 'The Great Detectives of Old Time Radio: Rocky Jordan' and r.is_active
   and not exists (select 1 from crv.citation c where c.table_name = 'episode' and c.record_id = e.episode_id::text and c.column_name = 'synopsis' and c.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence)
select r.source_id, 'episode', e.episode_id::text, null, 'cast: Jack Moyles (Broadcasting, Oct 6, 1952)', 'probable'
  from crv.episode e, crv.reference_source r
 where e.show_id = 17 and e.kind_id = 1 and e.is_active and e.released between date '1952-10-13' and date '1953-06-26'
   and r.title = 'Mystery*File: Rocky Jordan' and r.is_active
   and not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode' and c.record_id = e.episode_id::text and c.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence)
select r.source_id, 'episode', e.episode_id::text, null, 'date', 'probable'
  from crv.episode e, crv.reference_source r
 where e.show_id = 17 and e.is_active and e.released between date '1951-08-29' and date '1952-09-07'
   and r.title = 'Mystery*File: Rocky Jordan' and r.is_active
   and not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode' and c.record_id = e.episode_id::text and c.is_active);

do $$ begin
  if (select count(*) from crv.episode where show_id = 17 and is_active and coalesce(btrim(synopsis), '') <> '') < 93 then
    raise exception 'V0080: synopses incomplete';
  end if;
  if (select count(*) from crv.episode where show_id = 17 and kind_id = 1 and is_active) <> 154
     or (select max(episode_number) from crv.episode where show_id = 17 and is_active) <> 154 then
    raise exception 'V0080: expected 154 numbered shows';
  end if;
  if (select released from crv.episode where show_id = 17 and episode_number = 118) <> date '1952-10-13' then
    raise exception 'V0080: numbering';
  end if;
  if (select count(*) from crv.episode where show_id = 17 and kind_id = 2 and is_active) <> 3 then
    raise exception 'V0080: auditions';
  end if;
end $$;

select crv.queue_rebuild('show', 'rocky-jordan', 'episode log (V0080)');

commit;
