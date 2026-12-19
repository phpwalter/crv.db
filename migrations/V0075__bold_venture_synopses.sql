-- V0075: Bold Venture synopses (Walter, 2026-12-19: full logs, Adventure first; Topper done in V0073)
--
-- 42 of the 78 episodes get a synopsis, written in our own words and matched by TITLE (the sources number
-- the run differently). Sources, cited 'probable':
--   otrr   OTRR Series Helps, Bold Venture (opening-scene plots, from Walt Pattinson's log)
--   otrdl  oldtimeradiodownloads.com, Bold Venture (synopses, many cut short on the page)
--   rgi    RadioGOLDINdex notes as quoted on podcast pages (Boxcars711, Podbean, iVoox)
-- No synopsis found for #8, 10, 13, 14, 16, 18, 20, 21, 30, 31, 34, 36, 42, 44, 46, 53, 54, 58, 59, 61-68, 70-78.
-- Walter's own D:\OTR Logs\Bold Venture.txt (radiologs.com, 2001) has titles only.
--
-- For Walter's review (titles and numbers not changed here):
--   * #1/#2 order: OTRR, OTRCAT and Wikipedia put "Deadly Merchandise" (gun running) on March 26 and the Kuan Yin
--     statue on April 2; this log has them the other way round. Synopses follow the titles.
--   * #38 is titled "Bring Me the Body of Slate Shannon", but its plot (Alice Ramsey, "Voodoo Vendetta") and the
--     other sources attach that title to "Slate's Stolen Identity" (#69 here).
--   * #51 is titled "The Spectre of El Indio" with alternates "Joe Ralston's Robbery; Revenge Is Sweet"; Wikipedia
--     lists El Indio and Revenge Is Sweet as separate episodes. Synopsis follows the Joe Ralston story.
--   * OTRCAT titles #16 "Mystery of the Mary K", #18 "Twelve Year Old Promise", #53 "Revenge Is Sweet" and
--     #54 "Haven's Venezuelan Isle", which this log has as #57, #35, #51 and #52.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, v.t, v.u, date '2026-12-19' from (values
  ('OTRR Series Helps: Bold Venture', 'https://www.otrr.org/Series_Helps/Bold_Venture1.htm'),
  ('oldtimeradiodownloads.com: Bold Venture', 'https://www.oldtimeradiodownloads.com/thriller/bold-venture'),
  ('RadioGOLDINdex notes on podcast pages (Boxcars711, Podbean, iVoox): Bold Venture', null)
) as v(t, u)
 where not exists (select 1 from crv.reference_source r where r.title = v.t and r.is_active);

drop table if exists _bv;
create temp table _bv (num int, synopsis text, src text) on commit drop;
insert into _bv values
 (1, 'A frightened young woman, Mei Long, wonders why Sam Chou brought her to Havana, and whether Slate knows about the priceless statue from Shanghai.', 'otrr'),
 (2, 'Slate is back from a run he didn''t want to make when Mario demands to know what happened to the goods from Key West, and Shannon finds himself caught up with gun runners.', 'otrr'),
 (3, 'Shannon steps in when a man named Vic tries to take her papers from a frightened young woman, Delores Keyto, and ends up evening the odds between her and a pair of opium smugglers.', 'otrr+otrdl'),
 (4, 'A man named Bullock will pay anything to reach Key West but is killed first, and a tough named Johnny Rice sets out to see Shannon dead too.', 'otrr+otrdl'),
 (5, 'A treasure hunter named Witt tries to talk Shannon into joining him in a hunt for buried Spanish gold.', 'otrr'),
 (6, 'When Frankie Lane, partner in a comedy act at the hotel, is murdered after a night out with Slate, Shannon is framed for the killing, and Sailor wasn''t happy about the date to begin with.', 'otrr+otrdl'),
 (7, 'Sailor is hired to use her charms to help catch a spy on the island of San Tomas.', 'rgi'),
 (9, 'A printer named Sanchez is beaten, and Slate and Sailor uncover a ring forging American passports.', 'otrdl'),
 (11, 'Mr. Cameron asks Slate to free his daughter Cathy, held by a man named Norton aboard the gambling ship Blue Moon.', 'otrr+otrdl'),
 (12, 'Joe Bishop asks Slate to hold a package for him, and the jewel inside, the Tears of Siva, brings trouble to Shannon''s Place.', 'otrr'),
 (15, 'During a storm an old woman walks into the hotel and takes a shot at Slate.', 'otrr'),
 (17, 'Sailor is asking a guest what makes a man propose when a dead man turns up in the lobby; a poisoning at Shannon''s Place is followed by a private detective''s murder on the beach.', 'otrr+otrdl'),
 (19, 'Mrs. Reed hires Slate to find her husband, who is tied to a murder, and the poisoner who is also hunting Tommy Reed sets a trap for Slate and Sailor.', 'otrr+otrdl'),
 (22, 'Shannon and Sailor come upon the Golden Swan, a handsome ship with nobody aboard.', 'otrdl'),
 (23, 'Jenny Ward, an old flame of Slate''s, is leaving her wealthy husband, and she means for Shannon to kill him.', 'otrdl'),
 (24, 'A jockey who seems none too bright hands Slate the key to a locker at the bus station.', 'rgi'),
 (25, 'Slate and Sailor watch a boat crash into the sea wall and find its pilot, Phyllis Calvert, dead; the question is whether it was suicide or murder.', 'otrr'),
 (26, 'Slate reluctantly goes to a party aboard the yacht Huron in a rented tuxedo, never knowing that a safe combination is in his pocket.', 'otrr+otrdl'),
 (27, 'Max Raimie sends Shannon and Sailor to find his wife in the Yucatán, but she has already been murdered.', 'otrdl'),
 (28, 'Two card sharps come off a cruise ship with a detective close behind them, and Slate gets taken in.', 'otrdl'),
 (29, 'A wealthy guest, Mr. Anderson, disappears in Havana with $2,000 in his pocket.', 'rgi'),
 (32, 'A lonely elderly widow, Mrs. Baker, sees Slate''s picture in a lonely-hearts advertisement.', 'otrdl'),
 (33, 'Slate and Sailor rescue two castaways who turn out to be killers from the mutinous Marino Victory.', 'otrdl'),
 (35, 'Shannon inherits half an oil field from Matt Wallace, a friend he hasn''t seen in twelve years, and two hard men, Ray and Rhino, come looking for Wallace and beat up King.', 'otrr+otrdl'),
 (37, 'Jimmy Drew asks Slate to deliver a boat to Emilio Lopez at Batabanó, and a shipment of silk leads to two murders.', 'otrr+otrdl'),
 (38, 'Slate and Sailor drive Alice Ramsey and her husband out to their plantation, where she kills him.', 'otrr'),
 (39, 'A young blonde, Alice Markel, registers at the hotel, then collapses on the beach and is dead by the time Slate and Sailor reach her.', 'otrr+otrdl'),
 (40, 'John Brewer asks Shannon to bring back his son Paul, an escaped killer from Guantánamo, before he kills again.', 'otrr+otrdl'),
 (41, 'Old Carlos Ruiz sells his fishing boat and gives the money away in the street, sure that his brother Juan means to kill him.', 'otrr+otrdl'),
 (43, 'Charles Morrel blames four people for his wife''s death at sea six years ago, and invites them to their own deaths.', 'otrdl'),
 (45, 'Velma Bradford is found dazed on the beach, holding a blood-stained knife.', 'otrdl'),
 (47, 'Rhoda Gonzalez, a dying friend of Slate''s, hires the Bold Venture to take her back to the Isle of Pines for one last fling.', 'otrr+otrdl'),
 (48, 'Matt Jeffrey hires the Bold Venture for a fishing trip, refuses to talk to anyone, and is later found dead aboard.', 'otrr+otrdl'),
 (49, 'George Carson comes back to civilization from Sumatra, where he was swindled over land he believed held gold.', 'otrr+otrdl'),
 (50, 'Boxer Joe Ryan and his daughter Ruthie take rooms at Shannon''s Place, and a man walks in and shoots Joe.', 'otrr'),
 (51, 'Sailor distrusts Joe Ralston, a new guest Slate likes, and she is right: after a pleasant night he pulls a gun and robs the hotel safe.', 'otrr+otrdl'),
 (52, 'Gene Moore comes to Shannon''s Place looking for his wife Claudia, who had been staying at the hotel, while a man named Haven secretly reports to Milo about a captive on his Venezuelan island.', 'otrr+otrdl'),
 (55, 'Slate''s friend Rudy Keijon was found dead in New Orleans five years ago, on a night he was out with Slate; now Rudy turns out to be alive, and Bob Yancy arrives to arrest Slate for murder.', 'otrr+otrdl'),
 (56, 'Sailor''s gun disappears just before Freddie Nye arrives, claiming to be her husband.', 'otrr'),
 (57, 'On the way back from Key West, Slate and Sailor find the Mary K drifting with four machine-gunned men aboard.', 'otrr+otrdl'),
 (60, 'Señor Rufio takes a room at Shannon''s Place, saying he has come to atone for his sins, and before long he is found dead.', 'otrdl'),
 (69, 'A southerner, Mr. Brennen, offers Slate $300 to pick up a man from a freighter; Slate takes the job over Sailor''s objections.', 'otrr+otrdl');

update crv.episode e set synopsis = b.synopsis
  from _bv b join crv.show s on s.slug = 'bold-venture'
 where e.show_id = s.show_id and e.episode_number = b.num and e.is_active
   and (e.synopsis is null or btrim(e.synopsis) = '');

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', e.episode_id::text, 'synopsis', 'probable'
  from _bv b
  join crv.show s on s.slug = 'bold-venture'
  join crv.episode e on e.show_id = s.show_id and e.episode_number = b.num and e.is_active
  join crv.reference_source r on r.is_active and r.title = any (array[
        case when b.src like '%otrr%' then 'OTRR Series Helps: Bold Venture' end,
        case when b.src like '%otrdl%' then 'oldtimeradiodownloads.com: Bold Venture' end,
        case when b.src like '%rgi%' then 'RadioGOLDINdex notes on podcast pages (Boxcars711, Podbean, iVoox): Bold Venture' end])
 where not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode'
                     and c.record_id = e.episode_id::text and c.column_name = 'synopsis' and c.is_active);

do $$ begin
  if (select count(*) from crv.episode e join crv.show s using (show_id)
       where s.slug = 'bold-venture' and e.is_active and coalesce(btrim(e.synopsis), '') <> '') < 42 then
    raise exception 'V0075: Bold Venture synopses not all set';
  end if;
end $$;

select crv.queue_rebuild('show', 'bold-venture', 'synopses (V0075)');

commit;
