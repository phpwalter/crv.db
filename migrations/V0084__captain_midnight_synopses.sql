-- V0084: Captain Midnight synopses (Walter, 2026-12-20: "proceed")
--
-- 112 synopses for the surviving chapters, in our own words, from the RadioGOLDINdex notes shown on
-- oldtimeradiodownloads.com (one page per recording), matched by air date. Teaser questions are left out.
-- Notes on matching:
--   * 1940-03-18 / 03-20: the site lists two chapters on March 18; the "42 hours left" chapter is our #255
--     (March 20). Its extra page "Chuck Gets Disturbing News" (dated March 20, 30 hours left) is not used.
--   * 1943-10-19 The Philippines Fight On: the site dates it October 9, 1943.
--   * 1949-01-08 Cave Men Attack: the site files the cavemen story as "The Return of Ivan Shark", December 8, 1948;
--     1949-01-10 The Return of Ivan Shark gets the site's January 10 note (the rafts and the sea monster).
--   * 1949-09-27 The Flying Ruby: the site has no date.
--   * No note for: February 6 and 24, March 28, May 12, 1939; #177 (October 31, 1939); #232 (January 26, 1940);
--     November 20, 1942; December 3, 1943; November 1, 1944 (the site repeats the April 20 note); February 11, 1947.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, 'oldtimeradiodownloads.com: Captain Midnight (RadioGOLDINdex notes)', 'https://www.oldtimeradiodownloads.com/adventure/captain-midnight', date '2026-12-20'
 where not exists (select 1 from crv.reference_source r where r.title = 'oldtimeradiodownloads.com: Captain Midnight (RadioGOLDINdex notes)' and r.is_active);

