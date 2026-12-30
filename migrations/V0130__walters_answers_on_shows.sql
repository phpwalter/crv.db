-- V0130: Walter's answers to the questions on the 273 published shows (show-questions.csv, 2026-12-28)
--
-- 135 dates, episode counts and summaries, each where Walter chose between sources; cited in crv.citation.
-- Corrected: Afloat with Henry Morgan (Australian pirate serial, not the comedian), Nero Wolfe (the 1950-51 series only),
--   I Fly Anything (the pilot is Dockery Crane), Big Jon and Sparkie (title), Space Force (BBC Radio 2), Donn Reid -> Donn Reed.
-- Alien Worlds: dates set; it stays Australian, as Walter answered.
-- Command Performance, 423 episodes, is Walter's own figure: no source found gives it, so it has no citation.
-- Not loaded: The Goon Show ("no" to 238, no other number given) and The Mel Blanc Show (424 was written, the sources say 42 or 43).
-- Safe to run again until V0131 changes one of these values; after that it stops and changes nothing.
-- Already on the live database, applied there as V0111 before other files in main took that number.
-- The notes it stores still say V0111, to match the live rows.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table _v (slug text, col text, old_date date, old_prec text, val text, prec text) on commit drop;
insert into _v values
('2000-plus', 'episodes_produced', null, null, '88', null),
('a-case-for-dr-morelle', 'first_aired', '1957-01-01', 'year', '1957-04-23', 'day'),
('a-case-for-dr-morelle', 'last_aired', '1957-01-01', 'year', '1957-07-16', 'day'),
('a-case-for-dr-morelle', 'episodes_produced', null, null, '13', null),
('absolute-power', 'last_aired', '2004-01-01', 'year', '2004-02-26', 'day'),
('adventures-by-morse', 'first_aired', '1944-01-01', 'year', '1944-01-08', 'day'),
('adventures-by-morse', 'last_aired', '1944-01-01', 'year', '1944-12-30', 'day'),
('adventures-of-frank-race', 'first_aired', '1949-01-01', 'year', '1949-03-01', 'month'),
('adventures-of-frank-race', 'last_aired', '1950-01-01', 'year', '1950-02-19', 'day'),
('afloat-with-henry-morgan', 'first_aired', null, null, '1932-01-01', 'year'),
('afloat-with-henry-morgan', 'episodes_produced', null, null, '52', null),
('air-adventures-of-jimmy-allen', 'last_aired', '1937-01-01', 'year', '1947-01-01', 'year'),
('alien-worlds', 'first_aired', '1979-01-01', 'year', '1979-01-07', 'day'),
('alien-worlds', 'last_aired', null, null, '1979-09-30', 'day'),
('alka-seltzer-time', 'first_aired', '1952-01-01', 'year', '1951-01-01', 'year'),
('alka-seltzer-time', 'last_aired', '1953-01-01', 'year', '1954-01-01', 'year'),
('all-star-western-theatre', 'last_aired', '1948-01-01', 'year', '1949-01-28', 'day'),
('andrews-sisters-show', 'last_aired', '1946-01-01', 'year', '1946-03-27', 'day'),
('archie-andrews', 'last_aired', '1953-01-01', 'year', '1953-09-05', 'day'),
('avenger', 'first_aired', null, null, '1945-01-01', 'year'),
('avenger', 'last_aired', null, null, '1946-04-18', 'day'),
('beyond-tomorrow', 'first_aired', null, null, '1950-04-05', 'day'),
('beyond-tomorrow', 'last_aired', null, null, '1950-04-13', 'day'),
('beyond-tomorrow', 'episodes_produced', null, null, '3', null),
('bickersons', 'first_aired', '1946-12-15', 'day', '1946-09-08', 'day'),
('big-story', 'last_aired', '1955-03-16', 'day', '1955-03-23', 'day'),
('black-museum', 'last_aired', '1953-06-28', 'day', '1952-12-30', 'day'),
('black-museum', 'episodes_produced', null, null, '52', null),
('blackstone-the-magic-detective', 'first_aired', '1948-01-01', 'year', '1948-10-03', 'day'),
('blackstone-the-magic-detective', 'last_aired', '1950-01-01', 'year', '1950-03-26', 'day'),
('boris-karloffs-treasure-chest', 'first_aired', '1949-01-01', 'year', '1950-09-17', 'day'),
('breakfast-in-hollywood', 'first_aired', '1941-01-01', 'year', '1941-01-13', 'day'),
('breakfast-in-hollywood', 'last_aired', '1949-01-01', 'year', '1950-01-13', 'day'),
('campbell-playhouse', 'episodes_produced', null, null, '56', null),
('candy-matson', 'episodes_produced', null, null, '92', null),
('cavalcade-of-america', 'episodes_produced', null, null, '781', null),
('chickenman', 'last_aired', null, null, '1969-01-01', 'year'),
('columbia', 'episodes_produced', null, null, '379', null),
('command-performance', 'last_aired', '1949-01-01', 'year', '1949-12-20', 'day'),
('command-performance', 'episodes_produced', null, null, '423', null),
('creaking-door', 'first_aired', null, null, '1964-01-01', 'year'),
('creaking-door', 'last_aired', null, null, '1965-01-01', 'year'),
('crime-and-peter-chambers', 'first_aired', '1954-01-01', 'year', '1954-04-06', 'day'),
('crime-and-peter-chambers', 'last_aired', '1954-01-01', 'year', '1954-09-07', 'day'),
('crime-and-peter-chambers', 'episodes_produced', null, null, '23', null),
('danger-dr-danfield', 'last_aired', '1947-01-01', 'year', '1947-04-13', 'day'),
('dangerous-assignment', 'last_aired', '1953-07-08', 'day', '1953-07-01', 'day'),
('diary-of-fate', 'first_aired', '1947-01-01', 'year', '1947-09-06', 'day'),
('diary-of-fate', 'last_aired', '1948-01-01', 'year', '1948-05-29', 'day'),
('doc-savage', 'episodes_produced', null, null, '91', null),
('doctor-sixgun', 'first_aired', '1954-07-01', 'day', '1954-09-02', 'day'),
('dr-kildare', 'episodes_produced', null, null, '80', null),
('dragnet', 'episodes_produced', null, null, '381', null),
('earthsearch', 'last_aired', '1982-01-01', 'year', '1982-06-27', 'day'),
('earthsearch', 'episodes_produced', null, null, '20', null),
('escape', 'episodes_produced', null, null, '236', null),
('family-doctor', 'first_aired', null, null, '1932-01-01', 'year'),
('family-doctor', 'last_aired', null, null, '1932-01-01', 'year'),
('family-doctor', 'episodes_produced', null, null, '39', null),
('fear-on-four', 'episodes_produced', null, null, '48', null),
('first-nighter', 'last_aired', '1953-09-27', 'day', '1953-09-08', 'day'),
('flash-gordon', 'first_aired', '1935-01-01', 'year', '1935-04-27', 'day'),
('flash-gordon', 'last_aired', '1935-01-01', 'year', '1936-02-06', 'day'),
('ford-theatre', 'episodes_produced', null, null, '78', null),
('four-star-playhouse', 'first_aired', '1949-01-01', 'year', '1949-07-03', 'day'),
('four-star-playhouse', 'last_aired', '1949-01-01', 'year', '1949-09-18', 'day'),
('free-company', 'first_aired', '1941-01-01', 'year', '1941-02-23', 'day'),
('free-company', 'last_aired', '1941-01-01', 'year', '1941-05-11', 'day'),
('free-company', 'episodes_produced', null, null, '12', null),
('frontier-gentleman', 'episodes_produced', null, null, '43', null),
('gang-busters', 'episodes_produced', null, null, '1022', null),
('gunsmoke', 'episodes_produced', null, null, '483', null),
('haunting-hour', 'first_aired', null, null, '1945-01-01', 'year'),
('hermits-cave', 'first_aired', null, null, '1936-09-13', 'day'),
('hermits-cave', 'last_aired', null, null, '1947-01-01', 'year'),
('hitchhikers-guide-to-the-galaxy', 'last_aired', '2005-01-01', 'year', '2018-04-12', 'day'),
('im-sorry-ill-read-that-again', 'episodes_produced', null, null, '104', null),
('imagination-theatre', 'last_aired', null, null, '2017-03-01', 'month'),
('inner-sanctum', 'episodes_produced', null, null, '536', null),
('its-a-crime-mr-collins', 'first_aired', '1956-01-01', 'year', '1956-08-09', 'day'),
('jimmy-durante-show', 'first_aired', '1943-01-01', 'year', '1943-03-25', 'day'),
('johnny-dollar', 'first_aired', '1949-02-18', 'day', '1949-02-11', 'day'),
('kay-kysers-kollege-of-musical-knowledge', 'first_aired', '1938-01-01', 'year', '1938-02-01', 'day'),
('let-george-do-it', 'episodes_produced', null, null, '416', null),
('life-of-mary-sothern', 'last_aired', '1938-01-01', 'year', '1938-04-22', 'day'),
('magic-island', 'first_aired', '1936-01-01', 'year', '1935-08-12', 'day'),
('maisie', 'last_aired', '1953-01-01', 'year', '1952-12-26', 'day'),
('manhunt', 'first_aired', '1945-01-01', 'year', '1943-01-01', 'year'),
('mercury-theatre', 'episodes_produced', null, null, '23', null),
('mr-chameleon', 'first_aired', '1948-01-01', 'year', '1948-07-14', 'day'),
('mr-moto', 'episodes_produced', null, null, '23', null),
('murder-at-midnight', 'episodes_produced', null, null, '50', null),
('murder-by-experts', 'first_aired', '1949-01-01', 'year', '1949-06-13', 'day'),
('murder-by-experts', 'last_aired', '1951-01-01', 'year', '1951-12-17', 'day'),
('my-favorite-husband', 'episodes_produced', null, null, '127', null),
('nbc-university-theater', 'episodes_produced', null, null, '124', null),
('nero-wolfe', 'first_aired', '1943-07-05', 'day', '1950-10-20', 'day'),
('nero-wolfe', 'episodes_produced', null, null, '26', null),
('nightfall', 'episodes_produced', null, null, '100', null),
('one-mans-family', 'last_aired', '1959-01-01', 'year', '1959-05-08', 'day'),
('our-miss-brooks', 'last_aired', '1957-06-30', 'day', '1957-07-07', 'day'),
('philco-radio-time', 'episodes_produced', null, null, '113', null),
('philip-marlowe', 'episodes_produced', null, null, '127', null),
('philo-vance', 'first_aired', '1945-01-01', 'year', '1943-04-29', 'day'),
('planet-man', 'first_aired', null, null, '1950-01-01', 'year'),
('price-of-fear', 'episodes_produced', null, null, '20', null),
('radio-city-playhouse', 'episodes_produced', null, null, '69', null),
('richard-diamond', 'episodes_produced', null, null, '168', null),
('rocky-fortune', 'episodes_produced', null, null, '26', null),
('rogues-gallery', 'first_aired', '1945-01-01', 'year', '1945-06-24', 'day'),
('screen-directors-playhouse', 'episodes_produced', null, null, '122', null),
('secrets-of-scotland-yard', 'first_aired', null, null, '1948-01-01', 'year'),
('secrets-of-scotland-yard', 'last_aired', null, null, '1958-01-01', 'year'),
('sf-68', 'last_aired', '1969-01-01', 'year', '1968-10-18', 'day'),
('sf-68', 'episodes_produced', null, null, '18', null),
('space-patrol', 'first_aired', '1950-09-18', 'day', '1952-10-04', 'day'),
('space-patrol', 'episodes_produced', null, null, '129', null),
('speed-gibson-of-the-international-secret-police', 'first_aired', '1937-01-01', 'year', '1937-10-18', 'day'),
('spy-catcher', 'episodes_produced', null, null, '24', null),
('strange-dr-weird', 'episodes_produced', null, null, '29', null),
('suspense', 'episodes_produced', null, null, '950', null),
('the-clock', 'episodes_produced', null, null, '82', null),
('the-whistler', 'episodes_produced', null, null, '693', null),
('this-is-your-fbi', 'episodes_produced', null, null, '409', null),
('vic-and-sade', 'last_aired', '1946-01-01', 'year', '1946-10-26', 'day'),
('weird-circle', 'first_aired', '1943-01-01', 'year', '1943-07-08', 'day'),
('weird-circle', 'last_aired', '1945-01-01', 'year', '1945-05-27', 'day'),
('whitehall-1212', 'last_aired', '1952-01-01', 'year', '1952-09-28', 'day'),
('whitehall-1212', 'episodes_produced', null, null, '44', null),
('x-minus-one', 'episodes_produced', null, null, '127', null),
('you-are-there', 'last_aired', '1950-01-01', 'year', '1950-07-09', 'day'),
('young-widder-brown', 'last_aired', '1956-01-01', 'year', '1956-06-22', 'day'),
('afloat-with-henry-morgan', 'summary', null, null, 'George Edwards and his players brought the buccaneer Henry Morgan to radio in this Australian serial of 52 twelve-minute chapters, full of treasure ships, prison escapes and a stolen Aztec necklace.', null),
('boris-karloffs-treasure-chest', 'summary', null, null, 'Boris Karloff read stories and poems, asked riddles and played records for children on this Sunday evening program from WNEW in New York in 1950.', null),
('spy-catcher', 'summary', null, null, 'This BBC radio series of 24 episodes acted out the wartime cases of Oreste Pinto, a Dutch officer who hunted enemy spies. The BBC television series Spycatcher, shown from 1959 to 1961, covered the same cases.', null);

