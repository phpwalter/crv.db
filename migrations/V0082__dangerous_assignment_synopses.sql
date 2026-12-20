-- V0082: Dangerous Assignment synopses (Walter, 2026-12-20: "proceed to next batch")
--
-- 99 synopses, in our own words, from The Great Detectives of Old Time Radio (Dangerous Assignment podcast,
-- one-line episode summaries). Matched by date and story; existing titles (Walter's logs) are kept.
-- Titles filled where missing: #11 White Jade, #52 Recover a Hospital Chart, #54 Atomic Fission Formula,
-- #81 Nazi Fugitive: Captain Shiller, and the unnumbered July 8, 1953 show, Picking Up a Bomb.
-- For Walter (not changed):
--   * #24 "Lefty & Sam" (July 19, 1950) carries the trained-seal story, which The Great Detectives dates
--     September 20, 1950; #32 "South America" (September 20) carries the Latin American agent story it dates
--     September 27. The unnumbered September 27, 1950 row has no synopsis.
--   * #23 "Deadly Bacteria" (June 7, 1950): The Great Detectives has a missing radio reporter in Istanbul that
--     night. #46 "Nazi Fugitive" (February 3, 1951): its Malaya rubber story is given to #48 "Malaya and Rubber".
--     #138 (December 24, 1952): The Great Detectives has a repeat of the Stockholm professors story (#19). None of
--     these three has a synopsis.
--   * #128 (October 15, 1952): The Great Detectives dates it 1951.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, 'The Great Detectives of Old Time Radio: Dangerous Assignment', 'https://www.greatdetectives.net/detectives/dangerous-assignment/', date '2026-12-20'
 where not exists (select 1 from crv.reference_source r where r.title = 'The Great Detectives of Old Time Radio: Dangerous Assignment' and r.is_active);

drop table if exists _sy;
create temp table _sy (episode_id bigint, synopsis text) on commit drop;
insert into _sy values
 (17193, 'A reporter tries to blackmail Steve into carrying a suitcase that holds a bomb, and Steve is called to Saigon.'),
 (17028, 'Steve Mitchell goes to Sicily to investigate the theft of relief supplies.'),
 (17029, 'Steve goes to Saigon to investigate the sabotage of two ships carrying American relief supplies.'),
 (17030, 'After another agent disappears, Steve takes his place in Nigeria to find a tribal chief and negotiate for valuable manganese deposits.'),
 (17032, 'Steve goes to Paris to find out who is killing the millionaires behind a joint venture to help the developing world.'),
 (17033, 'Steve goes to Lisbon to break a racket smuggling refugees, after a friend was killed trying to do the same.'),
 (17034, 'Steve goes to Zurich in search of a stolen Defense Department file.'),
 (17035, 'Steve goes to Panama to finish a dead friend''s search for a hidden cache of Japanese wartime weapons.'),
 (17036, 'Steve goes undercover in Tangiers as a soldier of fortune who looks like him, to find out who killed his double.'),
 (17037, 'Steve goes to Athens to recover stolen radar plans while several parties try to profit from them.'),
 (17038, 'Steve goes to Macao to bring back a fellow agent wanted for murder after a dead man turns up in his hotel room.'),
 (17039, 'Steve goes to San Diego to recover a stolen wire recording of an international conference.'),
 (17040, 'Steve goes to Switzerland to recover a forced confession that could topple a Central European government.'),
 (17041, 'Steve goes to Cairo, where a sheik is threatening not to renew the lease on a uranium mine.'),
 (17042, 'Steve goes to Trinidad to help recover sunken military secrets.'),
 (17043, 'Steve goes to Ecuador to look into cargo plane crashes apparently caused by flying saucers.'),
 (17044, 'Steve goes to Alaska to find two missing scientists, one of them a former Nazi.'),
 (17045, 'Steve goes to Paris to find a missing Baltic delegate and a briefcase full of military secrets.'),
 (17046, 'Steve goes to Stockholm to find a scientist''s son and break up a spy ring.'),
 (17047, 'Steve goes to Saudi Arabia to learn how 100,000 barrels of oil disappeared.'),
 (17048, 'Steve goes to Rangoon to investigate the murder of an American correspondent who was reporting on a refugee racket.'),
 (17049, 'Steve goes behind the Iron Curtain to deliver an antidote and rescue a brainwashed man.'),
 (17051, 'Steve goes to Istanbul, where a trained seal and his trainer are at the center of the murder of an agent investigating a spy ring.'),
 (17052, 'Steve goes to Indochina to capture a guerrilla leader.'),
 (17053, 'Steve goes to Vienna to find a female Nazi war criminal, presumed dead, who holds documents on American troop movements.'),
 (17054, 'Steve goes to Africa to bring back an enemy agent who is stirring up anti-American feeling.'),
 (17055, 'Steve goes to Paris to find the killer of a legendary detective before he murders key diplomats.'),
 (17056, 'Steve goes to Bombay to reach the key witness in the gunrunning case against an American businessman.'),
 (17057, 'Steve chases stolen microfilm of missile plans across Britain and Ireland.'),
 (17058, 'Steve is sent to the Balkans to find out what lies behind a series of murders at a supposedly cursed chromite mine.'),
 (17059, 'Steve goes to Latin America to bring out a foreign agent who will give up vital secrets if he is protected from the police and his old organization.'),
 (17061, 'Steve breaks up a gang that murders American tourists abroad and uses their identities to smuggle agents across borders.'),
 (17062, 'Steve goes to Tokyo to investigate a sabotage ring whose prime suspect is an old flame.'),
 (17063, 'Steve goes to Munich to intercept a stolen formula being smuggled out along a chain of couriers.'),
 (17064, 'Steve goes to northern Indochina to bring back an American clerk framed as a spy and captured by guerrillas.'),
 (17065, 'Steve goes to a South American country whose president, an American ally, is accused of plotting war with American help.'),
 (17066, 'Steve goes to Berlin to stop a racket that kidnaps people and demands ransom from their relatives.'),
 (17067, 'Steve goes to Richmond to find out why a foreign agent stole a Civil War map.'),
 (17069, 'Steve has to stop a leading citizen of an Eastern European country from walking into a trap set by a false friend.'),
 (17070, 'Steve is sent to Haiti to learn whether missing scientists are alive and to recover their research on submarine warfare.'),
 (17071, 'Steve goes to Madrid to find a prominent scientist who disappeared while defecting to the United States.'),
 (17072, 'Steve goes to Quebec to recover a murdered scientist''s report on new equipment for arctic warfare.'),
 (17073, 'Steve goes to Cairo to find a missing official whose accusation could bring down a Middle Eastern government friendly to the United States.'),
 (17075, 'Steve goes to Europe to clear the United States of stealing a cutlass that is a national symbol, while a Navy officer''s wife holds one of its jewels.'),
 (17076, 'Steve goes to Malaya to find a former Nazi who is stirring up rebellion and disrupting rubber production.'),
 (17077, 'Steve sets out to recover stolen Nazi plans for an improved buzz bomb before they are sold to the highest bidder.'),
 (17078, 'Steve goes to London to stop someone selling an American intelligence secret.'),
 (17079, 'Steve goes to South America to find out who killed a man carrying papers in Steve''s name.'),
 (17080, 'Steve is sent to Macao to find a hospital chart that could cost an American ally his re-election.'),
 (17081, 'Steve takes up the case of an old friend murdered in Panama over stolen dynamite, with a piece of string as his only clue.'),
 (17082, 'Steve goes to Java to draw out the man who stole half of a secret formula and killed the person holding it.'),
 (17083, 'Steve goes to the Balkans to recover a stolen top-secret file from an official who wants to be paid for it.'),
 (17084, 'Steve looks into how diplomatic information disappeared from an official''s home in the Middle East, and finds himself investigating the murder of the official''s wife.'),
 (17085, 'On the French Riviera, Steve must solve the murder of a famous writer to save a scientist who wants to defect.'),
 (17086, 'Steve is sent to a Balkan country to shut down an illegal anti-American radio station run by an American.'),
 (17087, 'Steve follows a tip about a Nazi war criminal to a china shop in Rotterdam that seems to have vanished.'),
 (17088, 'Steve is sent to a town in the American zone of West Germany to find the source of an epidemic.'),
 (17089, 'Steve goes to Trinidad to find a scientist who discovered an important microbe and then failed to report in.'),
 (17090, 'Steve investigates a series of explosions aimed at treaty negotiations in Japan.'),
 (17091, 'Steve goes to Rome to learn why someone tried to bribe a student into smuggling a recording cylinder that seems to hold only a routine report.'),
 (17092, 'In a South American country, Steve goes after an American wanted for killing a Fascist Party leader, a killing meant to stop an anti-American election.'),
 (17093, 'Steve enlists the notorious smuggler Captain Jaeger to break a smuggling racket in the South China Sea.'),
 (17109, 'Steve searches Dakar for a Nazi sea captain, supposedly dead, who was the key to an escape plan for Hitler.'),
 (17127, 'Steve goes to Darwin, Australia after a man who offered information on the hiding place of a wartime traitor is murdered.'),
 (17149, 'Steve goes to Port Said to recover a signed treaty stolen from a courier who was beaten and left for dead.'),
 (17155, 'Steve goes to Austria to obtain a dummy newspaper that carries information on foreign agents.'),
 (17156, 'In Indonesia, Steve enlists a bitter former Navy officer to help identify and stop a dangerous gunrunner.'),
 (17157, 'Steve parachutes into Brazil after a party of butterfly collectors, one of whom carries a sensitive American document being auctioned to the highest bidder.'),
 (17159, 'Steve goes to Havana to meet an informant and break a smuggling racket, and finds the informant murdered.'),
 (17160, 'Steve goes to Turkey to stop a thief from selling a sensitive file to the highest bidder.'),
 (17161, 'Steve gets into a Bavarian sanitarium holding an American journalist wanted on false charges behind the Iron Curtain.'),
 (17162, 'Investigating a leak from a project in Stockholm, Steve finds its head murdered, with only a nursery rhyme as a clue to the killer.'),
 (17163, 'Steve goes to Nice to find who runs a ring blackmailing Americans by threatening their relatives abroad.'),
 (17164, 'Steve goes to Vienna to investigate a shooting that blames American soldiers for an attack on a mine across the Hungarian border.'),
 (17165, 'Steve investigates sabotage on a road project in Turkey paid for by the United States.'),
 (17167, 'On a streetcar in Trieste, Steve meets a contact who knows where a report on foreign knowledge of American atomic secrets is hidden.'),
 (17168, 'Steve goes to New Guinea to make a notorious smuggler reveal who and where the "Mr. Big" of a gun-smuggling operation is.'),
 (17169, 'Steve goes to London to uncover a false passport racket, with a seven-year-old newspaper as his only clue.'),
 (17170, 'Steve sets out to stop robbers intercepting American supplies bound for allies in the Pacific.'),
 (17171, 'Steve follows a clue to Mexico on the trail of a dangerous international killer.'),
 (17172, 'In Greece, Steve follows forged documents to find a kidnapped American scientist.'),
 (17173, 'Steve goes to the Belgian Congo to settle a family quarrel that threatens American access to a mineral mine.'),
 (17174, 'In Tokyo, Steve investigates the kidnapping of a scientist by people posing as American government agents.'),
 (17175, 'Steve sets out to break a Mediterranean black market built on jewel thefts.'),
 (17176, 'Steve goes to Germany to find a displaced person who may be able to identify a Nazi war criminal.'),
 (17177, 'Steve hunts for a phantom ship smuggling supplies to guerrillas in the Philippines.'),
 (17178, 'Steve poses as a captured courier in Norway and finds the real contact already murdered.'),
 (17179, 'Steve goes to Portugal to find a young woman who arranged to be deported after entering the United States illegally.'),
 (17180, 'Steve goes to Venezuela to rescue an American agent investigating a revolutionary group.'),
 (17181, 'Steve becomes tutor to a French boy whose father suspects he is being used to smuggle secrets.'),
 (17182, 'Steve goes to Tibet to rescue an American pilot tied to a supply mission for the Chinese Nationalists.'),
 (17183, 'In London, Steve looks for a suspected traitor inside a refugee organization that is sending people back.'),
 (17184, 'Steve goes to New Guinea to find a dock worker suspected of sabotaging a jointly run strategic base.'),
 (17185, 'Steve follows a trail of missing strategic materials to Italy.'),
 (17186, 'Sent to Cairo to clear the American name, Steve uncovers a plot that could wreck international talks.'),
 (17187, 'Steve races from Oslo to Hamburg to recover stolen top-secret blueprints.'),
 (17188, 'In Havana, Steve hunts an international assassin whose latest victim was an American agent with clues to his whereabouts.'),
 (17191, 'Steve goes to Syria to catch an American traitor and Communist propagandist.'),
 (17192, 'Steve goes to Montreal to look into the supposed death of a racketeer and the disappearance of a plastic surgeon.');

do $$ begin
  if exists (select 1 from _sy y left join crv.episode e on e.episode_id = y.episode_id and e.show_id = 54 and e.is_active where e.episode_id is null) then
    raise exception 'V0082: episode ids do not match';
  end if;
end $$;

update crv.episode e set synopsis = y.synopsis
  from _sy y where e.episode_id = y.episode_id and e.show_id = 54 and coalesce(btrim(e.synopsis), '') = '';

update crv.episode e set title = t.title
  from (values (17038, 'White Jade'), (17080, 'Recover a Hospital Chart'), (17082, 'Atomic Fission Formula'), (17109, 'Nazi Fugitive: Captain Shiller'), (17193, 'Picking Up a Bomb')) as t(id, title)
 where e.episode_id = t.id and e.show_id = 54 and coalesce(btrim(e.title), '') = '';

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', y.episode_id::text, 'synopsis', 'probable'
  from _sy y, crv.reference_source r
 where r.title = 'The Great Detectives of Old Time Radio: Dangerous Assignment' and r.is_active
   and not exists (select 1 from crv.citation x where x.source_id = r.source_id and x.table_name = 'episode' and x.record_id = y.episode_id::text and x.column_name = 'synopsis' and x.is_active);
insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', t.id::text, 'title', 'probable'
  from (values (17038), (17080), (17082), (17109), (17193)) as t(id), crv.reference_source r
 where r.title = 'The Great Detectives of Old Time Radio: Dangerous Assignment' and r.is_active
   and not exists (select 1 from crv.citation x where x.source_id = r.source_id and x.table_name = 'episode' and x.record_id = t.id::text and x.column_name = 'title' and x.is_active);

do $$ begin
  if (select count(*) from crv.episode where show_id = 54 and is_active and coalesce(btrim(synopsis), '') <> '') < 99 then
    raise exception 'V0082: synopses incomplete';
  end if;
end $$;

select crv.queue_rebuild('show', 'dangerous-assignment', 'synopses (V0082)');

commit;
