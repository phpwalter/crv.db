# crv.db

PostgreSQL database for the **Classic Radio Vault**: schema, stored procedures/functions, migrations and seed data.

The full architecture is in [crv.gen/docs/ARCHITECTURE.md](https://github.com/phpwalter/crv.gen/blob/main/docs/ARCHITECTURE.md).

## Database

- Database `crv`, encoding **UTF-8**, schema `crv`. Every object name in SQL is written with the `crv.` prefix.
- Fully relational: shows → sequentially numbered episodes (no seasons); one `person` record per person, with aliases pointing back to it; per-episode roles (writer, director, actors and the characters they play).

## Conventions

- **Audit columns on every table:** `is_active`, `created_at`, `created_by`, `modified_at`, `modified_by`. `created_by` and `modified_by` reference the app user table.
- **No hard deletes.** "Delete" means `is_active = false`. One exception: old curator applications (V0137), as the privacy policy promises.
- **Nothing links to a hidden record.** Lists, search, totals and links return only active records on visible shows (`is_active` and `is_published`), and leave out people whose only shows are hidden (`crv.hidden_person_v`). New read functions follow the same rule (V0145).
- **No direct table access** for applications. `crv.api` and `crv.gen` connect as roles that can only `EXECUTE` functions/procedures. Admin logons are the only exception.
- Functions (`crv.fn_*`) read. Procedures (`crv.sp_*`) write. Every write procedure takes the acting user's id.
- Write procedures add the affected pages to the rebuild queue, which `crv.gen` processes.
- Curator permissions (user ↔ show) are checked inside the write procedures.

## Research

How episode logs, cast and crew, characters and people are researched and loaded: sources, filters,
matching rules and the migration workflow. See [docs/RESEARCH.md](docs/RESEARCH.md).

## Layout

```
docs/           RESEARCH.md: how shows are researched
migrations/     ordered, never edited after commit: V0001__description.sql, V0002__…
functions/      read functions (one file per function, re-runnable CREATE OR REPLACE)
procedures/     write procedures (one file per procedure, re-runnable)
views/          internal views used by functions
roles/          role and grant scripts (crv_api, crv_gen, admin)
seeds/          reference data (genres, role types, …)
scripts/        helper scripts (apply migrations, reload routines)
```

Files in `migrations/` change table structure or data and run once, in order. They cannot rebuild the database on their own: the first one expects the main tables, and V0110 to V0127 need people that V0129 adds. Restore a backup instead. Files in `functions/` and `procedures/` can be re-run at any time.