create temp table _d (slug text, was text, now text) on commit drop;
insert into _d values
('afloat-with-henry-morgan', 'Henry Morgan''s comedy, from the folder of that name in the collection.', 'Australian pirate serial about the buccaneer Captain Henry Morgan, made by the George Edwards Players and written by Warren Barry.'),
('big-john-and-sparky', 'storyteller Big John and his elf friend Sparky', 'storyteller Big Jon and his elf friend Sparkie'),
('i-fly-anything', 'Cargo pilot Buzz Adams', 'Cargo pilot Dockery Crane'),
('nero-wolfe', 'This CRV record treats the interconnected radio programs featuring Wolfe as one character-level catalog entry; the dates therefore encompass the 1943 debut through the end of the 1951 NBC production.', 'The dates given here are those of the Greenstreet series, October 20, 1950 to April 27, 1951.'),
('johnny-dollar', 'began on February 18, 1949', 'began on February 11, 1949'),
('our-miss-brooks', 'In accordance with an inclusive historical network-broadcast range, this record extends through the final logged repeat on June 30, 1957.', 'The last repeat aired on July 7, 1957.'),
('philco-radio-time', 'totaling 108 programs', 'totaling 113 programs'),
('maisie', 'The final calendar-year endpoint here is provisional because available sources establish syndication through 1953 but do not identify one definitive last station broadcast.', 'The end date given here, December 26, 1952, is the close of the Mutual run; some stations carried the syndicated shows into 1953.'),
('imagination-theatre', 'under Jim French Productions ended in February 2017', 'under Jim French Productions ended in March 2017'),
('imagination-theatre', 'No definitive last-ever broadcast date is established for the broader Imagination Theatre umbrella, so the final-air-date field is intentionally unspecified.', 'The end date given here is the close of that weekly run.'),
('bickersons', 'A commonly repeated September 1946 starting date refers to the parent program, whereas a surviving script', 'The start date given here, September 8, 1946, is that of the parent program, Drene Time; a surviving script');

