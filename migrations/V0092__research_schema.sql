-- V0092: the research store (Walter, 2026-12-21: research every show without a log, genre by genre;
-- "each source gets a vote"; keep full detail, the full log and every name variant for later use; store in both
-- files and the database).
--
-- The files repository (crv.research) is the record: raw snapshots, extracted rows, scripts. This schema mirrors it
-- so it can be queried and served through the API. Generated migrations load it, one per show and stage.
--
--   research.source          every source, with its kind, voting weight and family (sources that copy one another
--                            share a family and vote once)
--   research.snapshot        a saved copy of a fetched page or file (path inside crv.research)
--   research.study           one row per show researched: status, primary genre, show boundaries, dossier
--   research.source_episode  an episode as one source lists it (date, title, number, survival, raw note)
--   research.episode         the aligned episode: resolved values, votes, dissent, confidence; crv_episode_id once loaded
--   research.alignment       which research.episode each source_episode is
--   research.source_credit   a credit as one source gives it (name exactly as written)
--   research.name_variant    every name as written, tied to a person (or kept apart / doubtful), with the evidence
--   research.review          questions for Walter, with his answers
--
-- Voting rules are in crv.db/docs/RESEARCH.md. Walter's collection is evidence of survival only (weight 0 for
-- dates and titles). Safe to run more than once.

begin;

create schema if not exists research authorization crv_owner;
comment on schema research is 'Research store: sources, what each says, how they line up, the resolved values. See docs/RESEARCH.md.';

create table if not exists research.source (
  source_id    bigint generated always as identity primary key,
  source_key   text not null unique check (source_key ~ '^[a-z0-9][a-z0-9-]*$'),
  title        text not null,
  kind         text not null check (kind in ('broadcast', 'reference', 'log', 'encyclopedia', 'podcast', 'collection', 'other')),
  weight       smallint not null check (weight between 0 and 9),
  family       text not null,
  url          text,
  derived_from text,
  notes        text,
  is_active    boolean not null default true,
  created_at   timestamptz not null default now()
);
comment on column research.source.weight is 'Vote weight for dates and titles: broadcast 4, reference 3, log/encyclopedia/podcast 2, other 1, collection 0 (survival only).';
comment on column research.source.family is 'Sources that copy one another share a family; a family casts one vote (its heaviest member''s).';

create table if not exists research.snapshot (
  snapshot_id bigint generated always as identity primary key,
  source_id   bigint not null references research.source,
  show_id     bigint references crv.show,
  url         text,
  path        text not null unique,
  sha256      text check (sha256 ~ '^[0-9a-f]{64}$'),
  fetched_at  timestamptz not null
);

create table if not exists research.study (
  show_id        bigint primary key references crv.show,
  genre_id       bigint references crv.genre,
  status         text not null default 'queued' check (status in ('queued', 'scouted', 'extracted', 'resolved', 'reviewed', 'loaded')),
  boundaries     text,
  dossier_path   text,
  sources_found  integer,
  notes          text,
  updated_at     timestamptz not null default now()
);

create table if not exists research.source_episode (
  se_id              bigint generated always as identity primary key,
  source_id          bigint not null references research.source,
  show_id            bigint not null references crv.show,
  source_ref         text not null,
  run_label          text,
  air_date           date,
  air_date_precision text check (air_date_precision in ('day', 'month', 'year')),
  title              text,
  number             text,
  survives           boolean,
  note               text,
  snapshot_id        bigint references research.snapshot,
  unique (source_id, show_id, source_ref)
);
comment on column research.source_episode.note is 'The source''s own note, kept for research only; the site publishes our own wording.';

create table if not exists research.episode (
  re_id           bigint generated always as identity primary key,
  show_id         bigint not null references crv.show,
  episode_key     text not null,
  run_label       text,
  seq             integer not null,
  air_date        date,
  air_date_precision text,
  title           text,
  survives        boolean,
  confidence      jsonb not null default '{}',
  votes           jsonb not null default '{}',
  dissent         jsonb not null default '{}',
  status          text not null check (status in ('agreed', 'majority', 'contested', 'single-source')),
  crv_episode_id  bigint references crv.episode,
  unique (show_id, episode_key)
);

create table if not exists research.alignment (
  se_id    bigint primary key references research.source_episode,
  re_id    bigint not null references research.episode,
  method   text not null check (method in ('date+title', 'date', 'title', 'sequence', 'manual')),
  score    numeric(4, 3),
  doubtful boolean not null default false
);

create table if not exists research.source_credit (
  sc_id         bigint generated always as identity primary key,
  source_id     bigint not null references research.source,
  show_id       bigint not null references crv.show,
  se_id         bigint references research.source_episode,
  name_as_given text not null,
  role_as_given text,
  character     text,
  note          text,
  snapshot_id   bigint references research.snapshot,
  unique nulls not distinct (source_id, show_id, se_id, name_as_given, role_as_given, character)
);

create table if not exists research.name_variant (
  variant_id    bigint generated always as identity primary key,
  name_as_given text not null unique,
  person_id     bigint references crv.person,
  status        text not null check (status in ('same', 'new', 'kept-apart', 'doubtful')),
  evidence      text,
  decided_by    text check (decided_by in ('rule', 'walter', 'claude'))
);
comment on table research.name_variant is 'Every spelling, initial and nickname as written by a source. Misspellings live here, never as crv aliases.';

create table if not exists research.review (
  item_id     bigint generated always as identity primary key,
  show_id     bigint references crv.show,
  kind        text not null check (kind in ('fact', 'alignment', 'person', 'boundary', 'other')),
  item_key    text not null unique,
  question    text not null,
  options     text,
  answer      text,
  answered_at timestamptz
);

create index if not exists source_episode_show_idx on research.source_episode (show_id);
create index if not exists episode_show_idx on research.episode (show_id, seq);
create index if not exists source_credit_show_idx on research.source_credit (show_id);

do $$
declare t text;
begin
  for t in select tablename from pg_tables where schemaname = 'research' loop
    execute format('alter table research.%I owner to crv_owner', t);
  end loop;
end $$;
grant usage on schema research to crv_app;

do $$ begin
  if (select count(*) from pg_tables where schemaname = 'research') <> 9 then
    raise exception 'V0092: research tables missing';
  end if;
end $$;

commit;
