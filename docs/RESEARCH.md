# Researching radio shows

How research for Classic Radio Vault is done: episode logs, cast and crew, characters and people.
Follow it for every show, every time. When this guide and a request from Walter differ, the request wins;
when a rule here turns out wrong, fix the rule here in the same change.

## 1. Standing rules

- **The database changes only through migrations** in `crv.db/migrations`, applied with `psql` as admin.
  Tools and the generator read and write through the API with keys; nothing else connects to the database.
- **Nothing is hard-deleted.** Records are switched off (`is_active = false`). Hard deletes only when Walter asks.
- **Images are never altered.** Portraits and art may be renamed or converted losslessly to WebP; never cropped,
  resized, retouched or recompressed.
- **New people and merges go to Walter as a list** unless he has said to load. When he has, load, then report
  every merge and every doubtful case.
- **Misspellings are not kept as aliases.** Real names a person was billed under are: a stage name, a
  nickname ("Ed Begley" for Edward James Begley Sr.), a married or earlier name.
- **Re-productions get their own episode numbers; plain repeats do not.** Auditions and pilots are unnumbered.
- **Conflicts are flagged for review**, never settled silently.
- **Each task is its own branch**, with a pull request merged to `main` once the migration is applied, so `main`
  always matches the database.

## 2. Before starting

1. **Read the show's current state** in the database: episodes, episode credits, show credits, characters,
   format, first and last air dates, and genres. Count only active genre links (`show_genre.is_active`).
2. **Decide the level of the work:**
   - A show with an episode log gets credits on its episodes.
   - A show without one gets show-level credits; per-episode credits wait for the log.
   - A show that already has its cast by episode is left alone unless Walter asks.
3. **Write down the show's broadcast range and its RadioGOLDINdex program names.** They are the filters for
   everything that follows.

## 3. Sources, in order of trust