drop table if exists _sy;
create temp table _sy (d date, synopsis text) on commit drop;
insert into _sy values
 (date '1939-04-21', 'Captain Midnight and Steve set off in a new plane to set up a hidden airfield.'),
 (date '1939-10-17', 'Juan Perada tells Captain Midnight how Ivan Shark has betrayed him.'),
 (date '1939-10-18', 'Captain Midnight and Chuck rescue a hunted man who turns out to be Juan Perada, tortured to give up the hiding place of his treasure, and Shark''s pilot Von Grippe attacks.'),
 (date '1939-10-19', 'Men with rifles surround the cabin while Captain Midnight''s plane sits stuck in the mud of a dry lake bed.'),
 (date '1939-10-20', 'With his plane mired in the lake bed and his friends nowhere to be found, Captain Midnight seems to be at Ivan Shark''s mercy.'),
 (date '1939-10-23', 'Captain Midnight and Chuck reach the bombed, deserted cabin and hear a strange cry on the wind.'),
 (date '1939-10-24', 'Ma, Patsy, Slim and Pinky got out of the cabin before it was bombed and are hiding in a cave.'),
 (date '1939-10-25', 'Zollinger, the supposedly injured pilot, escapes with a vital secret, and Patsy signals with the hoot of an owl.'),
 (date '1939-10-26', 'Captain Midnight''s friends get away, and the silent pilot Zollinger deliberately gives Ivan Shark false information.'),
 (date '1939-10-27', 'Captain Midnight and Chuck rejoin Señor Perada and his men, and one of Shark''s planes attacks.'),
 (date '1939-10-30', 'As Perada''s men try to haul the plane out of the mud, a black plane dives on them, and Von Grippe reports their position to Shark.'),
 (date '1939-11-06', 'Zollinger lies to Ivan Shark again, and Perada''s daughter Dolores is being tricked into revealing where the treasure is.'),
 (date '1939-11-08', 'Captain Midnight and Chuck land at Shark''s headquarters for fuel, meet his servant Fang and only just escape Shark''s planes.'),
 (date '1939-11-09', 'Dolores discovers Shark''s treachery and tries to kill him.'),
 (date '1939-11-10', 'Dolores tricks Shark and escapes, while Patsy and Chuck explore the cave she came out of.'),
 (date '1939-11-13', 'Patsy, Chuck and Pebbles go deeper into a cave from which no one returns, and Shark finds the secret panel Dolores used.'),
 (date '1939-11-14', 'Shark is closing in on Dolores, and Chuck is swept toward a waterfall in the underground cavern.'),
 (date '1939-11-15', 'Chuck is saved, Dolores is recaptured, and Shark finds a map to the Perada treasure.'),
 (date '1939-11-16', 'Captain Midnight, Chuck and Señor Perada land secretly near the hacienda to rescue Dolores.'),
 (date '1939-11-17', 'Shark knows where the treasure is hidden, and Captain Midnight is blocked in an underground passage.'),
 (date '1939-11-20', 'Zollinger is caught in the secret passage and may have good news for Captain Midnight.'),
 (date '1939-11-21', 'Shark learns that Captain Midnight is coming toward him through the secret passage.'),
 (date '1939-11-22', 'Captain Midnight uses ventriloquism to fool Shark, who lies in ambush at the end of the passage.'),
 (date '1939-11-23', 'With Zollinger''s help, Captain Midnight slips out of Shark''s trap.'),
 (date '1939-11-24', 'Fang and Shark attack Captain Midnight and Perada from two sides, while Gardo takes on Chuck and Dolores in a dogfight.'),
 (date '1939-11-27', 'Gardo shoots Chuck down, and his plane falls toward an Aztec temple.'),
 (date '1939-11-28', 'Chuck makes a spectacular emergency landing, with Dolores unconscious in the back seat.'),
 (date '1939-11-29', 'Shark, furious at Captain Midnight''s escape, quarrels with his daughter Fury; the Perada treasure lies somewhere in the temple sheltering Chuck.'),
 (date '1939-11-30', 'Zollinger and Gardo both plead innocent before Shark, and Chuck gets ready to take off from the temple.'),
 (date '1939-12-01', 'Chuck prepares a dangerous take-off from the temple square, while Shark herds cattle with airplanes.'),
 (date '1939-12-04', 'Chuck makes the difficult take-off from the temple, and Shark creeps up with plans of his own.'),
 (date '1939-12-05', 'Captain Midnight and Perada land quietly and learn of Shark''s planned cattle drive.'),
 (date '1939-12-06', 'A clash with Von Grippe in the dark; Pinky and Slim are missing, and a mysterious plane lands at two in the morning.'),
 (date '1939-12-07', 'With Captain Midnight missing, Chuck and Patsy try to stop the cattle drive on their own.'),
 (date '1939-12-08', 'Captain Midnight tries to turn the stampeding herd, and Chuck''s plane runs out of fuel.'),
 (date '1939-12-11', 'Chuck crash-lands in the path of the stampede and fights his way out with his machine gun.'),
 (date '1939-12-12', 'The herd is saved, and Shark blames Gardo.'),
 (date '1939-12-13', 'Shark discovers the secret of the Aztec temple and sets a trap for Captain Midnight in its water chamber.'),
 (date '1939-12-14', 'Chuck takes off as Shark''s men close in, and Captain Midnight plans to burn his own plane.'),
 (date '1939-12-15', 'Chuck is caught in a dogfight with Shark and shot down.'),
 (date '1939-12-18', 'Chuck parachutes to safety, and Gardo, trying to cut his parachute, is shot down himself.'),
 (date '1939-12-19', 'Plans to escape by raft, and mysterious footprints in the temple.'),
 (date '1939-12-20', 'Captain Midnight and Ivan Shark meet face to face, while Lutro and Von Grippe lurk in the temple''s dungeon.'),
 (date '1939-12-21', 'Shark springs a trap meant to drown Captain Midnight.'),
 (date '1939-12-22', 'The trap closes, but Shark doesn''t know that Lutro and Von Grippe are also in the temple.'),
 (date '1939-12-25', 'In the temple dungeon, Captain Midnight, Chuck and Shark face the rising water.'),
 (date '1939-12-26', 'The water reaches the ceiling, trapping all three, but Captain Midnight has a plan.'),
 (date '1939-12-27', 'The water in the dungeon goes down, and there are no bodies to be seen.'),
 (date '1939-12-28', 'Captain Midnight and Chuck are free, but where are Ivan Shark and Fury? At the fiesta, Chuck and Patsy hear a voice calling for help on the radio.'),
 (date '1939-12-29', 'Fang and Zollinger are captured as Captain Midnight leads the fight to take back Perada''s hacienda.'),
 (date '1940-01-01', 'Is Ivan Shark still alive, and what is the secret of Zollinger, the "mute" pilot?'),
 (date '1940-01-03', 'Shark is alive, and the treasure is gone.'),
 (date '1940-01-05', 'Shark''s secret plane takes off, but who is aboard?'),
 (date '1940-01-08', 'Shark has escaped, with Fury and Fang.'),
 (date '1940-01-10', 'A Mexican fiesta, and a faint SOS on the radio.'),
 (date '1940-01-12', 'Captain Midnight builds a radio direction finder to pick up the faint distress signals.'),
 (date '1940-01-15', 'The search for Major Steele begins.'),
 (date '1940-01-17', 'The wrecked plane is found, but how can the injured men be brought to safety?'),
 (date '1940-01-19', 'Bud Connelly''s fever climbs to 105.'),
 (date '1940-01-22', 'A prospector''s dynamite gives Chuck an idea for saving Bud Connelly.'),
 (date '1940-01-24', 'The plan: blast the trees with dynamite to clear a runway, so Chuck can fly Bud out.'),
 (date '1940-01-29', 'The last tree falls, and Chuck begins a dangerous take-off.'),
 (date '1940-01-31', 'Chuck gets Bud Connelly to safety, but how will he get back?'),
 (date '1940-02-02', 'Patsy''s brother Steve returns to the desert to rescue Captain Midnight and his friends, ending the Mexican adventure.'),
 (date '1940-02-05', 'Chuck Ramsey has disappeared.'),
 (date '1940-02-07', 'The search for the missing Chuck begins.'),
 (date '1940-02-09', 'Clues to Chuck''s disappearance, and a flashback that explains them.'),
 (date '1940-02-12', 'Chuck is under arrest.'),
 (date '1940-02-14', 'Chuck is captured by Ivan Shark.'),
 (date '1940-02-16', 'Shark carries Chuck off.'),
 (date '1940-02-19', 'Chuck''s movements are traced up to the moment he fell into Shark''s hands.'),
 (date '1940-02-21', 'Captain Midnight lands at the field where Shark held Chuck prisoner.'),
 (date '1940-02-23', 'Captain Midnight reaches Shark''s secret landing strip and finds it deserted; then a plane crashes.'),
 (date '1940-02-26', 'Shark plans to use Chuck as a weapon against Captain Midnight.'),
 (date '1940-02-28', 'Shark lands somewhere unknown, hoping to throw Captain Midnight off his trail.'),
 (date '1940-03-01', 'Shark''s plan becomes clear, and he sends Captain Midnight a telegram.'),
 (date '1940-03-04', 'Captain Midnight gets Shark''s telegram and decides to play for time.'),
 (date '1940-03-06', 'The midnight radio talks begin, and Captain Midnight, Shark and Chuck each have a plan.'),
 (date '1940-03-08', 'Captain Midnight and Ivan Shark face off by radio.'),
 (date '1940-03-11', 'Chuck has twelve hours to hide a message in the few words Shark will let him say to Captain Midnight on the air.'),
 (date '1940-03-13', 'Chuck gets his secret message out over the radio, but what does it mean?'),
 (date '1940-03-15', 'Chuck is to speak again, and Captain Midnight''s plan brings in a local radio announcer.'),
 (date '1940-03-18', 'Flying over Ridgeville at midnight, Captain Midnight refuses to answer Shark until he hears Chuck''s voice again.'),
 (date '1940-03-20', 'With 42 hours left, Captain Midnight races to the rescue.'),
 (date '1940-03-22', 'Chuck''s last secret message gets out, while a stand-in with Captain Midnight''s voice keeps Shark talking and the real Captain Midnight flies north.'),
 (date '1940-03-25', 'Shark has disappeared, and Patsy decodes Chuck''s full secret message.'),
 (date '1940-03-27', 'Shark''s hideout is found at last, but he has found Chuck''s message too.'),
 (date '1940-09-30', 'The first show on Mutual: how Captain Midnight got his name and how the Secret Squadron began.'),
 (date '1940-10-01', 'Captain Midnight takes command of the Secret Squadron, and Ivan Shark and Fang set out to destroy it.'),
 (date '1941-10-24', 'Chuck and Joyce are prisoners of the Tiger Tong of Hong Kong, henchmen of "The Barracuda".'),
 (date '1942-10-08', 'A Gestapo agent, Baron von Karp, spies on the Secret Squadron as it flies out to meet a Navy task force in mid-Atlantic.'),
 (date '1942-11-24', 'In Nazi-occupied France, Captain Midnight fights alongside the Resistance against "The Toad".'),
 (date '1942-12-30', 'With Baron von Karp on their trail in occupied France, Captain Midnight and Joyce set out in a small boat to meet the British Commandos in the Channel.'),
 (date '1943-02-16', 'Out of fuel, the Secret Squadron is trapped by the Nazis.'),
 (date '1943-02-22', 'In Yugoslavia, the Squadron battles the Nazi General von Lutz, machine guns against paratroopers.'),
 (date '1943-04-09', 'The Nazi Count Raddick demands the Squadron''s surrender, and Captain Midnight and his friends are to be executed at dawn.'),
 (date '1943-04-12', 'Condemned by the Nazis, Captain Midnight and his friends pin their hopes on secret agent 3F11.'),
 (date '1943-10-19', 'Over Mindanao, the Squadron dodges Japanese Zeroes and spots a wrecked Flying Fortress in the jungle.'),
 (date '1943-12-02', 'Japanese troops burn a mission in New Guinea, and Captain Midnight must find a way to signal the rescue plane.'),
 (date '1944-01-17', 'The Japanese bombers are down, and the Squadron must see fifty Flying Fortresses safely to the island.'),
 (date '1944-01-20', 'The Squadron''s dive bombers and Flying Fortresses fight a great air battle against Japanese suicide pilots.'),
 (date '1944-01-21', 'Captain Midnight and Ichabod Mudd are shot down and machine-gunned in the water.'),
 (date '1944-01-24', 'Captain Midnight and Ichabod are taken prisoner and brought before the Japanese admiral.'),
 (date '1944-04-20', 'In South America, Captain Midnight''s plane crashes, and Señor Schrecker plans to plant a bomb in it.'),
 (date '1946-08-14', 'In Mexico, Captain Midnight fights Ivan Shark for the formula of a germ weapon, and asks Fury to help capture her own father.'),
 (date '1947-03-12', 'Disguised as "Shelby", Captain Midnight plans a trip to a nameless island.'),
 (date '1947-04-07', 'Ivan Shark''s dead body is used as bait for the Squadron, and a "homeland of lost people" waits in the Antarctic.'),
 (date '1947-05-14', 'A plane is forced down in a Mexican jungle and its pilot murdered.'),
 (date '1948-03-26', 'Captain Midnight downs an enemy plane after a furious dogfight near Lake Toheba.'),
 (date '1949-01-08', 'The Captain and the Squadron are trapped in a tree, surrounded by cavemen and dinosaurs.'),
 (date '1949-01-10', 'The Squadron''s raft survives, a sea monster attacks Ivan Shark''s raft, and Joyce radios for help in code.'),
 (date '1949-09-27', 'A huge ruby and Chuck''s record-breaking model airplane are both stolen.');

