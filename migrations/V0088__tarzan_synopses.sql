-- V0088: Tarzan synopses (Walter, 2026-12-20: "proceed" with the episode logs)
--
-- 84 synopses, in our own words, from the RadioGOLDINdex notes on oldtimeradiodownloads.com:
--   * Tarzan of the Apes (1932-34): matched by title (the site's dates run a day off this log and its chapter
--     numbers differ); most early chapters have no note.
--   * Tarzan and the Diamond of Asher: the site's chapter n is this log's #(286+n); the site dates it 1935, this
--     log May-June 1934.
--   * Tarzan and the Fires of Tohr: chapter n is #(325+n); only five chapters have more than a cast note.
--   * Tarzan, Lord of the Jungle (1951-53): matched by air date; many notes are only the show's opening.
-- Left out: #385 Jungle Heat (its note names Congo Magic, #384, so it may belong to that episode).
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, 'oldtimeradiodownloads.com: Tarzan (RadioGOLDINdex notes)', 'https://www.oldtimeradiodownloads.com/adventure/tarzan-tarzan-lord-of-the-jungle', date '2026-12-20'
 where not exists (select 1 from crv.reference_source r where r.title = 'oldtimeradiodownloads.com: Tarzan (RadioGOLDINdex notes)' and r.is_active);

