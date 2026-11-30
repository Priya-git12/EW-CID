# PostgreSQL scripts

These scripts implement the relational design in `docs/ER_DIAGRAM.md` and `docs/ARCHITECTURE.md`. They do not create a database, install PostgreSQL, add fabricated records or connect to MongoDB.

The schema uses identity columns and requires PostgreSQL 10 or later. PostgreSQL 19.0 is installed in this environment at `C:\Program Files\PostgreSQL\19`; `psql.exe` is not on `PATH`, so use its full path in PowerShell:

```powershell
$psql = 'C:\Program Files\PostgreSQL\19\bin\psql.exe'
$createdb = 'C:\Program Files\PostgreSQL\19\bin\createdb.exe'
```

## Create the database

After PostgreSQL is installed and its local server is running, create the project database once:

```powershell
& $createdb -W -h localhost -U postgres ewcid
```

`createdb` prompts for the PostgreSQL password; do not put it in this file or in a command argument. If the `createdb` utility is unavailable, connect to the maintenance database with `psql` and run `CREATE DATABASE ewcid;` once.

## Execution order

Run each setup file separately from the project root and stop if any command fails:

1. `database/schema/001_create_tables.sql` — create tables, keys and row-level constraints.
2. `database/schema/002_create_indexes.sql` — create supporting indexes.
3. `database/views/001_analytical_views.sql` — create read-only analytical views.
4. `database/triggers/000_no_triggers_required.sql` — documentation-only no-op; derived statistics are exposed by a view, so a trigger is not justified.
5. `database/seed_data/000_no_seed_data.sql` — transaction-only no-op; no unverified sample data is inserted.
6. `database/queries/003_integrity_tests.sql` — synthetic checks run inside a transaction and rolled back.
7. `database/queries/001_examples.sql` — optional read-only demonstrations after setup.
8. `database/queries/002_verify_installation.sql` — optional read-only catalog checks.

Example in Windows PowerShell (replace `your_role` and `your_database` with values configured locally):

```powershell
& $psql -W -h localhost -U your_role -d your_database -v ON_ERROR_STOP=1 -f .\database\schema\001_create_tables.sql
& $psql -W -h localhost -U your_role -d your_database -v ON_ERROR_STOP=1 -f .\database\schema\002_create_indexes.sql
& $psql -W -h localhost -U your_role -d your_database -v ON_ERROR_STOP=1 -f .\database\views\001_analytical_views.sql
& $psql -W -h localhost -U your_role -d your_database -v ON_ERROR_STOP=1 -f .\database\triggers\000_no_triggers_required.sql
& $psql -W -h localhost -U your_role -d your_database -v ON_ERROR_STOP=1 -f .\database\seed_data\000_no_seed_data.sql
& $psql -W -h localhost -U your_role -d your_database -v ON_ERROR_STOP=1 -f .\database\queries\003_integrity_tests.sql
& $psql -W -h localhost -U your_role -d your_database -v ON_ERROR_STOP=1 -f .\database\queries\001_examples.sql
& $psql -W -h localhost -U your_role -d your_database -v ON_ERROR_STOP=1 -f .\database\queries\002_verify_installation.sql
```

Each DDL script uses a transaction. If a command fails, `ON_ERROR_STOP=1` stops `psql`; PostgreSQL rolls back the failed script's open transaction. Do not use a destructive reset script to recover.

`CREATE TABLE IF NOT EXISTS` and `CREATE INDEX IF NOT EXISTS` make reruns safe only when existing definitions match. They do not repair schema drift. Compare `002_verify_installation.sql` and the table definitions before applying changes to an existing database.

## Constraint and design notes

- Foreign keys use `ON DELETE RESTRICT` so referenced records are not silently removed.
- Primary keys enforce uniqueness on entity identifiers and junction-table tuples. The exact `(warrior_id, alias)` pair is also unique; source variants may still be attached as separate `FACT_SOURCES` rows.
- Known encounter/deployment days are limited to 1–18. Unknown days remain `NULL`.
- `FACT_SOURCES` uses nullable, entity-specific foreign keys and a `CHECK` requiring exactly one target. Composite junction targets must have all key parts populated together.
- Current Astra ownership is not stored separately. No “current owner” view is provided until the ownership time and NULL-boundary rules are approved.
- No trigger maintains mortality or kill statistics. `v_confirmed_victim_attribution_counts` derives a count from records marked `CONFIRMED`; `troop_strength` is derived in a view and is `NULL` when any component count is unknown.
- `003_integrity_tests.sql` inserts only clearly marked synthetic test records and ends with `ROLLBACK`; it does not add project/epic data.
- Example queries are read-only and do not provide data fixtures. The source lookup example uses a placeholder entity ID and returns no rows unless matching records exist.
