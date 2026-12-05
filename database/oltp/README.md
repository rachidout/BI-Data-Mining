# AbsenceDB

These scripts create and validate the operational database on SQL Server.

## Run order

Run each script once, in order, from VS Code or another SQL Server client:

1. `01_create_database.sql` — creates `AbsenceDB` only if it does not exist.
2. `02_create_tables.sql` — creates the five `dbo` tables and their constraints. Run this only when those tables do not already exist.
3. `03_test_constraints.sql` — checks the expected primary-key, foreign-key, `CHECK`, and `NOT NULL` errors.

The test script runs inside a transaction and rolls back its fixture data. It should return 14 rows with `Resultat = PASS`; it does not seed persistent application data.

The setup scripts do not drop or reset databases or tables. If table creation reports that an object already exists, inspect the database before deciding how to proceed rather than dropping it.
