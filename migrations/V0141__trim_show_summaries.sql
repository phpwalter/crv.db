-- V0141: 33 show summaries trimmed to at most 200 characters
--
-- Walter, 2026-12-30: "trim to 200 characters". The new texts run from 134 to 185 characters.
-- The old summary is kept: it becomes the first paragraph of the show's description, so nothing on the page is lost.
-- Each row holds the slug, the summary being replaced and the new one. A show is changed only while it still has the old
--   summary, so a second run adds nothing. If a summary has been edited since 2026-12-30, the file stops and changes nothing.
-- Queues a page rebuild for each show it changes.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table _v (slug text, was text, now text) on commit drop;
insert into _v values
('adventures-by-morse',
 'Carlton E. Morse, the writer behind One Man''s Family and I Love a Mystery, built this syndicated serial around Captain Bart Friday, a determined San Francisco private investigator, and Skip Turner, his easygoing Southern partner. Its fifty-two half-hour chapters form eight complete stories, carrying the pair from a haunted country cemetery to the jungles of Cambodia through kidnappings, hidden strongholds, mysterious islands and apparently supernatural dangers, each story told in cliffhanger chapters and best heard from beginning to end.',
 'San Francisco investigator Captain Bart Friday and his easygoing partner Skip Turner face kidnappers and seemingly supernatural dangers in eight cliffhanger stories by Carlton E. Morse.'),
('agatha-christie',
 'Agatha Christie''s radio legacy is a long line of BBC productions rather than one programme: original radio plays, dramatized novels and stories, and detective serials heard over decades. Classic Radio Vault gathers them under her name.',
 'BBC radio plays, dramatized novels and stories, and detective serials from Agatha Christie''s mysteries, heard over decades and gathered here under her name.'),
('avenger',
 'James Monks starred as Jim Brandon, a biochemist who fought crime as the Avenger with devices that read thoughts and hid him from sight. Walter Gibson of The Shadow was among the writers of this syndicated series of 1945-46.',
 'James Monks starred as Jim Brandon, a biochemist who fought crime as the Avenger with devices that read thoughts and hid him from sight, in this syndicated series of 1945-46.'),
('big-town',
 'Edward G. Robinson starred as crusading editor Steve Wilson of the Illustrated Press, with Claire Trevor as society editor Lorelei Kilbourne. Edward Pawley took over in 1943, and the drama ran on CBS and NBC until 1952.',
 'Edward G. Robinson, then Edward Pawley, starred as crusading editor Steve Wilson of the Illustrated Press in this newspaper drama, heard on CBS and NBC until 1952.'),
('black-museum',
 'Orson Welles guides listeners through Scotland Yard''s Black Museum, each story drawn from a real case and the object kept there. Harry Alan Towers produced it; it was heard on Mutual in 1952 and on Radio Luxembourg from 1953.',
 'Orson Welles guides listeners through Scotland Yard''s Black Museum. Each story is drawn from a real case and the object kept there. It was heard on Mutual in 1952.'),
('blackstone-the-magic-detective',
 'Ed Jerome played real-life magician Harry Blackstone, who told friends how magic had helped him solve a mystery and then explained a trick listeners could do at home. The fifteen-minute shows began in 1948 and were heard on Mutual.',
 'Ed Jerome played real-life magician Harry Blackstone, who told how magic had helped him solve a mystery, then explained a trick listeners could do at home.'),
('boston-blackie',
 'Jack Boyle''s reformed safecracker turns his talents to solving crimes, keeping one step ahead of Inspector Faraday. Chester Morris starred on NBC in 1944, and Richard Kollmar led the Ziv-syndicated series that followed until 1950.',
 'Jack Boyle''s reformed safecracker solves crimes, one step ahead of Inspector Faraday. Chester Morris starred on NBC in 1944, then Richard Kollmar in the syndicated series until 1950.'),