create temp table _src (url text, title text) on commit drop;
insert into _src values
('http://web.archive.org/web/20090510144441id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-CBS-Is-There.html', 'Digital Deli Too: You Are There'),
('http://web.archive.org/web/20090511184708id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Creaking-Door.html', 'Digital Deli Too: The Creaking Door'),
('http://web.archive.org/web/20090512031748id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Nero-Wolfe.html', 'Digital Deli Too: The New Adventures of Nero Wolfe'),
('http://web.archive.org/web/20090512054731id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Advs-of-Maisie.html', 'Digital Deli Too: The Adventures of Maisie'),
('http://web.archive.org/web/20090513075824id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Philip-Marlowe.html', 'Digital Deli Too: The Adventures of Philip Marlowe'),
('http://web.archive.org/web/20090614064032id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Weird-Circle.html', 'Digital Deli Too: The Weird Circle'),
('http://web.archive.org/web/20090716022415id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Free-Company.html', 'Digital Deli Too: The Free Company'),
('http://web.archive.org/web/20090809170417id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Ford-Theater.html', 'Digital Deli Too: Ford Theatre'),
('http://web.archive.org/web/20100116234621id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Diary-of-Fate.html', 'Digital Deli Too: Diary of Fate'),
('http://web.archive.org/web/20100117011455id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Rocky-Fortune.html', 'Digital Deli Too: Rocky Fortune'),
('http://web.archive.org/web/20101006135746id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-NBC-Presents-Screen-Directors.html', 'Digital Deli Too: Screen Directors Playhouse'),
('http://web.archive.org/web/20101125110810id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Speed-Gibson-of-The-I-S-P.html', 'Digital Deli Too: Speed Gibson of the International Secret Police'),
('http://web.archive.org/web/20101125151548id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Four-Star-Playhouse.html', 'Digital Deli Too: Four Star Playhouse'),
('http://web.archive.org/web/20110315064515id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Haunting-Hour.html', 'Digital Deli Too: The Haunting Hour'),
('http://web.archive.org/web/20110502160317id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Manhunt.html', 'Digital Deli Too: Manhunt'),
('http://web.archive.org/web/20110927094013id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Hermits-Cave.html', 'Digital Deli Too: The Hermit''s Cave'),
('http://web.archive.org/web/20111006120453id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Magic-Island.html', 'Digital Deli Too: Magic Island'),
('http://web.archive.org/web/20111011050916id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Black-Museum.html', 'Digital Deli Too: The Black Museum'),
('http://web.archive.org/web/20111011051633id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Advs-of-Frank-Race.html', 'Digital Deli Too: The Adventures of Frank Race'),
('http://web.archive.org/web/20111011051723id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Secrets-Scotland-Yard.html', 'Digital Deli Too: Secrets of Scotland Yard'),
('http://web.archive.org/web/20111011072453id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-A-Case-for-Dr-Morelle.html', 'Digital Deli Too: A Case for Dr. Morelle'),
('http://web.archive.org/web/20111011134226id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Crime-and-Peter-Chambers.html', 'Digital Deli Too: Crime and Peter Chambers'),
('http://web.archive.org/web/20150913064947id_/http://www.digitaldeliftp.com/DigitalDeliToo/dd2jb-Murder-By-Experts.html', 'Digital Deli Too: Murder by Experts'),
('https://en.wikipedia.org/wiki/2000_Plus', 'en.wikipedia.org: 2000 Plus'),
('https://en.wikipedia.org/wiki/Absolute_Power_%28radio_and_TV_series%29', 'en.wikipedia.org: Absolute Power (radio and TV series)'),
('https://en.wikipedia.org/wiki/Alien_Worlds_%28radio_series%29', 'en.wikipedia.org: Alien Worlds (radio series)'),
('https://en.wikipedia.org/wiki/Alka-Seltzer_Time', 'en.wikipedia.org: Alka-Seltzer Time'),
('https://en.wikipedia.org/wiki/Archie_Andrews', 'en.wikipedia.org: Archie Andrews'),
('https://en.wikipedia.org/wiki/Blackstone%2C_the_Magic_Detective', 'en.wikipedia.org: Blackstone, the Magic Detective'),
('https://en.wikipedia.org/wiki/Boris_Karloff', 'en.wikipedia.org: Boris Karloff'),
('https://en.wikipedia.org/wiki/Breakfast_in_Hollywood', 'en.wikipedia.org: Breakfast in Hollywood'),
('https://en.wikipedia.org/wiki/Candy_Matson', 'en.wikipedia.org: Candy Matson'),
('https://en.wikipedia.org/wiki/Cavalcade_of_America', 'en.wikipedia.org: Cavalcade of America'),
('https://en.wikipedia.org/wiki/Chickenman_%28radio_series%29', 'en.wikipedia.org: Chickenman (radio series)'),
('https://en.wikipedia.org/wiki/Crime_and_Peter_Chambers', 'en.wikipedia.org: Crime and Peter Chambers'),
('https://en.wikipedia.org/wiki/Danger%2C_Dr._Danfield', 'en.wikipedia.org: Danger, Dr. Danfield'),
('https://en.wikipedia.org/wiki/Dr._Sixgun', 'en.wikipedia.org: Dr. Sixgun'),
('https://en.wikipedia.org/wiki/Earthsearch', 'en.wikipedia.org: Earthsearch'),
('https://en.wikipedia.org/wiki/Ford_Theatre', 'en.wikipedia.org: Ford Theatre'),
('https://en.wikipedia.org/wiki/Four_Star_Playhouse_%28radio_program%29', 'en.wikipedia.org: Four Star Playhouse (radio program)'),
('https://en.wikipedia.org/wiki/I%27m_Sorry%2C_I%27ll_Read_That_Again', 'en.wikipedia.org: I''m Sorry, I''ll Read That Again'),
('https://en.wikipedia.org/wiki/Imagination_Theatre', 'en.wikipedia.org: Imagination Theatre'),
('https://en.wikipedia.org/wiki/Kay_Kyser%27s_Kollege_of_Musical_Knowledge', 'en.wikipedia.org: Kay Kyser''s Kollege of Musical Knowledge'),
('https://en.wikipedia.org/wiki/Mr._Chameleon', 'en.wikipedia.org: Mr. Chameleon'),
('https://en.wikipedia.org/wiki/Mr._Moto', 'en.wikipedia.org: Mr. Moto'),
('https://en.wikipedia.org/wiki/Murder_at_Midnight_%28radio_series%29', 'en.wikipedia.org: Murder at Midnight (radio series)'),
('https://en.wikipedia.org/wiki/Murder_by_Experts_%28radio_series%29', 'en.wikipedia.org: Murder by Experts (radio series)'),
('https://en.wikipedia.org/wiki/Nightfall_%28radio_series%29', 'en.wikipedia.org: Nightfall (radio series)'),
('https://en.wikipedia.org/wiki/Screen_Directors_Playhouse', 'en.wikipedia.org: Screen Directors Playhouse'),
('https://en.wikipedia.org/wiki/Space_Patrol_%281950_TV_series%29', 'en.wikipedia.org: Space Patrol (1950 TV series)'),
('https://en.wikipedia.org/wiki/Spycatcher_%28TV_series%29', 'en.wikipedia.org: Spycatcher (TV series)'),
('https://en.wikipedia.org/wiki/The_Adventures_of_Maisie', 'en.wikipedia.org: The Adventures of Maisie'),
('https://en.wikipedia.org/wiki/The_Air_Adventures_of_Jimmie_Allen', 'en.wikipedia.org: The Air Adventures of Jimmie Allen'),
('https://en.wikipedia.org/wiki/The_Avenger_%28radio_program%29', 'en.wikipedia.org: The Avenger (radio program)'),
('https://en.wikipedia.org/wiki/The_Big_Story_%28radio_and_TV_series%29', 'en.wikipedia.org: The Big Story (radio and TV series)'),
('https://en.wikipedia.org/wiki/The_Campbell_Playhouse_%28radio_series%29', 'en.wikipedia.org: The Campbell Playhouse (radio series)'),
('https://en.wikipedia.org/wiki/The_Hitchhiker%27s_Guide_to_the_Galaxy_%28radio_series%29', 'en.wikipedia.org: The Hitchhiker''s Guide to the Galaxy (radio series)'),
('https://en.wikipedia.org/wiki/The_New_Adventures_of_Nero_Wolfe', 'en.wikipedia.org: The New Adventures of Nero Wolfe'),
('https://en.wikipedia.org/wiki/The_Strange_Dr._Weird', 'en.wikipedia.org: The Strange Dr. Weird'),
('https://en.wikipedia.org/wiki/The_Weird_Circle', 'en.wikipedia.org: The Weird Circle'),
('https://en.wikipedia.org/wiki/This_Is_Your_FBI', 'en.wikipedia.org: This Is Your FBI'),
('https://en.wikipedia.org/wiki/Vic_and_Sade', 'en.wikipedia.org: Vic and Sade'),
('https://en.wikipedia.org/wiki/Whitehall_1212_%28radio_show%29', 'en.wikipedia.org: Whitehall 1212 (radio show)'),
('https://www.otrr.org/FILES/Synopsis_txt/A_Series/AdventuresByMorse.txt', 'otrr.org: Adventures by Morse'),
('https://www.otrr.org/FILES/Synopsis_txt/A_Series/Ailen_Worlds.txt', 'otrr.org: Alien Worlds'),
('https://www.otrr.org/FILES/Synopsis_txt/B_Series/Beyond_Tomorrow.txt', 'otrr.org: Beyond Tomorrow'),
('https://www.otrr.org/FILES/Synopsis_txt/B_Series/Bickersons.txt', 'otrr.org: The Bickersons'),
('https://www.otrr.org/FILES/Synopsis_txt/B_Series/Black_Museum_The.txt', 'otrr.org: The Black Museum'),
('https://www.otrr.org/FILES/Synopsis_txt/E_Series/Earth_Search_Earth_Search_II.txt', 'otrr.org: Earthsearch'),
('https://www.otrr.org/FILES/Synopsis_txt/F_Series/Ford_Theater.txt', 'otrr.org: Ford Theatre'),
('https://www.otrr.org/FILES/Synopsis_txt/P_Series/Planet_Man.txt', 'otrr.org: Planet Man'),
('https://www.otrr.org/FILES/Synopsis_txt/S_Series/SF_68.txt', 'otrr.org: SF 68'),
('https://www.otrr.org/FILES/Synopsis_txt/S_Series/Strange_Dr_Weird.txt', 'otrr.org: The Strange Dr. Weird');

