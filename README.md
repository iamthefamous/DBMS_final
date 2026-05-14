# DBMS Final Project

PostgreSQL-backed database project for DBMS Course (COMP 2006 N).

## Requirements

- PostgreSQL 15 or later
- `psql`
- `pg_restore` if restoring from a custom-format `.backup` dump

No PostgreSQL extensions are required by the SQL scripts.

## Restore From Database Dump

If the submission contains a plain SQL dump:

```bash
createdb dbms_final
psql -d dbms_final -f dump.sql
```

If the submission contains a custom-format PostgreSQL backup:

```bash
createdb dbms_final
pg_restore -d dbms_final dump.backup
```

After restore, connect to the database:

```bash
psql -d dbms_final
```

## Build From SQL Scripts

The project SQL files are in the `sql/` folder. Run them in this order on an empty
database:

```bash
psql -d dbms_final -f sql/schema.sql
psql -d dbms_final -f sql/constraints.sql
psql -d dbms_final -f sql/indexes.sql
psql -d dbms_final -f sql/seed.sql
psql -d dbms_final -f sql/views.sql
psql -d dbms_final -f sql/roles.sql
psql -d dbms_final -f sql/queries.sql
psql -d dbms_final -f sql/transactions.sql
```

The scripts use unqualified table names and do not require a custom application
schema prefix.

## Create A New Dump

Plain SQL dump:

```bash
pg_dump -d dbms_final --clean --if-exists > dump.sql
```

Custom-format backup:

```bash
pg_dump -d dbms_final -Fc > dump.backup
```

## Project Files

- `DBMS final project info.pdf` - project requirements
- `ERD.png` - entity relationship diagram
- `sql/` - SQL scripts for schema, constraints, seed data, indexes, views, roles, queries, and transactions
- `migrations/` - existing migration code used to derive the schema
