# Phase IV - Tables, Data Loading and Validation

**Student:** Turinimana Emanuel (ID 28026)
**Group:** monday
**Project:** ExamSecure
**PDB:** `monday_28026_turinimana_exa_db`

The scripts implement the Phase II four-table model against the actual 649-row
Portuguese source subset. The source does not contain real student or household
identifiers, so generated IDs identify source records only. Dates and
attendance events are not invented. See the [data dictionary](../docs/design/data_dictionary.md)
and [ERD diagram](../docs/design/erd.png) with its
[editable source](../docs/design/erd.drawio) for the model and limitations.

## Prerequisites

- Connect SQL Developer directly to `monday_28026_turinimana_exa_db` as
  `turinimana_admin` (or another schema owner). Do not run these scripts in
  `CDB$ROOT`.
- Phase III must already have created `examsecure_data` and `examsecure_idx`.
- Run the scripts once in a fresh schema. They create named objects and do not
  silently drop or overwrite existing project tables.
- Use SQL Developer **Run Script (F5)** for scripts containing `SHOW`,
  `DBMS_OUTPUT`, or PL/SQL blocks.

## Execution order

1. `ddl/01_create_tables.sql` - creates the sequences and parent-before-child
   tables.
2. `ddl/02_constraints.sql` - adds explicitly named, enabled, validated
   primary keys, unique, check, not-null, and foreign-key constraints.
3. `dml/05_staging_load.sql` - creates the text-only staging table.
4. Import `data/raw/exam_data.csv` using SQL Developer's table **Import Data**
   wizard. Select semicolon delimiter, double-quote text qualifier, skip the
   header, and map the 33 source columns by name to `STG_EXAM_DATA`. Do not map
   a `stage_id`; its sequence default generates it. The source file has 649
   rows and the wizard should load all of them.
5. `dml/06_clean.sql` - trims values, normalizes category case/spelling,
   removes exact duplicate rows, checks categories and numeric ranges, and
   records affected row counts in `LOAD_AUDIT`. Any invalid required value
   stops the script with an explicit error.
6. `dml/07_load_tables.sql` - inserts SCHOOL and HOUSEHOLD parents before
   STUDENT and RESULT children; checks target counts before committing.
7. `ddl/03_indexes.sql` - displays the household lookup execution plan before
   and after creating indexes in `examsecure_idx`.
8. `ddl/04_views.sql` - creates the report, summary, and read-only views.
9. Run `tests/08_constraint_tests.sql`,
   `tests/09_cascade_tests.sql`, and `tests/10_validation.sql`.
10. Run the scripts in [`../queries/`](../queries/) to show joins, GROUP BY,
    subqueries, views, result sets, PDB name, and run time.

Expected counts after a successful load:

| Table | Rows |
|---|---:|
| `STG_EXAM_DATA` | 649 |
| `SCHOOL` | 2 |
| `HOUSEHOLD` | 649 |
| `STUDENT` | 649 |
| `RESULT` | 649 |

`HOUSEHOLD` is a record-level profile because the source has no household key;
identical demographic values are not proof of shared identity. The exact input
has no duplicate rows, so the duplicate-cleaning step should report zero
deletions. The test scripts use expected-error checks and roll back their
referential-action probes, leaving loaded data unchanged.

## Evidence to capture

The PDF requires Phase IV screenshots of constraint rejections, constraint
status, cascade/SET NULL/NO ACTION tests, views and query output, validation
counts, and the index plan comparison. Capture these after running the scripts
in SQL Developer, with the PDB name and desktop date/time visible, and add them
to `screenshots/`. Existing Phase III screenshots do not prove Phase IV tests
were run.
