-- V0096: the people side of the research store (Walter, 2026-12-21: an agent that works down the people and finds
-- what is missing; no images: portraits are a separate process).
--
--   research.person_search  one row per person searched: when, how, the outcome and the best candidate, so nobody
--                           searches the same person twice for nothing
--   research.person_fact    each fact a source gives about a person (born, died, birth name, places, identifiers,
--                           occupation), with its source, saved copy, the candidate it came from and its status
--
-- Facts are voted like episode facts (RESEARCH.md 10.4); accepted facts are loaded into crv.person and
-- crv.person_identifier by generated migrations. Safe to run more than once.

begin;

create table if not exists research.person_search (
  person_id    bigint primary key references crv.person,
  searched_at  timestamptz not null,
  method       text not null,
  outcome      text not null check (outcome in ('matched', 'doubtful', 'none', 'skipped')),
  candidate    text,
  score        numeric(4, 3),
  evidence     text,
  candidates   jsonb not null default '[]'
);
comment on column research.person_search.outcome is 'matched = one candidate proven to be this person; doubtful = needs an agent or Walter; none = nothing found (search again only when a new source appears).';

create table if not exists research.person_fact (
  fact_id      bigint generated always as identity primary key,
  person_id    bigint not null references crv.person,
  field        text not null check (field in ('born', 'died', 'birth_name', 'birthplace', 'deathplace', 'occupation',
                                              'given_name', 'middle_name', 'family_name', 'suffix', 'alias', 'identifier', 'note')),
  value        text not null,
  precision    text check (precision in ('day', 'month', 'year')),
  qualifier    text,
  source_id    bigint not null references research.source,
  snapshot_id  bigint references research.snapshot,
  candidate    text,
  status       text not null default 'candidate' check (status in ('candidate', 'accepted', 'rejected', 'contested', 'loaded')),
  note         text,
  created_at   timestamptz not null default now(),
  unique (person_id, field, value, qualifier, source_id)
);
comment on column research.person_fact.qualifier is 'For identifiers: the crv.external_source code (imdb, wikidata, wikipedia, viaf, loc, ibdb, discogs, findagrave).';

create index if not exists person_fact_person_idx on research.person_fact (person_id);

alter table research.person_search owner to crv_owner;
alter table research.person_fact owner to crv_owner;

do $$ begin
  if (select count(*) from pg_tables where schemaname = 'research' and tablename in ('person_search', 'person_fact')) <> 2 then
    raise exception 'V0096: tables missing';
  end if;
end $$;

commit;
