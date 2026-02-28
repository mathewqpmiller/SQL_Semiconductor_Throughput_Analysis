# SQL Folder Guide
### DB Dialect

PostgreSQL (recommended).
Primary schema definition lives in: `02_SQL/00_Schema/schema.sql`

### Purpose of This Folder

This directory contains all SQL used to:

- define the relational schema

- explore manufacturing datasets

- generate analytical tables/views for KPIs (throughput, downtime, cycle time)

### Run Order (Recommended)

1. Create tables (schema)

    - Run: `00_Schema/schema.sql`

2. Load data

    - Load CSVs from: `01_Data/01_Raw_Data/`

    - Method depends on your setup (psql \copy, pgAdmin import, Python load script, etc.)

3. Exploratory analysis

    - Run files in: `01_Exploratory/`

    - Goal: validate row counts, null rates, time ranges, and basic distributions.

4. Analytical / KPI SQL

    - Run files in: `02_Analytical/`

    - Goal: produce KPI-ready outputs (tables or views).

5. Canonical KPI Definition File:
    - `02_SQL/02_Analytical/views.sql`

6. GAP Validation / Data Integrity Checks:
   - `02_SQL/gap_validations.sql`
   - Purpose: Run lightweight validation queries to confirm known dataset gaps are resolved (timestamps, shifts, duplicates, etc.) before KPI builds and exports.
   - Usage: Execute manually after loading seed data; all queries should return “pass” conditions (e.g., 0 invalid rows / counts match totals).

7. Exports (if applicable)

    - Export results to: 08_output/

    - These exports feed notebooks and/or dashboards.

### Folder Conventions

- `00_Schema/`
Schema and (optional) constraints. Source-of-truth for table definitions.

- `01_Exploratory/`
Data validation, sanity checks, quick profiling.

- `02_Analytical/`
KPI logic, aggregations, final queries.

### Expected “Final SQL” Artifact (Add When Ready)

To make this repo reproducible, create one canonical “final SQL” file when your KPI logic stabilizes:

- Option A: `02_Analytical/views.sql` (recommended if using views)

- Option B: `02_Analytical/kpi_tables.sql` (if materializing tables)

- Option C: `02_Analytical/analysis_queries.sql` (if keeping as queries)

This file should contain the SQL that directly produces the outputs saved in 08_output/.

### Notes

- `schema.sql` already declares the dialect in its header comment.

- If you switch dialects later, update both this README and the `schema.sql` header.