('calling-all-cars',
 'William N. Robson wrote and produced these dramatizations of real Los Angeles Police Department cases, introduced by Chief James E. Davis. Sponsored by Rio Grande Oil, the series ran on the West Coast from 1933 to 1939.',
 'William N. Robson wrote and produced these dramatizations of real Los Angeles Police Department cases, heard on the West Coast from 1933 to 1939.'),
('casey-crime-photographer',
 'Staats Cotsworth starred as Jack "Flashgun" Casey, a newspaper photographer who solves crimes with reporter Ann Williams and swaps stories at the Blue Note café. Based on George Harmon Coxe''s stories, it ran on CBS from 1943 to 1955.',
 'Staats Cotsworth starred as Jack "Flashgun" Casey, a newspaper photographer who solves crimes with reporter Ann Williams. It ran on CBS from 1943 to 1955.'),
('danger-dr-danfield',
 'Michael (Steve) Dunne starred as Dr. Daniel Danfield, a criminal psychologist who dictated his cases to his sassy secretary Rusty Fairfax, played by JoAnne Johnson. ABC carried the series in 1946-47, and it was syndicated for years afterward.',
 'Michael (Steve) Dunne starred as criminal psychologist Dr. Daniel Danfield, who dictated his cases to his sassy secretary Rusty Fairfax, on ABC in 1946-47.'),
('dragnet',
 'Jack Webb created, produced and starred as Sgt. Joe Friday in this realistic police drama built from Los Angeles Police Department files. It ran on NBC from 1949 to 1957, with Barton Yarborough and Ben Alexander among Friday''s partners.',
 'Jack Webb created, produced and starred as Sgt. Joe Friday in this realistic police drama, built from Los Angeles Police Department files and heard on NBC from 1949 to 1957.'),
('falcon',
 'Drexel Drake''s freelance detective Michael Waring, known as the Falcon, solved murders and charmed women on the Blue Network, Mutual and NBC between 1943 and 1954. James Meighan, Les Tremayne, Les Damon and George Petrie were among those who played him.',
 'Drexel Drake''s freelance detective Michael Waring, the Falcon, solved murders and charmed women from 1943 to 1954. James Meighan and Les Tremayne were among those who played him.'),
('green-hornet',
 'Newspaper publisher Britt Reid becomes the masked Green Hornet, with his partner Kato, to fight the racketeers the law can''t touch. George W. Trendle and Fran Striker created the series at WXYZ Detroit in 1936, and it ran until 1952.',
 'Newspaper publisher Britt Reid becomes the masked Green Hornet, with his partner Kato, to fight the racketeers the law can''t touch. It ran from 1936 to 1952.'),
('i-love-a-mystery',
 'Carlton E. Morse''s serial followed Jack, Doc and Reggie of the A-1 Detective Agency into jungles, ghost towns and haunted mansions. It ran on NBC and CBS from 1939 to 1944, and a New York revival was heard on Mutual from 1949 to 1952.',
 'Carlton E. Morse''s serial followed Jack, Doc and Reggie of the A-1 Detective Agency into jungles, ghost towns and haunted mansions, on NBC and CBS from 1939 to 1944.'),
('johnny-dollar',
 'Insurance investigator Johnny Dollar tracked frauds and killers across the country on his "action-packed expense account". Six actors, Bob Bailey the best known, played him on CBS from 1949 to 1962, when the series closed radio''s golden age.',
 'Insurance investigator Johnny Dollar tracked frauds and killers on his "action-packed expense account". Six actors, Bob Bailey the best known, played him on CBS from 1949 to 1962.'),
('meet-miss-sherlock',
 'Sondra Gair played Jane Sherlock, an amateur detective with a famous name and a talent for finding trouble, helped by her attorney friend Peter Blossom. CBS broadcast the light mystery series, with scripts by E. Jack Neuman, in 1946.',
 'Sondra Gair played Jane Sherlock, an amateur detective with a famous name and a talent for finding trouble, in this light CBS mystery series of 1946.'),