do $$ begin
  if exists (select 1 from _sy y where (select count(*) from crv.episode e where e.show_id = 43 and e.is_active and e.released = y.d) <> 1) then
    raise exception 'V0084: a date does not match exactly one episode: %',
      (select string_agg(y.d::text, ', ') from _sy y where (select count(*) from crv.episode e where e.show_id = 43 and e.is_active and e.released = y.d) <> 1);
  end if;
end $$;

update crv.episode e set synopsis = y.synopsis
  from _sy y where e.show_id = 43 and e.is_active and e.released = y.d and coalesce(btrim(e.synopsis), '') = '';

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', e.episode_id::text, 'synopsis', 'probable'
  from _sy y join crv.episode e on e.show_id = 43 and e.is_active and e.released = y.d,
       crv.reference_source r
 where r.title = 'oldtimeradiodownloads.com: Captain Midnight (RadioGOLDINdex notes)' and r.is_active
   and not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode' and c.record_id = e.episode_id::text and c.column_name = 'synopsis' and c.is_active);

do $$ begin
  if (select count(*) from crv.episode where show_id = 43 and is_active and coalesce(btrim(synopsis), '') <> '') < 112 then
    raise exception 'V0084: synopses incomplete';
  end if;
end $$;

select crv.queue_rebuild('show', 'captain-midnight', 'synopses (V0084)');

commit;
