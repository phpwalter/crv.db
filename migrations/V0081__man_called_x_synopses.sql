-- V0081: The Man Called X synopses (Walter, 2026-12-20: "proceed to next batch")
--
-- 108 synopses, in our own words, from The Great Detectives of Old Time Radio (The Man Called X podcast, one-line
-- episode summaries; RadioGOLDINdex notes on oldtimeradiodownloads for #1, #4, #47, #48). Matched by date and
-- story; existing titles (Walter's logs) are kept. Titles filled where missing: #1, #2, #4, #10, #26, #66.
-- #84 and #93 restage #48 and #42 (linked with remake_of_episode_id).
-- For Walter (not changed):
--   * #92 (December 16, 1950) is titled "Belgium Congo", but The Great Detectives has "Red Messenger" (Australia)
--     that night and the Belgian Congo story on December 30 (#94 Rhythm of Death). No synopsis on #92.
--   * #147 (January 1, 1952) is titled "Sabotage at Ankara Turkey"; The Great Detectives has "Petroleum Sabotage in
--     Lima" that night. No synopsis.
--   * #160 Cobalt Conspiracy in Tanganyika is April 1, 1952 here, March 18 in The Great Detectives.
--   * Circulating shows not in this log: August 28, 1944 (Murder, Music and a Blonde Madonna), October 7, 1944
--     (My Sweet Misses Me), March 3, 1945 (Into Berlin). #169 Turtle Island Vacation: The Great Detectives dates it
--     July 30, 1946.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, 'The Great Detectives of Old Time Radio: The Man Called X', 'https://www.greatdetectives.net/detectives/the-man-called-x/', date '2026-12-20'
 where not exists (select 1 from crv.reference_source r where r.title = 'The Great Detectives of Old Time Radio: The Man Called X' and r.is_active);

drop table if exists _sy;
create temp table _sy (episode_id bigint, num int, synopsis text) on commit drop;
insert into _sy values
 (17798, 1, 'Ken Thurston travels to India after learning that the man he was to deliver a contract to has been murdered, and finds intrigue in a maharajah''s palace.'),
 (17799, 2, 'A jeweler warns Ken that two priceless industrial diamonds will fall into Nazi hands unless he stops it.'),
 (17801, 4, 'A mysterious woman kisses Ken in a New York theatre lobby, and he follows her, and her jewelry, to France.'),
 (17802, 5, 'An expert scientist on an Antarctic expedition disappears along with a supply of uranium.'),
 (17804, 7, 'Ken looks into a run of sabotage at oil refineries.'),
 (17805, 8, 'Ken investigates why one ship vanished after its companion vessel reached harbor safely.'),
 (17807, 10, 'Ken goes west to investigate a fire that killed twenty-three boys at a camp.'),
 (17808, 11, 'Ken travels to Central America to head off a coup.'),
 (17811, 14, 'Servicemen coming home are swindled with promises of houses in Hawaii, and Ken himself is implicated.'),
 (17813, 16, 'Ken fakes his own death to catch a dangerous criminal obsessed with silver.'),
 (17814, 17, 'Pegon''s cousin reports that three Rembrandts in a New York gallery are forgeries, and Ken goes to Brazil to find the real paintings.'),
 (17818, 21, 'Ken sees to it that a shipment of badly needed radium reaches a hospital in Manila.'),
 (17820, 23, 'Ken goes to Lisbon to break a racket that uses sham marriages to get women into the United States.'),
 (17821, 24, 'Ken goes to the Arizona border to investigate illegal crossings tied to an outbreak of smallpox.'),
 (17823, 26, 'Ken goes to Saigon after an anthropologist who vanished on an expedition turns up murdered.'),
 (17827, 30, 'Ken goes to Monte Carlo to find Pegon, who has falsely claimed to have information about a terrible new weapon.'),
 (17828, 31, 'Ken goes to the Philippines to stop the theft of a gold shipment.'),
 (17829, 32, 'Ken goes to Oregon to investigate sabotage at a lumber mill.'),
 (17832, 35, 'Ken discovers that a leading scientist on an aviation project actually died in the war.'),
 (17833, 36, 'Ken goes to Algiers after an archaeologist warns that something hidden in ancient ruins could threaten world peace.'),
 (17834, 37, 'Ken goes to Greece to investigate black-market sales of medicine.'),
 (17835, 38, 'A report on an Arctic expedition that could open the region to settlement goes missing.'),
 (17836, 39, 'Ken investigates a string of accidents at a phosphate mine in Tahiti, one of which killed the man who had asked for his help.'),
 (17837, 40, 'Ken goes to Uruguay after a friend is killed looking into a meat shipment condemned by inspector Pegon Zellschmidt.'),
 (17838, 41, 'Ken goes to Colombia to defeat a plot to destabilize the country and Latin America with it.'),
 (17839, 42, 'After a plane crash in the Middle East, Ken meets a young girl in the desert who says she does not want to grow up.'),
 (17840, 43, 'Ken is guarding a shipment of seed in Naples when two war orphans rob him.'),
 (17841, 44, 'Ken learns that a man posing as a British knight from the Air Ministry is really a criminal and a spy.'),
 (17842, 45, 'Cases of parrot fever where there are no parrots send Ken to Bhutan after a Nazi designer of biological weapons.'),
 (17843, 46, 'Ken goes to Shalakar after an American businessman is expelled on false charges.'),
 (17844, 47, 'Ken goes to Los Angeles to look into a missing radioactive isotope; a physics teacher who told him about it is shot.'),
 (17845, 48, 'Acting on a tip, Ken and Pegon board a boat in the East Indies to catch an international criminal.'),
 (17846, 49, 'A note from Pegon sends Ken to Panama to prevent a coup.'),
 (17847, 50, 'Ken and Pegon travel the Niger River to stop a sale of stolen weapons.'),
 (17848, 51, 'At Valley Forge, Ken searches for George Washington''s candlestick, the key to recovering treasure looted by the Nazis.'),
 (17849, 52, 'In Switzerland, Ken stays with a supposedly retired master counterfeiter he suspects is back in business.'),
 (17850, 53, 'Ken goes to Luxembourg to stop a scheme to smuggle war criminals into the United States.'),
 (17851, 54, 'Ken follows a lead that a friend of Pegon''s sold useless pesticides meant for South America.'),
 (17852, 55, 'Pegon meets an old sailor friend who supposedly went down with a ship carrying medicine.'),
 (17853, 56, 'Ken goes to Paraguay on the trail of jewel thieves.'),
 (17863, 66, 'Ken goes to Bangkok in search of a large tin deposit and a murderer.'),
 (17872, 75, 'Ken goes to Cambodia to prevent the sabotage of a major dam project.'),
 (17873, 76, 'A young woman with amnesia helps Ken recover stolen paintings meant to pay for a future for Italian war orphans.'),
 (17874, 77, 'Ken goes to Burma, where stranded war refugees are clashing with local farmers.'),
 (17875, 78, 'Ken goes to Mexico to break up a smuggling ring.'),
 (17876, 79, 'Ken and Pegon board a ship to guard a shipment of gold bound for China from pirates.'),
 (17877, 80, 'Ken goes to Australia to find out what is going wrong with a friend''s experiments in turning seawater into fresh water.'),
 (17878, 81, 'Ken and Pegon go to Madagascar to rescue an atomic physicist from a ruthless gangster.'),
 (17879, 82, 'Ken and Pegon go to Sicily to take on the Mafia, with only a dying circus performer''s last words to go on.'),
 (17880, 83, 'A woman dies on a train after giving Ken a box of custom-made cigarettes, and he follows the trail to Ankara, a killer and atomic secrets.'),
 (17881, 84, 'Ken boards a freighter in Indonesia hoping to catch the head of an international spy ring.'),
 (17882, 85, 'Ken sails on a cattle boat to a Greek island to recover stolen radioactive isotopes.'),
 (17883, 86, 'A famous scientist disappears, and a music box sent through the mail takes Ken behind the Iron Curtain to Czechoslovakia.'),
 (17884, 87, 'Ken goes to Burma after a telegraph operator in Rangoon is shot to stop him sending a message.'),
 (17885, 88, 'Ken goes to Tibet to defeat a Communist plot to take control of the country.'),
 (17886, 89, 'A friend of Ken''s disappears from his Virginia home with the secret of a deciphering machine.'),
 (17887, 90, 'Ken goes to Guatemala after a new airborne form of cholera is stolen.'),
 (17888, 91, 'Ken goes to Beirut to stop arms smuggling that threatens to destabilize the Middle East.'),
 (17890, 93, 'After a plane crash in the Middle East, Ken meets a young girl who has lost the will to live.'),
 (17891, 94, 'Ken goes to the Belgian Congo to stop an uprising that threatens a uranium mine.'),
 (17892, 95, 'Ken goes to Uruguay after engraving plates, developed by the Nazis, that make nearly perfect counterfeit money.'),
 (17893, 96, 'Ken goes to Cuba to find the source of a sabotage manual.'),
 (17894, 97, 'Ken goes to Japan to stop a Communist plot to train a new group of kamikaze terrorists.'),
 (17895, 98, 'Ken rides the Orient Express in pursuit of an international criminal.'),
 (17896, 99, 'Ken goes to India after reports that a submarine flying the American flag is committing piracy.'),
 (17897, 100, 'Ken goes to West Germany to investigate sabotage at a coal mine that threatens the European economy.'),
 (17898, 101, 'Ken goes behind enemy lines in North Korea to rescue a respected analyst.'),
 (17899, 102, 'On a plane in Tehran, Ken meets a contact carrying details of Soviet plans for Iran.'),
 (17900, 103, 'Pegon is arrested for smuggling opium and says he was framed, and Ken goes to Guadalajara to find out who planted it.'),
 (17901, 104, 'Ken goes to a dude ranch near Helena, Montana to uncover a plot to smuggle foreign agents into the country.'),
 (17902, 105, 'Ken goes to the Netherlands to learn why a respected party leader signed a Communist-drafted peace petition.'),
 (17903, 106, 'Ken and Pegon go to Ecuador to bring back a witness needed to deport a dangerous foreign agent.'),
 (17904, 107, 'Ken goes to Ireland to recover stolen papers, staying among a group of suspicious characters.'),
 (17905, 108, 'Ken goes to India to protect efforts against famine and to counter propaganda attacking them.'),
 (17906, 109, 'Ken has to find out who is leaking information from a secret government project in New Mexico.'),
 (17907, 110, 'Ken fears that the murder of a crusading reporter is tied to a Puerto Rican nationalist group.'),
 (17908, 111, 'An Israeli friend tips Ken off about guns being smuggled from Turkey to Syria, and is then murdered.'),
 (17909, 112, 'Ken looks into why a young American official became involved with a married woman and died in a duel.'),
 (17910, 113, 'Pegon calls Ken before dawn from San Francisco to say he is with a man believed to be dead.'),
 (17911, 114, 'Ken goes to Haiti to investigate the murder of government officials by "zombies".'),
 (17912, 115, 'Ken goes to Hong Kong to investigate the smuggling of medical supplies into Communist China.'),
 (17913, 116, 'Ken goes behind the Iron Curtain to Romania to rescue an American businessman facing a show trial.'),
 (17914, 117, 'Ken sets out to stop black-market thefts of grain from warehouses in India.'),
 (17915, 118, 'Ken goes to an Amazon village where rubber production is threatened by unrest after the murder of a doctor friend.'),
 (17916, 119, 'Ken investigates a reporter''s death and a feud between his children, one of whom has Communist connections.'),
 (17917, 120, 'Ken goes after two men with access to American plans for answering a Soviet invasion of Western Europe.'),
 (17918, 121, 'Ken goes to Algiers to find out who caused the plane crash that killed a British statesman.'),
 (17919, 122, 'Ken flies to Indonesia to find who killed three American oilmen.'),
 (17931, 134, 'Ken goes to Chicago to find a missing agent and a "rumor factory" spreading false information.'),
 (17945, 148, 'Ken goes undercover as co-pilot on a flight carrying three scientists, one of whom has stolen a valuable element from Los Alamos.'),
 (17946, 149, 'Ken goes to Europe to find out who is undermining pro-democracy broadcasts aimed behind the Iron Curtain.'),
 (17947, 150, 'Ken investigates Soviet spying on American construction work in Casablanca.'),
 (17948, 151, 'An old friend tells Ken he has been caught up in a dirty racket, and is then murdered.'),
 (17949, 152, 'A scientist wearing Ken''s overcoat is murdered, and Ken goes to Japan to recover his work on protection against atomic radiation.'),
 (17950, 153, 'Ken investigates the murder of an American aid official and Soviet efforts to discredit American aid.'),
 (17951, 154, 'Ken goes to Egypt to obtain a halfpenny stamp that carries a coded report on Soviet activity.'),
 (17952, 155, 'Ken goes to Venezuela to defeat a scheme and carry out a friend''s dream of a trade route to the United States that would bring local jobs.'),
 (17953, 156, 'Ken suspects that a man murdered in Japan is a scientist last seen working on robotics in Alaska.'),
 (17954, 157, 'Ken goes to Lisbon to stop a former Nazi scientist who plans to kill NATO''s leaders with biological weapons.'),
 (17957, 160, 'Ken goes to Africa to investigate an uprising and finds a supply of cobalt may be at stake.'),
 (17959, 162, 'Ken helps a young man try for an Easter miracle by delivering a new tractor.'),
 (17960, 163, 'Ken goes to Wyoming to learn whether a scientist rumored to have worked for the Nazis caused an outbreak of foot-and-mouth disease.'),
 (17961, 164, 'After a courier carrying medical supplies is murdered in Malaysia, Ken goes there to deliver the medicine and confront the guerrillas responsible.'),
 (17962, 165, 'Ken goes to Afghanistan to keep the Soviets from obtaining the hydrogen bomb.'),
 (17963, 166, 'Ken goes behind the Iron Curtain to free a resistance leader forced to work in a Czech uranium mine.'),
 (17964, 167, 'In Athens, Pegon receives a fake Byzantine Bible that holds the key to a missing $10 million fortune meant for Greek war orphans.'),
 (17965, 168, 'Ken goes to a South American country to head off a revolution.'),
 (17966, 169, 'On vacation on a small island off the coast of Maine, Ken senses something is wrong.');

do $$ begin
  if exists (select 1 from _sy y left join crv.episode e on e.episode_id = y.episode_id and e.show_id = 96 and e.episode_number is not distinct from case when y.num = 169 then 169 else y.num end
              where e.episode_id is null) then
    raise exception 'V0081: episode ids do not match';
  end if;
end $$;

update crv.episode e set synopsis = y.synopsis
  from _sy y where e.episode_id = y.episode_id and e.show_id = 96 and coalesce(btrim(e.synopsis), '') = '';

update crv.episode e set title = t.title
  from (values (17798, 'The Quinine Contract'), (17799, 'Stolen Diamonds'), (17801, 'The Stolen Lavalier'), (17807, 'Mystery of the Indian Legend'), (17823, 'The Throne of Tay-Ninh'), (17863, 'Siam Tin Deposits')) as t(id, title)
 where e.episode_id = t.id and e.show_id = 96 and coalesce(btrim(e.title), '') = '';

update crv.episode e set remake_of_episode_id = m.orig,
       notes = concat_ws(' ', e.notes, 'V0081: a new production of the story first heard as #' || o.episode_number || '.')
  from (values (17881, 17845), (17890, 17839)) as m(id, orig) join crv.episode o on o.episode_id = m.orig
 where e.episode_id = m.id and e.remake_of_episode_id is distinct from m.orig;

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', y.episode_id::text, c.col, 'probable'
  from _sy y cross join (values ('synopsis')) as c(col),
       crv.reference_source r
 where r.title = 'The Great Detectives of Old Time Radio: The Man Called X' and r.is_active
   and not exists (select 1 from crv.citation x where x.source_id = r.source_id and x.table_name = 'episode' and x.record_id = y.episode_id::text and x.column_name = c.col and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', t.id::text, 'title', 'probable'
  from (values (17798), (17799), (17801), (17807), (17823), (17863)) as t(id), crv.reference_source r
 where r.title = 'The Great Detectives of Old Time Radio: The Man Called X' and r.is_active
   and not exists (select 1 from crv.citation x where x.source_id = r.source_id and x.table_name = 'episode' and x.record_id = t.id::text and x.column_name = 'title' and x.is_active);

do $$ begin
  if (select count(*) from crv.episode where show_id = 96 and is_active and coalesce(btrim(synopsis), '') <> '') < 108 then
    raise exception 'V0081: synopses incomplete';
  end if;
end $$;

select crv.queue_rebuild('show', 'man-called-x', 'synopses (V0081)');

commit;