('mm-north',
 'Publisher Jerry North and his wife Pam, an ordinary Greenwich Village couple, stumble onto a murder nearly every week. Based on Frances and Richard Lockridge''s books, it ran from 1942 to 1955, with Joseph Curtin and Alice Frost starring.',
 'Publisher Jerry North and his wife Pam, an ordinary Greenwich Village couple, stumble onto a murder nearly every week. Joseph Curtin and Alice Frost starred. It ran from 1942 to 1955.'),
('mr-chameleon',
 'Karl Swenson played the man of many faces, a police detective who put on a new disguise in each story to trap a killer, while listeners were always in on the trick. Frank Butler was his partner Dave Arnold. CBS ran it from 1948 to 1953.',
 'Karl Swenson played a police detective who put on a new disguise in each story to trap a killer, while listeners were always in on the trick. CBS ran it from 1948 to 1953.'),
('murder-by-experts',
 'John Dickson Carr was the first host of this Mutual series, followed by Brett Halliday and Alfred Hitchcock. Each half hour dramatized a story picked by a leading crime writer. Robert Arthur and David Kogan produced it from 1949 to 1951.',
 'Each half hour dramatized a story picked by a leading crime writer. John Dickson Carr was the first host of this Mutual series, which ran from 1949 to 1951.'),
('nick-carter-master-detective',
 'Lon Clark starred for all twelve years as the sleuth from the old dime novels, with Helen Choate and then Charlotte Manson as his assistant Patsy and John Kane as reporter Scubby Wilson. Mutual carried the series from 1943 to 1955.',
 'Lon Clark starred for all twelve years as the sleuth from the old dime novels, with Helen Choate and then Charlotte Manson as his assistant Patsy, on Mutual from 1943 to 1955.'),
('pat-novak',
 'Jack Webb starred as Pat Novak, a waterfront man for hire in San Francisco who keeps landing in murder cases, with Raymond Burr as his nemesis Inspector Hellman on ABC in 1949. Richard L. Breen wrote the hard-boiled scripts.',
 'Jack Webb starred as Pat Novak, a waterfront man for hire in San Francisco who keeps landing in murder cases. Richard L. Breen wrote the hard-boiled scripts.'),
('paul-temple',
 'Francis Durbridge''s crime writer Paul Temple and his wife Steve untangled mysteries in BBC serials produced by Martyn C. Webster from 1938 to 1968. Peter Coke and Marjorie Westbury are the best remembered of the pairs who played them.',
 'Francis Durbridge''s crime writer Paul Temple and his wife Steve untangled mysteries in BBC serials from 1938 to 1968. Peter Coke and Marjorie Westbury are the best remembered pair.'),
('philo-vance',
 'S. S. Van Dine''s stylish New York sleuth was played by José Ferrer on NBC in the summer of 1945. Jackson Beck took over for the syndicated Ziv series of 1948 to 1950, with Joan Alexander as his secretary Ellen Deering.',
 'S. S. Van Dine''s stylish New York sleuth was played by José Ferrer on NBC in the summer of 1945, then by Jackson Beck in the syndicated series of 1948 to 1950.'),
('rocky-fortune',
 'Frank Sinatra took this NBC series just before his film comeback in From Here to Eternity won him an Oscar. George Lefferts and Ernest Kinoy wrote the scripts, which put him in a new job, and new danger, each week in 1953-54.',
 'Frank Sinatra starred as Rocky Fortune, who found a new job, and new danger, each week in this NBC series of 1953-54, just before his film comeback won him an Oscar.'),
('rogues-gallery',
 'Dick Powell first tried on his tough-guy voice as Richard Rogue, who met his alter ego Eugor each time he was knocked cold. Barry Sullivan, Chester Morris and Paul Stewart played the detective later in the show''s on-and-off run of 1945 to 1951.',
 'Dick Powell first tried on his tough-guy voice as Richard Rogue, who met his alter ego Eugor each time he was knocked cold. The show ran on and off from 1945 to 1951.'),
