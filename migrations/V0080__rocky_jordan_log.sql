-- V0080: Rocky Jordan episode log (Walter, 2026-12-20: "proceed to next batch"; Adventure, logged shows)
--
-- Titles: the OTRR series log (1948-50 CBS West Coast #1-97, 1951 CBS summer run), filled in only where an
-- episode has no title; existing titles (from Walter's files) are kept. The numbering matches the OTRR log.
-- Synopses: 92 (88 of #1-97, plus four 1951 shows), in our own words, from The Great Detectives of Old Time Radio (Rocky Jordan podcast, one-line
-- episode summaries). No plot found for #3 Dressed to Kill or #13 Black Ink (both circulate); #5, #9, #18, #28,
-- #57, #59, #60 are not known to survive. 1951: #98, #102, #103, #105 have no known title.
-- Repeats: #92, #94, #96 restage the stories of #36, #32 and #7 (new live performances; the 1950 summaries
-- differ in detail), so they keep their own numbers and are linked with remake_of_episode_id.
-- For Walter (not changed):
--   * #29/#30: the OTRR log (and this log) has Desert Betrayal on May 22 and The Makeup Man on May 29, 1949;
--     The Great Detectives and Wikipedia have them the other way round.
--   * The 1952-53 run (#106-#110): OTRR credits George Raft; Mystery*File (Broadcasting, Oct 1952) says Jack
--     Moyles on the Columbia Pacific Network.
--   * Not in this log: the George Raft audition of March 28, 1951 (The Man from Damascus, circulates), the 1951
--     shows of July 18 and August 29, and most of the 1952-53 run.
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

drop table if exists _ti, _sy;
create temp table _ti (num int, title text) on commit drop;
insert into _ti values
 (1, 'The Bartered Bridegroom'),
 (2, 'Count Me Out'),
 (3, 'Dressed to Kill'),
 (4, 'The Man in the Morgue'),
 (5, 'A Letter from Higgins'),
 (6, 'Strangers Three'),
 (7, 'Ace High Straight'),
 (8, 'Up in Flames'),
 (9, 'Yesterday''s Santa'),
 (10, 'Death in the Sand'),
 (11, 'Escapade with Paula'),
 (12, 'The Case of the Sleepy Camel'),
 (13, 'Black Ink'),
 (14, 'Baksheesh Boy'),
 (15, 'Champagne, Caviar and Hot Ice'),
 (16, 'Red Stands for Blood'),
 (17, 'Twenty Fathoms Under'),
 (18, 'Forgotten Caravan'),
 (19, 'The Two O''Clock Man'),
 (20, 'The St. Louis Blues'),
 (21, 'Passport for Vivi'),
 (22, 'Everything Shipshape'),
 (23, 'Portrait of Rocky'),
 (24, 'My Quiet Friend'),
 (25, 'Consignment for Naples'),
 (26, 'Fall Guy'),
 (27, 'Lady in Disguise'),
 (28, 'Blood and Black Gold'),
 (29, 'Desert Betrayal'),
 (30, 'The Makeup Man'),
 (31, 'The Man They All Loved'),
 (32, 'The Man from Damascus'),
 (33, 'The Big Ditch'),
 (34, 'Journey to Nashier'),
 (35, 'The Map of Murder'),
 (36, 'The Broken Wing'),
 (37, 'The Race'),
 (38, 'The Coward of Mutah Kahn'),
 (39, 'Barlochi'),
 (40, 'Gold Fever'),
 (41, 'Cairo Vendetta'),
 (42, 'The Gum Queen'),
 (43, 'The Lady from Istanbul'),
 (44, 'A Stranger to the Desert'),
 (45, 'Adventure with Andrea'),
 (46, 'The Nile Runs High'),
 (47, 'Memento from Adelaide'),
 (48, 'Pattern for Revenge'),
 (49, 'The Man with No Name'),
 (50, 'Quest for Tanina'),
 (51, 'The Diorite Bowl'),
 (52, 'The Demarco Affair'),
 (53, 'The Black Ball'),
 (54, 'The Strange Death of Van Dorn'),
 (55, 'The Big Heist'),
 (56, 'High Pressure'),
 (57, 'The Notorious Mr. Marko'),
 (58, 'The Veiled People'),
 (59, 'The Late Mr. Maru'),
 (60, 'The Star of Egypt'),
 (61, 'The Man from Cairo'),
 (62, 'Smoke Screen'),
 (63, 'The Loomis Affair'),
 (64, 'The Face of Diana'),
 (65, 'An Air of Death'),
 (66, 'The Return of Toni'),
 (67, 'Madame Dulac''s Daughter'),
 (68, 'Paid in Full'),
 (69, 'Return of Dr. Perot'),
 (70, 'The Secret of Wong Lee'),
 (71, 'The White Beetle'),
 (72, 'The Perfect Witness'),
 (73, 'Fool Proof'),
 (74, 'The Strange Fate of Professor Amar'),
 (75, 'Holiday Weekend'),
 (76, 'Adventure in Zakazik'),
 (77, 'The Big Gamble'),
 (78, 'The Mystery of Carl Kleist'),
 (79, 'Horde of the Memlooks'),
 (80, 'Congo Copper'),
 (81, 'The Beggar of Farar'),
 (82, 'A Song in the Night'),
 (83, 'The Word of a Bishop'),
 (84, 'Pharaoh''s Formula'),
 (85, 'Shakedown'),
 (86, 'Dilemma'),
 (87, 'The Dead Colleen'),
 (88, 'Interlude with Lorraine'),
 (89, 'The Lotus Cup of Amin Ra'),
 (90, 'Cairo Tour'),
 (91, 'The Money Changers'),
 (92, 'The Broken Wing'),
 (93, 'City of Baksheesh'),
 (94, 'The Man from Damascus'),
 (95, 'Dr. Markoff''s Discovery'),
 (96, 'Ace High Straight'),
 (97, 'Trail of the Assassin'),
 (99, 'The Lady from Tangiers'),
 (100, 'The Genakos Affair'),
 (101, 'Valley of the Dead'),
 (104, 'The Man in the Nile');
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
 (29, 'A muezzin is stabbed in the street, and Rocky is found unconscious with the knife in his hand.'),
 (30, 'A Hollywood make-up man in Cairo asks Rocky to protect him after someone takes shots at him.'),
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
 (97, 'An American is murdered, and Sergeant Greco suspects Rocky.'),
 (99, 'Rocky gets involved with a widow who knew a friend of his killed in a hotel fire.'),
 (100, 'Rocky is pulled out of bed, given an injection, and told that the Cafe Tambourine has been shut down.'),
 (101, 'Rocky''s bartender goes into hiding while Rocky tries to learn why the police are hunting for him and his yellow Fiat.'),
 (104, 'A boat carrying liquor to the Tambourine is attacked on the Nile.');

update crv.episode e set title = t.title
  from _ti t join crv.show s on s.slug = 'rocky-jordan'
 where e.show_id = s.show_id and e.episode_number = t.num and e.is_active and coalesce(btrim(e.title), '') = '';

update crv.episode e set synopsis = y.synopsis
  from _sy y join crv.show s on s.slug = 'rocky-jordan'
 where e.show_id = s.show_id and e.episode_number = y.num and e.is_active and coalesce(btrim(e.synopsis), '') = '';

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', e.episode_id::text, 'synopsis', 'probable'
  from _sy y join crv.show s on s.slug = 'rocky-jordan'
  join crv.episode e on e.show_id = s.show_id and e.episode_number = y.num and e.is_active
  join crv.reference_source r on r.title = 'The Great Detectives of Old Time Radio: Rocky Jordan' and r.is_active
 where not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode'
                     and c.record_id = e.episode_id::text and c.column_name = 'synopsis' and c.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', e.episode_id::text, 'title', 'probable'
  from _ti t join crv.show s on s.slug = 'rocky-jordan'
  join crv.episode e on e.show_id = s.show_id and e.episode_number = t.num and e.is_active and e.title = t.title
  join crv.reference_source r on r.title = 'OTRR Series Helps: Rocky Jordan' and r.is_active
 where not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode'
                     and c.record_id = e.episode_id::text and c.column_name = 'title' and c.is_active);

update crv.episode e set remake_of_episode_id = o.episode_id,
       notes = concat_ws(' ', e.notes, 'V0080: a new performance of the story first heard as #' || m.orig || '.')
  from (values (92, 36), (94, 32), (96, 7)) as m(num, orig), crv.show s, crv.episode o
 where s.slug = 'rocky-jordan' and e.show_id = s.show_id and e.episode_number = m.num and e.is_active
   and o.show_id = s.show_id and o.episode_number = m.orig and o.is_active
   and e.remake_of_episode_id is distinct from o.episode_id;

update crv.episode e set notes = concat_ws(' ', e.notes, 'V0080: The Great Detectives and Wikipedia swap #29 and #30 (The Makeup Man on May 22, Desert Betrayal on May 29); this log follows OTRR.')
  from crv.show s
 where s.slug = 'rocky-jordan' and e.show_id = s.show_id and e.episode_number in (29, 30) and e.is_active
   and coalesce(e.notes, '') not like '%V0080: The Great Detectives and Wikipedia swap%';

do $$ begin
  if (select count(*) from crv.episode e join crv.show s using (show_id) where s.slug = 'rocky-jordan' and e.is_active and coalesce(btrim(e.synopsis), '') <> '') < 92 then
    raise exception 'V0080: Rocky Jordan synopses incomplete';
  end if;
  if exists (select 1 from crv.episode e join crv.show s using (show_id) where s.slug = 'rocky-jordan' and e.episode_number between 1 and 97 and e.is_active and coalesce(btrim(e.title), '') = '') then
    raise exception 'V0080: Rocky Jordan #1-97 still untitled';
  end if;
end $$;

select crv.queue_rebuild('show', 'rocky-jordan', 'episode log (V0080)');

commit;