create temp table _c (slug text, col text, source_title text, source_url text, locator text, confidence text) on commit drop;
insert into _c values
('2000-plus', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/2000_Plus', null, 'probable'),
('a-case-for-dr-morelle', 'episodes_produced', null, 'http://web.archive.org/web/20111011072453id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-A-Case-for-Dr-Morelle.html', null, 'probable'),
('a-case-for-dr-morelle', 'first_aired', null, 'http://web.archive.org/web/20111011072453id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-A-Case-for-Dr-Morelle.html', null, 'probable'),
('a-case-for-dr-morelle', 'last_aired', null, 'http://web.archive.org/web/20111011072453id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-A-Case-for-Dr-Morelle.html', null, 'probable'),
('absolute-power', 'last_aired', null, 'https://en.wikipedia.org/wiki/Absolute_Power_%28radio_and_TV_series%29', null, 'probable'),
('adventures-by-morse', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/loga1003.htm', 'confirmed'),
('adventures-by-morse', 'first_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/A_Series/AdventuresByMorse.txt', null, 'confirmed'),
('adventures-by-morse', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/loga1003.htm', 'confirmed'),
('adventures-by-morse', 'last_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/A_Series/AdventuresByMorse.txt', null, 'confirmed'),
('adventures-of-frank-race', 'first_aired', null, 'http://web.archive.org/web/20111011051633id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Advs-of-Frank-Race.html', null, 'probable'),
('adventures-of-frank-race', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logf1012.htm', 'probable'),
('afloat-with-henry-morgan', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/loga1004.htm', 'probable'),
('afloat-with-henry-morgan', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/loga1004.htm', 'probable'),
('afloat-with-henry-morgan', 'summary', 'Haendiges', null, 'otrsite.com/logs/loga1004.htm', 'probable'),
('air-adventures-of-jimmy-allen', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 33', 'confirmed'),
('air-adventures-of-jimmy-allen', 'last_aired', null, 'https://en.wikipedia.org/wiki/The_Air_Adventures_of_Jimmie_Allen', null, 'confirmed'),
('alien-worlds', 'first_aired', null, 'https://en.wikipedia.org/wiki/Alien_Worlds_%28radio_series%29', null, 'probable'),
('alien-worlds', 'last_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/A_Series/Ailen_Worlds.txt', null, 'probable'),
('alka-seltzer-time', 'first_aired', null, 'https://en.wikipedia.org/wiki/Alka-Seltzer_Time', null, 'probable'),
('alka-seltzer-time', 'last_aired', null, 'https://en.wikipedia.org/wiki/Alka-Seltzer_Time', null, 'probable'),
('all-star-western-theatre', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/loga1085.htm', 'probable'),
('andrews-sisters-show', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 52', 'probable'),
('archie-andrews', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 55', 'confirmed'),
('archie-andrews', 'last_aired', null, 'https://en.wikipedia.org/wiki/Archie_Andrews', null, 'confirmed'),
('avenger', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/loga1008.htm', 'confirmed'),
('avenger', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 68', 'confirmed'),
('avenger', 'first_aired', null, 'https://en.wikipedia.org/wiki/The_Avenger_%28radio_program%29', null, 'confirmed'),
('avenger', 'last_aired', null, 'https://en.wikipedia.org/wiki/The_Avenger_%28radio_program%29', null, 'probable'),
('beyond-tomorrow', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logb1014.htm', 'confirmed'),
('beyond-tomorrow', 'episodes_produced', null, 'https://www.otrr.org/FILES/Synopsis_txt/B_Series/Beyond_Tomorrow.txt', null, 'confirmed'),
('beyond-tomorrow', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 100', 'confirmed'),
('beyond-tomorrow', 'first_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/B_Series/Beyond_Tomorrow.txt', null, 'confirmed'),
('beyond-tomorrow', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 100', 'probable'),
('bickersons', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logb1024.htm', 'confirmed'),
('bickersons', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 100', 'confirmed'),
('bickersons', 'first_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/B_Series/Bickersons.txt', null, 'confirmed'),
('big-story', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 103', 'confirmed'),
('big-story', 'last_aired', null, 'https://en.wikipedia.org/wiki/The_Big_Story_%28radio_and_TV_series%29', null, 'confirmed'),
('black-museum', 'episodes_produced', null, 'http://web.archive.org/web/20111011050916id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Black-Museum.html', null, 'confirmed'),
('black-museum', 'episodes_produced', null, 'https://www.otrr.org/FILES/Synopsis_txt/B_Series/Black_Museum_The.txt', null, 'confirmed'),
('black-museum', 'last_aired', null, 'http://web.archive.org/web/20111011050916id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Black-Museum.html', null, 'confirmed'),
('black-museum', 'last_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/B_Series/Black_Museum_The.txt', null, 'confirmed'),
('blackstone-the-magic-detective', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 112', 'confirmed'),
('blackstone-the-magic-detective', 'first_aired', null, 'https://en.wikipedia.org/wiki/Blackstone%2C_the_Magic_Detective', null, 'confirmed'),
('blackstone-the-magic-detective', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logb1020.htm', 'confirmed'),
('blackstone-the-magic-detective', 'last_aired', null, 'https://en.wikipedia.org/wiki/Blackstone%2C_the_Magic_Detective', null, 'confirmed'),
('boris-karloffs-treasure-chest', 'first_aired', null, 'https://en.wikipedia.org/wiki/Boris_Karloff', null, 'probable'),
('boris-karloffs-treasure-chest', 'summary', 'Haendiges', null, 'otrsite.com/logs/logb1175.htm', 'confirmed'),
('boris-karloffs-treasure-chest', 'summary', null, 'https://en.wikipedia.org/wiki/Boris_Karloff', null, 'confirmed'),
('breakfast-in-hollywood', 'first_aired', null, 'https://en.wikipedia.org/wiki/Breakfast_in_Hollywood', null, 'probable'),
('breakfast-in-hollywood', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 128', 'probable'),
('campbell-playhouse', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logc1008.htm', 'confirmed'),
('campbell-playhouse', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/The_Campbell_Playhouse_%28radio_series%29', null, 'confirmed'),
('candy-matson', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Candy_Matson', null, 'probable'),
('cavalcade-of-america', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Cavalcade_of_America', null, 'probable'),
('chickenman', 'last_aired', null, 'https://en.wikipedia.org/wiki/Chickenman_%28radio_series%29', null, 'probable'),
('columbia', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logc1015.htm', 'probable'),
('command-performance', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 189', 'probable'),
('creaking-door', 'first_aired', null, 'http://web.archive.org/web/20090511184708id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Creaking-Door.html', null, 'probable'),
('creaking-door', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logc1142.htm', 'confirmed'),
('creaking-door', 'last_aired', null, 'http://web.archive.org/web/20090511184708id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Creaking-Door.html', null, 'confirmed'),
('crime-and-peter-chambers', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logc1040.htm', 'probable'),
('crime-and-peter-chambers', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logc1040.htm', 'confirmed'),
('crime-and-peter-chambers', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 200', 'confirmed'),
('crime-and-peter-chambers', 'first_aired', null, 'http://web.archive.org/web/20111011134226id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Crime-and-Peter-Chambers.html', null, 'confirmed'),
('crime-and-peter-chambers', 'first_aired', null, 'https://en.wikipedia.org/wiki/Crime_and_Peter_Chambers', null, 'confirmed'),
('crime-and-peter-chambers', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logc1040.htm', 'confirmed'),
('crime-and-peter-chambers', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 200', 'confirmed'),
('crime-and-peter-chambers', 'last_aired', null, 'https://en.wikipedia.org/wiki/Crime_and_Peter_Chambers', null, 'confirmed'),
('danger-dr-danfield', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 205', 'confirmed'),
('danger-dr-danfield', 'last_aired', null, 'https://en.wikipedia.org/wiki/Danger%2C_Dr._Danfield', null, 'confirmed'),
('dangerous-assignment', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logd1035.htm', 'confirmed'),
('dangerous-assignment', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 206', 'confirmed'),
('diary-of-fate', 'first_aired', null, 'http://web.archive.org/web/20100116234621id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Diary-of-Fate.html', null, 'probable'),
('diary-of-fate', 'last_aired', null, 'http://web.archive.org/web/20100116234621id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Diary-of-Fate.html', null, 'probable'),
('doc-savage', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logd1016.htm', 'probable'),
('doctor-sixgun', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logd1024.htm', 'confirmed'),
('doctor-sixgun', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 222', 'confirmed'),
('doctor-sixgun', 'first_aired', null, 'https://en.wikipedia.org/wiki/Dr._Sixgun', null, 'confirmed'),
('dr-kildare', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logd1023.htm', 'probable'),
('dragnet', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logd1005.htm', 'probable'),
('earthsearch', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Earthsearch', null, 'confirmed'),
('earthsearch', 'episodes_produced', null, 'https://www.otrr.org/FILES/Synopsis_txt/E_Series/Earth_Search_Earth_Search_II.txt', null, 'confirmed'),
('earthsearch', 'last_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/E_Series/Earth_Search_Earth_Search_II.txt', null, 'probable'),
('escape', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/loge1001.htm', 'probable'),
('family-doctor', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logf1006.htm', 'probable'),
('family-doctor', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logf1006.htm', 'probable'),
('family-doctor', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logf1006.htm', 'probable'),
('fear-on-four', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logf1126.htm', 'probable'),
('first-nighter', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 268', 'probable'),
('flash-gordon', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logf1018.htm', 'probable'),
('flash-gordon', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logf1018.htm', 'probable'),
('ford-theatre', 'episodes_produced', null, 'http://web.archive.org/web/20090809170417id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Ford-Theater.html', null, 'confirmed'),
('ford-theatre', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Ford_Theatre', null, 'confirmed'),
('ford-theatre', 'episodes_produced', null, 'https://www.otrr.org/FILES/Synopsis_txt/F_Series/Ford_Theater.txt', null, 'confirmed'),
('four-star-playhouse', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logf1078.htm', 'confirmed'),
('four-star-playhouse', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 275', 'confirmed'),
('four-star-playhouse', 'first_aired', null, 'http://web.archive.org/web/20101125151548id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Four-Star-Playhouse.html', null, 'confirmed'),
('four-star-playhouse', 'first_aired', null, 'https://en.wikipedia.org/wiki/Four_Star_Playhouse_%28radio_program%29', null, 'confirmed'),
('four-star-playhouse', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logf1078.htm', 'confirmed'),
('four-star-playhouse', 'last_aired', null, 'http://web.archive.org/web/20101125151548id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Four-Star-Playhouse.html', null, 'confirmed'),
('four-star-playhouse', 'last_aired', null, 'https://en.wikipedia.org/wiki/Four_Star_Playhouse_%28radio_program%29', null, 'confirmed'),
('free-company', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logf1021.htm', 'probable'),
('free-company', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logf1021.htm', 'confirmed'),
('free-company', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 287', 'confirmed'),
('free-company', 'first_aired', null, 'http://web.archive.org/web/20090716022415id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Free-Company.html', null, 'confirmed'),
('free-company', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logf1021.htm', 'confirmed'),
('free-company', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 287', 'confirmed'),
('frontier-gentleman', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logf1003.htm', 'probable'),
('gang-busters', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logg1016.htm', 'probable'),
('gunsmoke', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logg1004.htm', 'probable'),
('haunting-hour', 'first_aired', null, 'http://web.archive.org/web/20110315064515id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Haunting-Hour.html', null, 'probable'),
('hermits-cave', 'first_aired', null, 'http://web.archive.org/web/20110927094013id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Hermits-Cave.html', null, 'probable'),
('hermits-cave', 'last_aired', null, 'http://web.archive.org/web/20110927094013id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Hermits-Cave.html', null, 'probable'),
('hitchhikers-guide-to-the-galaxy', 'last_aired', null, 'https://en.wikipedia.org/wiki/The_Hitchhiker%27s_Guide_to_the_Galaxy_%28radio_series%29', null, 'probable'),
('im-sorry-ill-read-that-again', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/I%27m_Sorry%2C_I%27ll_Read_That_Again', null, 'probable'),
('imagination-theatre', 'last_aired', null, 'https://en.wikipedia.org/wiki/Imagination_Theatre', null, 'probable'),
('inner-sanctum', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logi1004.htm', 'probable'),
('its-a-crime-mr-collins', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 366', 'probable'),
('jimmy-durante-show', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logj1004.htm', 'confirmed'),
('jimmy-durante-show', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 384', 'confirmed'),
('johnny-dollar', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 757', 'probable'),
('kay-kysers-kollege-of-musical-knowledge', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 400', 'confirmed'),
('kay-kysers-kollege-of-musical-knowledge', 'first_aired', null, 'https://en.wikipedia.org/wiki/Kay_Kyser%27s_Kollege_of_Musical_Knowledge', null, 'confirmed'),
('let-george-do-it', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logl1010.htm', 'probable'),
('life-of-mary-sothern', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 412', 'probable'),
('magic-island', 'first_aired', null, 'http://web.archive.org/web/20111006120453id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Magic-Island.html', null, 'probable'),
('maisie', 'last_aired', null, 'http://web.archive.org/web/20090512054731id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Advs-of-Maisie.html', null, 'confirmed'),
('maisie', 'last_aired', null, 'https://en.wikipedia.org/wiki/The_Adventures_of_Maisie', null, 'confirmed'),
('manhunt', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logm1193.htm', 'confirmed'),
('manhunt', 'first_aired', null, 'http://web.archive.org/web/20110502160317id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Manhunt.html', null, 'confirmed'),
('mercury-theatre', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logm1017.htm', 'probable'),
('mr-chameleon', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 479', 'confirmed'),
('mr-chameleon', 'first_aired', null, 'https://en.wikipedia.org/wiki/Mr._Chameleon', null, 'confirmed'),
('mr-moto', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Mr._Moto', null, 'probable'),
('murder-at-midnight', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logm1020.htm', 'confirmed'),
('murder-at-midnight', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Murder_at_Midnight_%28radio_series%29', null, 'confirmed'),
('murder-by-experts', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logm1044.htm', 'confirmed'),
('murder-by-experts', 'first_aired', null, 'http://web.archive.org/web/20150913064947id_/http://www.digitaldeliftp.com/DigitalDeliToo/dd2jb-Murder-By-Experts.html', null, 'confirmed'),
('murder-by-experts', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logm1044.htm', 'confirmed'),
('murder-by-experts', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 486', 'confirmed'),
('murder-by-experts', 'last_aired', null, 'https://en.wikipedia.org/wiki/Murder_by_Experts_%28radio_series%29', null, 'confirmed'),
('my-favorite-husband', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logm1042.htm', 'probable'),
('nbc-university-theater', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logn1001.htm', 'probable'),
('nero-wolfe', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logn1002.htm', 'confirmed'),
('nero-wolfe', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/The_New_Adventures_of_Nero_Wolfe', null, 'confirmed'),
('nero-wolfe', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logn1002.htm', 'confirmed'),
('nero-wolfe', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 28', 'confirmed'),
('nero-wolfe', 'first_aired', null, 'http://web.archive.org/web/20090512031748id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Nero-Wolfe.html', null, 'confirmed'),
('nero-wolfe', 'first_aired', null, 'https://en.wikipedia.org/wiki/The_New_Adventures_of_Nero_Wolfe', null, 'confirmed'),
('nightfall', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Nightfall_%28radio_series%29', null, 'probable'),
('one-mans-family', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 530', 'probable'),
('our-miss-brooks', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logo1008.htm', 'confirmed'),
('our-miss-brooks', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 543', 'confirmed'),
('philco-radio-time', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logp1017.htm', 'probable'),
('philip-marlowe', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logp1005.htm', 'confirmed'),
('philip-marlowe', 'episodes_produced', null, 'http://web.archive.org/web/20090513075824id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Philip-Marlowe.html', null, 'confirmed'),
('philo-vance', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logp1015.htm', 'probable'),
('planet-man', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logp1023.htm', 'confirmed'),
('planet-man', 'first_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/P_Series/Planet_Man.txt', null, 'confirmed'),
('price-of-fear', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logp1078.htm', 'probable'),
('radio-city-playhouse', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logr1002.htm', 'probable'),
('richard-diamond', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logr1001.htm', 'probable'),
('rocky-fortune', 'episodes_produced', null, 'http://web.archive.org/web/20100117011455id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Rocky-Fortune.html', null, 'probable'),
('rogues-gallery', 'first_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 599', 'probable'),
('screen-directors-playhouse', 'episodes_produced', null, 'http://web.archive.org/web/20101006135746id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-NBC-Presents-Screen-Directors.html', null, 'confirmed'),
('screen-directors-playhouse', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Screen_Directors_Playhouse', null, 'confirmed'),
('secrets-of-scotland-yard', 'first_aired', null, 'http://web.archive.org/web/20111011051723id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Secrets-Scotland-Yard.html', null, 'probable'),
('secrets-of-scotland-yard', 'last_aired', null, 'http://web.archive.org/web/20111011051723id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Secrets-Scotland-Yard.html', null, 'probable'),
('sf-68', 'episodes_produced', null, 'https://www.otrr.org/FILES/Synopsis_txt/S_Series/SF_68.txt', null, 'probable'),
('sf-68', 'last_aired', null, 'https://www.otrr.org/FILES/Synopsis_txt/S_Series/SF_68.txt', null, 'probable'),
('space-patrol', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logs1029.htm', 'confirmed'),
('space-patrol', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Space_Patrol_%281950_TV_series%29', null, 'confirmed'),
('space-patrol', 'first_aired', 'Haendiges', null, 'otrsite.com/logs/logs1029.htm', 'confirmed'),
('space-patrol', 'first_aired', null, 'https://en.wikipedia.org/wiki/Space_Patrol_%281950_TV_series%29', null, 'confirmed'),
('speed-gibson-of-the-international-secret-police', 'first_aired', null, 'http://web.archive.org/web/20101125110810id_/http://digitaldeliftp.com/DigitalDeliToo/dd2jb-Speed-Gibson-of-The-I-S-P.html', null, 'probable'),
('spy-catcher', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/Spycatcher_%28TV_series%29', null, 'probable'),
('spy-catcher', 'summary', null, 'https://en.wikipedia.org/wiki/Spycatcher_%28TV_series%29', null, 'probable'),
('strange-dr-weird', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/The_Strange_Dr._Weird', null, 'confirmed'),
('strange-dr-weird', 'episodes_produced', null, 'https://www.otrr.org/FILES/Synopsis_txt/S_Series/Strange_Dr_Weird.txt', null, 'confirmed'),
('suspense', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logs1003.htm', 'probable'),
('the-clock', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logc1002.htm', 'probable'),
('the-whistler', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logw1002.htm', 'probable'),
('this-is-your-fbi', 'episodes_produced', null, 'https://en.wikipedia.org/wiki/This_Is_Your_FBI', null, 'probable'),
('vic-and-sade', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logv1003.htm', 'confirmed'),
('vic-and-sade', 'last_aired', null, 'https://en.wikipedia.org/wiki/Vic_and_Sade', null, 'confirmed'),
('weird-circle', 'first_aired', null, 'http://web.archive.org/web/20090614064032id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-Weird-Circle.html', null, 'confirmed'),
('weird-circle', 'first_aired', null, 'https://en.wikipedia.org/wiki/The_Weird_Circle', null, 'confirmed'),
('weird-circle', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logw1003.htm', 'probable'),
('whitehall-1212', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logw1001.htm', 'probable'),
('whitehall-1212', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logw1001.htm', 'confirmed'),
('whitehall-1212', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 737', 'confirmed'),
('whitehall-1212', 'last_aired', null, 'https://en.wikipedia.org/wiki/Whitehall_1212_%28radio_show%29', null, 'confirmed'),
('x-minus-one', 'episodes_produced', 'Haendiges', null, 'otrsite.com/logs/logx1001.htm', 'probable'),
('you-are-there', 'last_aired', 'Haendiges', null, 'otrsite.com/logs/logy1002.htm', 'confirmed'),
('you-are-there', 'last_aired', null, 'http://web.archive.org/web/20090510144441id_/http://www.digitaldeliftp.com:80/DigitalDeliToo/dd2jb-CBS-Is-There.html', null, 'confirmed'),
('young-widder-brown', 'last_aired', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 751', 'probable');

-- Both dates of a show are set in one statement, so the last >= first check sees the finished row.
update crv.show s set
  first_aired           = case when f.slug is not null then f.val::date else s.first_aired end,
  first_aired_precision = case when f.slug is not null then f.prec else s.first_aired_precision end,
  last_aired            = case when l.slug is not null then l.val::date else s.last_aired end,
  last_aired_precision  = case when l.slug is not null then l.prec else s.last_aired_precision end,
  episodes_produced     = coalesce(s.episodes_produced, e.val::int),
  summary               = case when nullif(btrim(s.summary), '') is null and m.slug is not null then m.val else s.summary end
  from (select distinct slug from _v) k
  join crv.show t on t.slug = k.slug and t.is_active
  left join _v f on f.slug = k.slug and f.col = 'first_aired' and t.first_aired is not distinct from f.old_date and t.first_aired_precision is not distinct from f.old_prec
  left join _v l on l.slug = k.slug and l.col = 'last_aired' and t.last_aired is not distinct from l.old_date and t.last_aired_precision is not distinct from l.old_prec
  left join _v e on e.slug = k.slug and e.col = 'episodes_produced' and t.episodes_produced is null
  left join _v m on m.slug = k.slug and m.col = 'summary' and nullif(btrim(t.summary), '') is null
 where s.show_id = t.show_id and (f.slug is not null or l.slug is not null or e.slug is not null or m.slug is not null);

do $$ declare bad text; begin
  select string_agg(v.slug || '.' || v.col, ', ' order by v.slug, v.col) into bad
    from _v v left join crv.show s on s.slug = v.slug and s.is_active
   where not coalesce(case v.col
     when 'first_aired' then s.first_aired = v.val::date and s.first_aired_precision = v.prec
     when 'last_aired' then s.last_aired = v.val::date and s.last_aired_precision = v.prec
     when 'episodes_produced' then s.episodes_produced = v.val::int
     when 'summary' then s.summary = v.val end, false);
  if bad is not null then raise exception 'show data: not loaded (missing show, or changed since 2026-12-28): %', bad; end if;
end $$;

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select (select source_type_id from crv.reference_source_type where type_name = 'Website'), x.title, x.url, date '2026-12-28'
  from _src x where not exists (select 1 from crv.reference_source r where r.url = x.url and r.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select distinct on (r.source_id, s.show_id, c.col) r.source_id, 'show', s.show_id::text, c.col, c.locator, c.confidence, 'Chosen by Walter, V0111'
  from _c c join crv.show s on s.slug = c.slug and s.is_active
  join lateral (select min(source_id) source_id from crv.reference_source r
                 where r.is_active and (r.url = c.source_url or (c.source_url is null and r.title = c.source_title))) r on true
 order by r.source_id, s.show_id, c.col, c.locator
on conflict do nothing;

do $$ declare bad text; begin
  select string_agg(distinct c.slug || '.' || c.col, ', ') into bad from _c c join crv.show s on s.slug = c.slug and s.is_active
   where not exists (select 1 from crv.citation t where t.table_name = 'show' and t.record_id = s.show_id::text and t.column_name = c.col and t.is_active);
  if bad is not null then raise exception 'show data: no citation for %', bad; end if;
end $$;

-- Descriptions: the wrong names, and the sentences that explained the old dates and counts.
update crv.show s set description = replace(s.description, d.was, d.now)
  from _d d where d.slug = s.slug and s.is_active and d.slug <> 'imagination-theatre' and strpos(s.description, d.was) > 0;
update crv.show s set description = replace(replace(s.description, a.was, a.now), b.was, b.now)
  from _d a, _d b where s.slug = 'imagination-theatre' and a.slug = s.slug and b.slug = s.slug and a.was < b.was and strpos(s.description, b.was) > 0;

-- Afloat with Henry Morgan: Australian adventure serial, not the comedian's American show.
update crv.show set country_code = 'AU' where slug = 'afloat-with-henry-morgan' and country_code = 'US';
insert into crv.show_genre (show_id, genre_id)
select s.show_id, g.genre_id from crv.show s, crv.genre g where s.slug = 'afloat-with-henry-morgan' and g.genre_name = 'Adventure'
on conflict do nothing;
update crv.show_genre x set is_active = false from crv.show s, crv.genre g
 where s.show_id = x.show_id and g.genre_id = x.genre_id and s.slug = 'afloat-with-henry-morgan' and g.genre_name = 'Comedy' and x.is_active;

-- Big Jon and Sparkie: the slug stays, so links keep working.
update crv.show set title = 'Big Jon and Sparkie', sort_title = 'Big Jon and Sparkie' where slug = 'big-john-and-sparky' and title = 'Big John and Sparky';

-- Space Force was on BBC Radio 2.
update crv.show_network_run r set network_id = (select network_id from crv.network where slug = 'bbc2')
  from crv.show s where s.show_id = r.show_id and s.slug = 'space-force' and r.network_id = (select network_id from crv.network where slug = 'bbc4');

-- Donn Reid is Donn Reed. Slug and image folder stay; the misspelling is not kept as an alias.
update crv.person set full_name = 'Donn Reed', family_name = 'Reed', sort_name = 'Reed, Donn' where slug = 'donn-reid' and full_name = 'Donn Reid';

do $$ declare bad text; begin
  select string_agg(d.slug, ', ') into bad from _d d join crv.show s on s.slug = d.slug
   where strpos(s.description, d.now) = 0 or strpos(s.description, d.was) > 0;
  if bad is not null then raise exception 'descriptions not corrected: %', bad; end if;
  if (select string_agg(g.genre_name, ',') from crv.show_genre x join crv.genre g using (genre_id) join crv.show s using (show_id)
       where s.slug = 'afloat-with-henry-morgan' and x.is_active) is distinct from 'Adventure'
     or not exists (select 1 from crv.show where slug = 'afloat-with-henry-morgan' and country_code = 'AU')
     or not exists (select 1 from crv.show where slug = 'big-john-and-sparky' and title = 'Big Jon and Sparkie' and title_key = 'big jon and sparkie')
     or not exists (select 1 from crv.person where slug = 'donn-reid' and full_name = 'Donn Reed' and name_key = 'donn reed')
     or (select count(*) from crv.show_network_run r join crv.show s using (show_id) join crv.network n using (network_id) where s.slug = 'space-force' and n.slug = 'bbc2' and r.is_active) <> 1
  then raise exception 'a correction did not take'; end if;
end $$;

commit;