('sam-spade',
 'Howard Duff starred as Dashiell Hammett''s San Francisco private eye, dictating each case to his secretary Effie (Lurene Tuttle). The witty series ran from 1946 to 1951, its last season with Steve Dunne after the blacklist.',
 'Howard Duff, then Steve Dunne, played Dashiell Hammett''s San Francisco private eye, dictating each case to his secretary Effie (Lurene Tuttle) in this witty series of 1946 to 1951.'),
('secrets-of-scotland-yard',
 'Percy Hoskins, a crime reporter, was host of this syndicated British series, which acted out real cases from the police files. It was heard in Africa and Canada around 1950 and on Mutual in the United States in 1957-58.',
 'Crime reporter Percy Hoskins was host of this syndicated British series, which acted out real cases from the police files. Mutual carried it in the United States in 1957-58.'),
('sherlock-holmes',
 'Basil Rathbone and Nigel Bruce brought their film Holmes and Watson to radio from 1939, with Tom Conway replacing Rathbone in 1946. Scripts by Edith Meiser, then Denis Green and Anthony Boucher, kept it on the air until 1950.',
 'Basil Rathbone and Nigel Bruce brought their film Holmes and Watson to radio in 1939. Tom Conway replaced Rathbone in 1946, and the series stayed on the air until 1950.'),
('the-saint',
 'Leslie Charteris''s gentleman adventurer Simon Templar came to American radio in 1945, with Vincent Price the best known of his voices. British productions followed, including a BBC series as late as 1995.',
 'Leslie Charteris''s gentleman adventurer Simon Templar came to American radio in 1945, with Vincent Price the best known of his voices.'),
('the-shadow',
 '"Who knows what evil lurks in the hearts of men? The Shadow knows!" Wealthy Lamont Cranston clouds men''s minds to fight crime with Margo Lane at his side. Orson Welles was the first radio Shadow in 1937, and the series ran on Mutual until 1954.',
 'Wealthy Lamont Cranston clouds men''s minds to fight crime, with Margo Lane at his side. Orson Welles was the first radio Shadow in 1937, and the series ran on Mutual until 1954.'),
('this-is-your-fbi',
 'J. Edgar Hoover himself praised this ABC crime series, produced by Jerry Devine from Bureau files and sponsored throughout by Equitable Life. Stacy Harris played Special Agent Jim Taylor in the Hollywood years, up to the last show in 1953.',
 'J. Edgar Hoover himself praised this ABC crime series, made from Bureau files. Stacy Harris played Special Agent Jim Taylor in the Hollywood years, up to the last show in 1953.'),
('whisperer',
 'Carleton Young starred as Philip Gault, who passed the crime syndicate''s orders along in a whisper while secretly working against it. Betty Moran was nurse Ellen Norris in this 13-week NBC summer series of 1951.',
 'Carleton Young starred as Philip Gault, who passed the crime syndicate''s orders along in a whisper while secretly working against it, in this NBC summer series of 1951.'),
('whitehall-1212',
 'Wyllis Cooper, the creator of Lights Out, wrote and directed these true cases for NBC in 1951-52, each built around an object from the museum. The title was Scotland Yard''s telephone number, and Percy Hoskins of the Daily Express did the research.',
 'Wyllis Cooper, the creator of Lights Out, wrote and directed these true Scotland Yard cases for NBC in 1951-52, each built around an object from its museum.');

with changed as (
  update crv.show s
     set description = concat_ws(E'\n\n', v.was, nullif(btrim(s.description), '')), summary = v.now
    from _v v where s.slug = v.slug and s.is_active and s.summary = v.was
  returning s.slug)
select crv.queue_rebuild('show', slug, 'V0141 summary trimmed') from changed;

do $$ declare bad text; begin
  select string_agg(v.slug, ', ' order by v.slug) into bad from _v v left join crv.show s on s.slug = v.slug and s.is_active
   where s.summary is distinct from v.now or length(s.summary) > 200
      or split_part(s.description, E'\n\n', 1) is distinct from v.was;
  if bad is not null then raise exception 'summary not trimmed (missing show, or edited since 2026-12-30): %', bad; end if;
end $$;

commit;
