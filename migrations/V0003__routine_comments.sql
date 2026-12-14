-- V0003: a COMMENT on every routine in api, crv and migrate (73)
--
-- Shown by \df+ in psql and in pgAdmin's properties. Comments only: no
-- behaviour changes. Safe to run more than once.

begin;

-- ===========================================================================
-- api: what the website and tools call. SECURITY DEFINER; writers call
-- crv.require_user() first.
-- ===========================================================================

-- Read
comment on function api.list_shows() is
  'Every active show, by sort title: format, first/last aired, episodes produced, logged and on hand.';
comment on function api.show_detail(text) is
  'Full show record as JSON, finding the show by fuzzy title match. Wraps crv.show_detail.';
comment on function api.show_detail_by_id(bigint) is
  'Full show record as JSON by show_id: titles, genres, network runs, credits, characters. Wraps crv.show_detail_by_id.';
comment on function api.episode_detail(bigint) is
  'Full episode record as JSON: show, number, title, synopsis, release, arc, remakes, alternate titles, genres, crew, cast. Wraps crv.episode_detail.';
comment on function api.episode_characters(bigint) is
  'An episode''s characters as JSON, each with the people who played them. Wraps crv.episode_characters.';
comment on function api.character_detail(bigint) is
  'A show character as JSON: aliases, who played it (episode counts, first/last), every appearance. Wraps crv.character_detail.';
comment on function api.person_detail(text) is
  'Full person record as JSON, finding the person by fuzzy name match. Wraps crv.person_detail.';
comment on function api.person_detail_by_id(bigint) is
  'Full person record as JSON by person_id: names, dates, bio, aliases, links, portrait, credits. Wraps crv.person_detail_by_id.';
comment on function api.find_show(text, real) is
  'Fuzzy search of show titles and alternate titles; score 0-1, best match per show. Wraps crv.find_show.';
comment on function api.find_episode(text, text, real) is
  'Fuzzy search of episode titles and alternate titles, optionally within one show. Wraps crv.find_episode.';
comment on function api.find_person(text, real) is
  'Fuzzy search of person names and aliases; score 0-1, best match per person. Wraps crv.find_person.';
comment on function api.search_plots(text, text) is
  'Full-text search of episode synopses (web-search syntax), top 100 with highlighted snippets, optionally within one show. Wraps crv.search_plots.';
comment on function api.what_aired(text, date) is
  'What a show broadcast on a date (original or repeat); when nothing is logged, explains from the network runs. Wraps crv.what_aired.';

-- Portraits
comment on function api.match_person(text) is
  'Exact name match (via crv.name_key) on primary name, alias or merged name. One row per person; used by the portrait intake.';
comment on function api.find_image_by_checksum(text) is
  'Image(s) with this SHA-256, with owner; duplicate check before storing a file.';
comment on function api.add_person(text, text, text, text, text) is
  'Creates a person from given, middle, family, suffix; full, sort and folder names are set by the person_fill trigger. Requires a user.';
comment on function api.add_person_portrait(bigint, uuid, text, text, integer, integer, bigint, text, boolean, smallint, boolean, text, text) is
  'Stores an image and links it to a person. First portrait or make_primary becomes primary (old one demoted, order shifted); queues the person page. Requires a user.';
comment on function api.person_portraits(bigint) is
  'A person''s active portraits, primary first, then by sort order.';
comment on function api.replace_person_portrait(bigint, uuid, text, integer, integer, bigint, text, boolean, smallint, boolean, text) is
  'Puts a new picture on an existing image_id (same id, same link); old file name, size and checksum are added to image.notes. Optional make_primary. Queues the person page. Requires a user.';

-- Edit
comment on function api.save_character(bigint, bigint, text, text) is
  'Adds a show character (null id) or updates name and description of an active one; returns character_id. Requires a user.';
comment on function api.save_character_alias(bigint, bigint, text, text, text) is
  'Adds or updates a character''s other name with its alias type (default other); returns alias_id. Requires a user.';