drop table if exists _sy;
create temp table _sy (episode_id bigint, synopsis text) on commit drop;
insert into _sy values
 (17250, 'Twenty years have passed and Tarzan is grown; he battles Histah the snake to save the cub of Sabor the lioness.'),
 (17251, 'Captain Tracy faces a mutiny off the African coast, and Tarzan, fighting Histah the snake again, is saved by his friend Tantor the elephant.'),
 (17252, 'Tarzan kills Numa the lion as it is about to attack Captain Tracy, and speaks to another human being for the first time, while the mutineer Yount makes plans of his own.'),
 (17253, 'The mutineers demand the treasure map, but Jane Porter has thrown it out of a porthole in a poison bottle; Tarzan watches them come ashore and fights to rescue the captain.'),
 (17255, 'Watching the strangers from the ship, Tarzan fights a mutineer and is knifed in the shoulder.'),
 (17280, 'The savages throw Jane into a pit, and Tarzan calls Tantor the elephant to help free her, while D''Arnot, Professor Porter and Philander plan an escape from the cannibals'' village.'),
 (17281, 'The escape from the cannibals'' village fails, and D''Arnot and the others are tied to stakes.'),
 (17283, 'Jane persuades Tarzan to search for her father, and a dynamite blast set off by D''Arnot''s men convinces the cannibals that their prisoners can work magic.'),
 (17285, 'D''Arnot and his friends impress the cannibals with a rocket, Tarzan asks the great apes to watch over Jane, and Professor Porter drinks the poison.'),
 (17286, 'D''Arnot and the professor call the witch doctor''s bluff and ask for a second cup of poison.'),
 (17287, 'Jane kills Histah the snake with a revolver, and there is peace in the jungle.'),
 (17533, 'Tarzan, as Lord Greystoke, decides to join the Gregory expedition in search of the missing scientist Brian Gregory.'),
 (17534, 'Wolfe, the expedition''s hired guide, is secretly in the pay of the evil Atan Thome and plans to steal the map of Asher.'),
 (17535, 'The expedition sets off aboard a river steamer.'),
 (17536, 'On its first night in the jungle, the Gregory expedition is threatened by a wild native with a spear.'),
 (17537, 'Wolfe takes a shot at Tarzan in the jungle.'),
 (17538, 'Numa the lion attacks the beautiful Magra, a mysterious Eurasian woman traveling with the expedition.'),
 (17539, 'An elephant stampede.'),
 (17540, 'Wolfe enlists Magra''s help to double-cross Atan Thome.'),
 (17541, 'A native ceremony causes trouble for the safari, and a crocodile attacks Larson.'),
 (17542, 'Magra foils Wolfe''s plan to poison Mr. Gregory.'),
 (17543, 'Wolfe decides to whip Mbole, the witch doctor he blames for poisoning him.'),
 (17544, 'Usha the wind warns Tarzan that a great storm is coming, as the safari rests on a river in the Belgian Congo.'),
 (17545, 'During the storm the porters desert with the supplies, Larson vanishes with them, and the great apes attack.'),
 (17546, 'Larson comes back from the jungle just before the natives attack.'),
 (17547, 'Tarzan and his friends are captured, Mr. Gregory is killed, and Atan Thome gets the map back from the treacherous Wolfe.'),
 (17548, 'Atan Thome joins Tarzan''s expedition, but Helen Gregory has disappeared.'),
 (17549, 'Tarzan leaves to search for Helen, and the safari finds a hidden causeway with Egyptian-style writing on the wall, and a message in English.'),
 (17550, 'Under Tarzan''s leadership, the safari, with Atan Thome now part of it, nears the end of the causeway toward the forbidden city of Asher.'),
 (17551, 'Wolfe shoots Atan Thome.'),
 (17552, 'A glowing death''s head appears in the jungle and comes toward Magra.'),
 (17553, 'A cave high on a cliff is guarded by a tyrannosaurus, and the dinosaur attacks.'),
 (17554, 'Tarzan conquers the prehistoric beast, and a pterodactyl is sighted.'),
 (17555, 'A winged snake attacks the chief who is leading Tarzan and his friends to Asher and the Father of Diamonds.'),
 (17556, 'The wonders of the city of Asher.'),
 (17557, 'Atan Thome and Wolfe slip out to steal the Father of Diamonds and are attacked by one of its guardians, a giant talking gorilla.'),
 (17558, 'Atan Thome makes a deal with the evil Queen Tira, and Magra is kidnapped.'),
 (17559, 'Wolfe is killed by the talking gorilla while trying to steal the great diamond, and Magra finds Helen.'),
 (17560, 'Atan Thome and Larson see the glowing death mask coming as they try to take the Father of Diamonds.'),
 (17561, 'Tarzan agrees to get the diamond for Queen Tira in return for the expedition''s freedom, and is attacked by two giant talking white apes.'),
 (17562, 'Queen Tira deceives Tarzan and traps him in a room filling with scalding steam.'),
 (17563, 'Tarzan rejoins Helen and Magra, shortly before an attack on the city.'),
 (17564, 'Larson is killed with a sword, and Tarzan escapes from a dungeon only to face a saber-toothed tiger.'),
 (17565, 'Tarzan is captured and forced to fight the king of the giant talking gorillas.'),
 (17566, 'Magra and Helen are attacked by a swarm of flying pterodactyls.'),
 (17567, 'Magra and Helen are to be sacrificed at dawn, and a giant cobra attacks.'),
 (17568, 'The Father of Diamonds is taken from Queen Tira, but her guard attacks.'),
 (17569, 'The whole population of Asher attacks.'),
 (17570, 'In the last chapter, Magra is shot by Atan Thome and dies in Tarzan''s arms after confessing her love for him.'),
 (17577, 'Captured by a band of half-human giants on an uncharted stream in central Africa, Tarzan and his companions escape down the river in a dugout canoe.'),
 (17581, 'Carried through a mountain on an underground river, Tarzan and his friends are captured by yellow giants and taken on elephants to the city of Tohr, before its queen, Ahtea.'),
 (17583, 'Brought before Ahtea, the white queen of the giants, Tarzan is challenged to a fight to the death by the chief of her outer guard, and kills him.'),
 (17589, 'Having escaped their dungeon and crossed the pit of the fires of Tohr, Tarzan and his companions rescue D''Arnot and Ukar from guards about to throw them into the chasm.'),
 (17595, 'D''Arnot and Ukar have escaped from Tohr, and Jeanette agrees to find the key to the queen''s treasure cave for Wong-Tai.'),
 (17624, 'A letter arrives for Tarzan in the village of Punya, saying that three lives are at stake.'),
 (17625, 'The younger men of the Unga tribe are in revolt against their chief, and violence is coming.'),
 (17626, 'Tarzan readies his small boat to sail around the cape, and runs into pirates.'),
 (17628, 'The native boy Torgo has been gone two days, and Tarzan won''t rest until he finds him or learns his fate.'),
 (17631, 'Trouble at the headquarters of a military transport command on a plateau between Dakar and Suez.'),
 (17632, 'A stranger comes to the Poona tribe in the middle of the long rainy season.'),
 (17633, 'Tarzan tries to stop the sale of a blue-eyed child as a bride, and brings Arab vengeance down on himself.'),
 (17634, 'Tarzan is held captive by a potentate with thousands of fanatical followers, torturers, and a pack of panthers trained to hunt men.'),
 (17635, 'A safari sets out from Khartoum, where the Blue and White Nile meet, in search of gold in the Sudan.'),
 (17637, 'A man in a Nairobi café dreams of climbing the snow-capped Ruwenzori range on the equator.'),
 (17638, 'Back in the jungle for good and wary of strangers, Tarzan senses the approach of white men.'),
 (17640, 'Tarzan''s friend Captain Lawrence brings him a mystery that leads to the curse of the Pharaohs.'),
 (17648, 'In the city of El Habi, center of a continent''s narcotics trade, a savage band tries to control a nation with drugs.'),
 (17649, 'Jerry McQueen comes from the streets of New York to the jungle, where the odds are different.'),
 (17650, 'A hurricane brings down an airliner in the jungle, but Tarzan and Captain Lawrence suspect the weather wasn''t entirely to blame.'),
 (17651, 'Lord Carisbrook''s young heir disappears at the same time as the trading account set up for him in London.'),
 (17652, 'The Karmiki, bravest of the jungle peoples, are suddenly enslaved by fear, and Tarzan sets out to learn why.'),
 (17653, 'On the road to Timbuktu, Tarzan must cross a tiny kingdom ruled by a jealous, cultured potentate who keeps a court as lavish as ancient Rome''s.'),
 (17654, 'An island that sank into the sea years ago rises again, and gentle hands save Tarzan from drowning.'),
 (17655, 'A garrison is marooned in a jungle fort, with an army sick from the sun, a stampede and a vengeful mob, and Tarzan must get a message through.'),
 (17656, 'Tarzan saves a young French girl from a lion pit, and goes to the inn to find out why she ran away.'),
 (17658, 'Devil dancers whirl in the village of the Bayuko, and a frightened prisoner breaks away and runs for the beach.'),
 (17659, 'A young man who has made his fortune in the jungle comes to town to celebrate before leaving Africa, and is murdered that night; Tarzan sets out to find the killer.'),
 (17660, 'A Christmas story of the struggle between a missionary and the high priest of the moon god in a village of the Karmiki.'),
 (17664, 'Refused permission to visit the elephants'' graveyard, a British ivory thief and his nephew trick Tarzan into taking them there.'),
 (17665, 'A judge and his family are murdered in Johannesburg, and the killer is at large.'),
 (17667, 'A stone-broke couple and their young son come to Africa for a job on a rubber plantation.'),
 (17668, 'A demon with eight legs and four great eyes is terrorizing a village, and Tarzan is in for the surprise of his life.'),
 (17669, 'The village of Bohua lives in fear every night, and Tarzan sets out to find what is stalking it.'),
 (17677, 'Slave raiders have carried off a tribe''s people by sea to Casablanca, and Tarzan agrees to stop the slave ship.');

do $$ begin
  if exists (select 1 from _sy y left join crv.episode e on e.episode_id = y.episode_id and e.show_id = 120 and e.is_active where e.episode_id is null) then
    raise exception 'V0088: episode ids do not match';
  end if;
end $$;

update crv.episode e set synopsis = y.synopsis
  from _sy y where e.episode_id = y.episode_id and e.show_id = 120 and coalesce(btrim(e.synopsis), '') = '';

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', y.episode_id::text, 'synopsis', 'probable'
  from _sy y, crv.reference_source r
 where r.title = 'oldtimeradiodownloads.com: Tarzan (RadioGOLDINdex notes)' and r.is_active
   and not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode' and c.record_id = y.episode_id::text and c.column_name = 'synopsis' and c.is_active);

do $$ begin
  if (select count(*) from crv.episode where show_id = 120 and is_active and coalesce(btrim(synopsis), '') <> '') < 84 then
    raise exception 'V0088: synopses incomplete';
  end if;
end $$;

select crv.queue_rebuild('show', 'tarzan', 'synopses (V0088)');

commit;