| Source | Use it for | Watch out for |
|---|---|---|
| Walter's own collection (`D:\OTR\…`) | **What survives and what is in the collection, only** (Walter, 2026-12-21). Never a date or title vote | File names are often wrong: misdated, mistitled, filed under the wrong show |
| **RadioGOLDINdex** (J. David Goldin, UMKC): POST `https://radiogoldin.library.umkc.edu/Home/radioGoldIndexSearch`, form fields `programName`, `count` (100), `pageNo`, `sortby` | Who was in each logged recording, with role tags (writer, director, announcer…); sometimes the character ("as Miss Duffy") | Other programs sharing the search words (Casey Stengel under "Casey"); TV soundtracks (Superman 1952–58); foreign productions of the same scripts (Australian Inner Sanctum, Dangerous Assignment, Fat Man); untagged crew; garbled entries; characters listed as performers; placeholder names ("George Spelvin") |
| **Wikipedia** (API: `action=query&list=search`, then `action=parse&prop=wikitext`) | Who played which character, dates of cast changes, creators, writers | Articles that mostly cover the TV or film version; rate limits (HTTP 429: wait and retry slowly, one request at a time with pauses); disambiguation pages |
| Published logs (Haendiges, Novak/Torres, OTRR), BBC release credits | Episode lists, the star of a lost episode, full casts of BBC productions | Logs disagree on dates and titles; record the source of each value |
| Reference works for people (Handbook of Texas, obituaries, Wikidata) | Full names, birth and death dates | Same-name people from other fields |
| Documented radio history Claude already knows | Gaps no source above fills, only for well-known facts (the four Green Hornets, Johnny Dollar's six leads) | Say in the report which facts came this way, so Walter can check them |

Not used as sources: forums, social-media answers, AI-written summary pages, and any page that cannot say
where its facts came from. A source Walter supplies is used as given and named in the migration.

Keep the raw downloads: `crv.assets/_reports/<topic>/` holds the fetched wikitext, the RadioGOLDINdex JSON and
the working scripts' output, so any credit can be traced back.

## 4. Filtering RadioGOLDINdex

1. **Program names:** keep only the names that are this show, listed per show.
2. **Dates:** keep records inside the show's broadcast range. A record with no date is kept only under the
   show's own program name.
3. **Radio only:** drop TV soundtracks and productions in other countries.
4. **Not people:** drop vocal groups, orchestras without a named leader, sponsors' commercial spokesmen,
   engineers, characters listed as performers, and placeholder names. Resolve a placeholder to the real
   person when a source says who it was ("George Spelvin" was Wendell Holmes as Dr. Watson, 1948–49).
   "X and His Orchestra" becomes X, role Music.
5. **Cast or crew, by the record's tags:**
   - **Crew only:** tagged crew (writer, director, producer…) in at least 80% of their records, and announcer
     or host in under 20%.
   - **Stray tags:** drop a writer tag that appears only once or twice on a cast member, and a director,
     producer, adapter or sound-effects tag that appears three times or fewer. Jeff Chandler is not an
     Our Miss Brooks writer.
   - **Creators:** a creator of the source character is an Original Author (Harold Gray, Lester Dent,
     Edgar Rice Burroughs, Dashiell Hammett). A creator of the radio series is a Writer, noted
     "created the series".

## 5. Roles

| Role | Who gets it |
|---|---|
| Actor | Every performer, regulars and guests alike |
| Host, Narrator, Announcer | As billed. Announcers who also play a part get both credits |
| Music | Orchestra leaders, conductors, organists, composers, singers (noted "singer") |
| Writer, Adapted by, Director, Producer, Sound Effects | As tagged or as the source names them |
| Original Author | The author of the work or character the show is based on |

Engineers and sponsors are not credited.

## 6. Characters, dates and notes

- **Characters:** assign a character only when a source names it. A performer with no named character gets a
  credit without one; never guess a part.
- **One credit per person per role per show.** Several characters go into that credit's note:
  "As The Old-Timer, Wallace Wimple, Horatio K. Boomer".
- **Dates:**
  - Use the start and end date fields only when a source gives a day.
  - Put a year or month in the note ("from 1950", "1943–46").
  - Never use RadioGOLDINdex's first and last recording dates as a credit's dates.
- **Note wording:** "As Character; short fact; heard in N recordings logged by RadioGOLDINdex (YYYY–YYYY)".
  Crew credits say "credited in …" instead of "heard in …".
- **Episode logs:** match recordings to episodes by date (within a day) and title. Copied cast lists across a
  re-produced pair are a known trap. Each production keeps only its own notes; Escape #30 and #31 carried each
  other's "Signature voice" notes until V0037.

## 7. Matching names to people

Check every name against the people on file, including aliases. Export the current list first; it changes
with every batch.

1. **Exact** name or alias: the same person.
2. **Same person, written differently:**
   - Nicknames: Hal = Harold, Bill = William, Bob = Robert, Ted = Edward or Theodore, and so on.
   - Spacing: "Rosemary De Camp" = Rosemary DeCamp.
   - Never treat Jack as John: "John Miller" is not Jack Miller.
3. **Close spellings:** a similarity of 0.86 or more with the same surname initial counts as close.
   - Merge only when the context agrees: same era, same kind of work, same shows.
   - Leave the rest as separate people and list them for Walter.
   - Similar new names within a batch are kept apart unless certain (Bob Hite and Bob White are different people).
4. **Same name, different person:** a second record with its own slug and a note saying who it is.
   - The Superman producer Robert Maxwell (died 1971) is not the CBS Radio Mystery Theater actor.
   - Dick Powell the actor is not Richard Powell the writer.
5. **A person on file under a nickname:** when Walter gives the full name, rename the existing record and keep
   the billed name as an alias (Dickie Jones → Richard Percy Jones Jr.). Never create a second record. The slug
   and image folder stay.
6. **Duplicates found later:** keep the record with the credits. Move the other's portrait to it, image files
   included, renamed only. Switch the duplicate off; its page is removed by the next full build.

## 8. Making the change

1. **Working files and reviews:** scripts and output go in `crv.assets/_reports/<topic>/`. Before loading, or
   when Walter wants to review, produce two CSVs:
   - **People:** new people, merges, doubtful pairs.
   - **Credits:** show, billing, person, role, character, dates, note, recordings, sources.
2. **The migration:**
   - One per batch, generated from the data.
   - It must be safe to run twice: insert only what is missing, and match people by slug or name, not by id.
   - It ends with a check that raises an error if any credit failed to load.
   - Its header names the sources and every judgment call.
3. **Apply it:**
   1. Rehearse the migration in a transaction that rolls back.
   2. Run it.
   3. Run it again; the second run must change nothing.
   4. Check a sample through the API.
4. **Publish:**
   1. Branch, pull request, merge to `main`.
   2. Rebuild the affected pages (`shows <slugs>`, `people <slugs>`), or run a full build when people were
      added or switched off.
   3. Fetch a page or two from the preview to confirm.
5. **Portraits:** go through `new_people.ps1` with files named `family.given.png`. For a person on file under
   a different name, name the file to match a name or alias already on file.

## 9. Reporting back

Report in this order:
- **What went in:** credits, new people, characters, each with counts.
- **What was left out, and why:** other productions, TV, groups.
- **Every merge.**
- **Every name or credit that rests on Claude's own knowledge.**
- **Doubtful pairs kept apart.**
- **Open questions, as specific decisions Walter can answer in a word.**

## 10. The research pipeline: shows without a log

Walter, 2026-12-21. Every show without an episode log is researched this way, genre by genre.

### 10.1 Order and scope

- **Genre by genre**, each show under its **primary genre** (one genre per show, recorded in `research.study.genre_id`).
- **Alphabetical** within a genre, ignoring a leading "The", "A" or "An".
- **Scope:** shows with no log, and shows whose log is thin (well under the known episode count).
- **A genre loads into the site when all of its shows have passed the quality gate (10.8).**

### 10.2 Show boundaries first

Before any voting, write down what the show is: its runs (network, years, days and times, sponsor), revivals,
title changes, syndicated versions and other-country productions. Each run gets a `run_label`. Sources that cover
different runs do not disagree; they describe different things.

### 10.3 Find sources, register them, keep copies

- Search **by type**, beyond the usual sites:
  - **broadcast-era:** newspaper radio listings (Library of Congress, Fultonhistory, Google News Archive, paid
    archives where Walter has access), network program logs, dated scripts, library and archive collections;
  - **reference books:** Dunning, *On the Air*; Martin Grams' show histories; Swartz & Reinehr;
  - **logs:** RadioGOLDINdex, Jerry Haendiges, Digital Deli, OTRR, otrsite.com, fan logs that name their sources;
  - **encyclopedias and podcasts:** Wikipedia, The Great Detectives of Old Time Radio;
  - **Walter's collection** (survival only).
- **Register every source** in `research.source`: kind, weight, family, URL, what it is derived from.
- **Save a copy** of every page or file fetched in crv.research `snapshots/<show>/<source>/` and register it in
  `research.snapshot`. A vote that cannot be traced to a saved copy does not count.

### 10.4 Votes

Votes are **per fact**: an episode's existence, date, title and survival are voted separately.

| Kind | Weight | Examples |
|---|---|---|
| broadcast | 4 | newspaper listings, network logs, dated scripts |
| reference | 3 | Dunning, Grams, Swartz & Reinehr |
| log, encyclopedia, podcast | 2 | RadioGOLDINdex, Haendiges, Digital Deli, OTRR, Wikipedia, The Great Detectives |
| other | 1 | a fan log that names its sources |
| collection | 0 | Walter's files: survival only |

- **Independence:** sources that copy one another share a `family` and cast **one** vote between them (the heaviest
  member's). Most MP3-set logs descend from RadioGOLDINdex; list them in its family unless they show their own sources.
- **The heaviest total wins.** A date that wins on weight but differs from the runner-up by more than a day, or a
  title that differs in more than spelling and capitals, is **contested** and goes on the review list with every
  answer and its sources.
- **Confidence** per fact: `agreed` (no dissent), `majority`, `contested`, `single-source`.
- **Losing answers are kept** in `research.episode.dissent`; a losing title becomes an alternate title when loaded
  if it was really used (not a misspelling).
- A source we doubt does not get its weight cut silently: lower its `weight` in the register with a note.

### 10.5 Lining up episodes across sources

Votes are counted only after every source's episodes are lined up (`research.alignment`):

1. Same run, air dates within 3 days, and titles alike (similarity 0.8 or more): `date+title`.
2. Same run, same date, one title missing or generic: `date`.
3. Titles alike, dates missing or more than 3 days apart: `title`, **doubtful**.
4. A run of episodes in the same order between two matched anchors: `sequence`.

A doubtful line-up is flagged, not voted on, until it is confirmed.

### 10.6 Numbering

Numbers are not voted on: compilers invent them. Once the log is resolved, episodes are numbered **in broadcast
order within the show**, re-productions numbered, repeats, auditions and pilots not (section 1). A show whose
established numbering is widely used (a show's own on-air numbers, a canonical log Walter names) keeps it, recorded
in the study notes.

### 10.7 People

- Every name exactly as a source wrote it goes into `research.name_variant`, tied to a person, or marked
  `new`, `kept-apart` or `doubtful`, with the evidence. Matching follows section 7.
- **New people with a clear source** (a credited name with a role) are loaded; possible duplicates, spelling
  variants and conflicts go on the review list (Walter, 2026-12-21).
- Misspellings stay in `research.name_variant` and never become crv aliases.
- Credits are voted like episode facts: who played which part, and between which dates.

### 10.8 Stored for later use, and the quality gate

For each show, crv.research holds `shows/<slug>/`:

- `dossier.md`: runs and boundaries, sources found and their families, coverage (episodes with two or more
  independent sources), contested facts, what is still unknown;
- `log.tsv`: the resolved log, every field with its confidence;
- `credits.tsv` and `names.tsv`: the resolved cast and crew, and every name variant.

A show passes the gate when its dossier exists, every contested fact has an answer from Walter or a stated
default, and its line-ups have no unconfirmed doubtful entries. Then its log is loaded by migration, linked back
through `research.episode.crv_episode_id`.

### 10.9 Agents and scripts

- **Scripts do the rule work**: fetching (on Walter's machine), extraction, line-up, voting, name matching and
  migration generation. They use no model time.
- **Agents do the judgment work**, one task each with a brief that points here: scouting sources for a show,
  writing an extractor for a new kind of source, settling contested cases, writing synopses. An agent writes its
  results to crv.research and returns a short summary, never the raw material.
- **Routine extraction and synopses can run on a smaller model**; conflicts, people and checks do not.
- **An independent check** by an agent that did not do the work samples each genre against the saved copies
  before it loads.