comment on function api.save_episode_character(bigint, bigint, text, bigint, bigint, text, text) is
  'Adds or updates a character''s appearance in an episode: name used, character, alias, appearance type (default appears); returns episode_character_id. Requires a user.';
comment on function api.link_credit_character(bigint, bigint) is
  'Links a performing credit to the episode character played; returns the existing link if there is one. Requires a user.';
comment on function api.set_active(text, text, boolean) is
  'Deactivates or reactivates one record in an allowed crv table, by its key (the soft delete). Returns true if it changed. Requires a user.';
comment on function api.set_user(text) is
  'Sets crv.user_id for this transaction from an app user''s auth_subject (not the system user). Call before any write.';

-- ===========================================================================
-- crv: internal functions
-- ===========================================================================

comment on function crv.show_detail(text) is
  'Show detail JSON for the best fuzzy title match (crv.find_show).';
comment on function crv.show_detail_by_id(bigint) is
  'Builds the full show JSON: titles, genres, network runs, credits, characters, counts.';
comment on function crv.episode_detail(bigint) is
  'Builds the full episode JSON: show, number, title, synopsis, release, arc, remakes, alternate titles, genres, crew, cast.';
comment on function crv.episode_characters(bigint) is
  'Builds an episode''s character list JSON with the people who played each.';
comment on function crv.character_detail(bigint) is
  'Builds a character''s JSON: show, aliases, actors with episode counts and dates, appearances.';
comment on function crv.person_detail(text) is
  'Person detail JSON for the best fuzzy name match (crv.find_person).';
comment on function crv.person_detail_by_id(bigint) is
  'Builds the full person JSON: names, dates, bio, aliases, outside links, portrait, credit totals, show and episode credits.';
comment on function crv.find_show(text, real) is
  'Fuzzy title search: exact 1.0, prefix 0.9, word 0.8, else trigram similarity >= min; best per show.';
comment on function crv.find_episode(text, text, real) is
  'Fuzzy episode title search (titles and alternate titles), optionally within a show found by crv.find_show.';
comment on function crv.find_person(text, real) is
  'Fuzzy name search on primary names and aliases: exact 1.0, prefix 0.9, word 0.8, else trigram similarity >= min.';
comment on function crv.search_plots(text, text) is
  'Full-text synopsis search (search_tsv), ranked, 100 rows, with ts_headline snippets.';
comment on function crv.what_aired(text, date) is
  'Broadcasts of a show on a date; if none, explains from the network runs (off the air, other day, not logged).';
comment on function crv.merge_person(bigint, bigint, boolean, text) is
  'Merges person p_merge into p_keep: fills blanks, moves aliases, credits (combining duplicates), identifiers and images, records the merge, deactivates p_merge. Returns a JSON summary incl. image folders to move.';
comment on function crv.airing_should_be(bigint) is
  'For an episode''s auto-classified aired broadcasts: original (first airing, or first per feed within 7 days) or repeat. Hand-set originals win.';
comment on function crv.reclassify_airings(bigint) is
  'Applies crv.airing_should_be to an episode''s broadcasts.';
comment on function crv.citations_for(text, text) is
  'Active citations for one record (table + id) as JSON: source, type, author, url, field, locator, confidence.';
comment on function crv.queue_rebuild(text, text, text) is
  'Adds a page (entity + id) to crv.rebuild_queue unless one is already pending.';
comment on function crv.current_user_id() is
  'User id for audit columns: crv.user_id setting, or 1 (system) when unset.';
comment on function crv.require_user() is
  'Raises unless a real user (not system) is set for this transaction; returns the user id.';
comment on function crv.name_key(text) is
  'Matching key for names and titles: unaccented, lower case, non-alphanumerics to single spaces, trimmed.';
comment on function crv.slugify(text) is
  'URL slug: apostrophes dropped, then name_key with spaces as hyphens (O''Brien Pat -> obrien-pat).';
comment on function crv.sort_title(text) is
  'Moves a leading The, A or An to the end: The Shadow -> Shadow, The.';
comment on procedure crv.standardize_table(text) is
  'Adds the standard columns (is_active, created/modified at and by, user FKs) and the audit_stamp, no_delete and no_truncate triggers to a crv table.';

-- Trigger functions
comment on function crv.audit_stamp() is
  'Trigger: sets created/modified at and by on insert; on update keeps creation info and stamps modified_at/by.';
comment on function crv.block_delete() is
  'Trigger: refuses DELETE and TRUNCATE; records are deactivated (is_active = false) instead.';
comment on function crv.cascade_active() is
  'Trigger: deactivating a row deactivates its children (table/column pairs in the trigger args); reactivating restores only children switched off at the same moment.';
comment on function crv.person_set_folder() is
  'Trigger on person: builds full_name and sort_name from the name parts, date precisions, and a unique last-first folder_name on insert.';
comment on function crv.show_fill() is
  'Trigger on show: sort_title from title (unless set by hand), first/last aired precision.';
comment on function crv.episode_fill() is
  'Trigger on episode: release precision, sort_title from title, number_status unknown/confirmed from episode_number.';
comment on function crv.source_work_fill() is
  'Trigger on source_work: sort_title from title unless set by hand.';
comment on function crv.run_fill() is
  'Trigger on network runs: start/end date precision defaults to day, cleared when the date is empty.';
comment on function crv.broadcast_fill() is
  'Trigger on broadcast: airing type placeholder for auto classification, preempted has none, notes when a person sets it by hand; clears time zone without a time.';
comment on function crv.broadcast_reclassify() is
  'Trigger on broadcast (after): reclassifies originals and repeats for the episode(s) affected.';
comment on function crv.recording_marks_survival() is
  'Trigger on recording: an active recording marks its episode as surviving.';
comment on function crv.episode_survival_check() is
  'Trigger on episode: refuses marking an episode lost while it has active recordings.';
comment on function crv.check_episode_character() is
  'Trigger on episode_character: the character must belong to the episode''s show.';
comment on function crv.check_credit_character() is
  'Trigger on credit_character: the credit must be a performing role in the same episode as the character.';
comment on function crv.citation_check() is
  'Trigger on citation: the cited table, record and (optional) column must exist.';
comment on function crv.fisher_rubric_cbsrmt_only() is
  'Trigger on fisher_rubric: only CBS Radio Mystery Theater episodes can be scored.';

-- ===========================================================================
-- migrate: one-off import from crv_test_utf8 (drop when the move is done)
-- ===========================================================================

comment on procedure migrate.migrate_show(bigint, text) is
  'Copies one show from crv_test_utf8 with episodes, broadcasts, credits, people, sources and citations, deriving network runs; records old-to-new ids in migrate.id_map. Refuses a show already migrated.';
comment on function migrate.migrate_person(bigint) is
  'Copies one old person (splitting Jr./Sr. out of the last name) or returns the id already mapped.';
comment on function migrate.ensure_person(text) is
  'Finds a person by name or alias, else creates one from a plain name string (Jr./Sr. suffix, de/du/von/van/le family names).';
comment on procedure migrate.fix_narrators(bigint) is
  'For one show, turns actor credits whose only character is Narrator into narrator credits and drops the Narrator character link.';
comment on function migrate.clean_part(text) is
  'Name-part clean-up: periods to spaces, whitespace collapsed, empty to null.';
comment on function migrate.clean_title(text) is
  'Title clean-up: Unknown to null, "Title [The]" to "The Title", trimmed.';
comment on function migrate.map_role(text) is
  'Maps old credit role codes to crv roles (star/co_star/guest_star/supporting_cast -> actor, composer -> music).';
comment on function migrate.map_billing(text) is
  'Maps old credit role codes to crv billing (star, co_star, guest_star, supporting).';
comment on function migrate.source_names(text) is
  'Splits an old credit source_reference string into individual source names.';

commit;
