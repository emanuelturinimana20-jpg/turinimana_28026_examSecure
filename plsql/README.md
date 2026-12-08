# Phase V - PL/SQL Development

**Student:** Turinimana Emanuel (ID 28026)

**Group:** monday

**Project:** ExamSecure

**PDB:** `monday_28026_turinimana_exa_db`

This phase adds reusable PL/SQL business logic to the Phase IV `STUDENT`,
`SCHOOL`, and `RESULT` tables. The source is historical Portuguese student
performance data: generated `record_id` values identify imported records only.
They are not real student identities, and the source has no exam dates or
longitudinal exam history.

The package defines four business functions and four business procedures.
The similarly numbered standalone functions and procedures are thin SQL-call
entry points to those package implementations; they are alternate interfaces,
not additional business operations or duplicated logic.

## Design-question answers

### 1. Business problems and why the logic belongs in the database

- `record_result` inserts G1/G2/G3 only for an existing student record and
  returns the generated result ID. Keeping its grade and foreign-key checks
  beside the database constraints protects every caller.
- `update_grade` corrects one named grade component and returns the previous
  value to the caller for review or audit.
- `correct_absences` corrects the imported absence count. Its `IN OUT`
  parameter accepts the requested value and returns the prior value.
- `adjust_school_grades` applies a point adjustment in batches to results for
  one school. It updates only grades that remain inside the configured scale
  and reports how many rows were updated or skipped.
- `is_valid_grade` checks the configured scale; `grade_band` classifies a
  grade against the configured pass threshold; `final_grade_for` looks up a
  source record's final grade; `school_average_for` calculates a school's
  historical average.

These rules are centralized in the database to keep validation consistent
with constraints, avoid round trips while processing rows, and let callers
compose changes in one transaction. The historical dataset supports grade
reporting and correction demonstrations; it does not support invented
attendance events or exam schedules.

### 2. Keeping code resilient to column changes

Parameters and local variables that correspond to table columns use `%TYPE`.
The batch cursor's collection is defined from the cursor `%ROWTYPE`. If a
source column's type or size changes, dependent objects can be recompiled
against the updated declarations instead of repeating stale type definitions.

### 3. Values that may change

`examsecure_rules` stores `MIN_GRADE`, `MAX_GRADE`, `PASS_GRADE`, and
`MAX_ABSENCES`. The package reads those rows at runtime instead of duplicating
policy values throughout its subprograms. A missing rule raises an explicit
configuration error. The package's bulk-fetch limit is a single named
constant (`c_bulk_limit`) so a future performance adjustment has one location.

### 4. Errors and user-facing messages

Expected business errors use `RAISE_APPLICATION_ERROR` with a clear message:

| Code | Meaning |
|---|---|
| -20001 | Grade is outside the configured range |
| -20002 | No result exists for a source record |
| -20003/-20004 | School has no grades / school code is unknown |
| -20010/-20011 | Student record is missing / result already exists |
| -20012/-20013 | Grade component is invalid / result ID is missing |
| -20014/-20015 | Student is missing / absence value is invalid |
| -20020/-20021 | Point adjustment is invalid / school is unknown |
| -20022 | Concurrent change detected during batch update |
| -20030/-20031 | Required rule is missing / pass threshold is misconfigured |

Subprograms handle expected predefined exceptions such as `NO_DATA_FOUND` and
`DUP_VAL_ON_INDEX`. Unexpected errors are re-raised rather than hidden.
Standalone functions and procedures are thin callable entry points to the
package API and also re-raise failures unchanged.

### 5. Transaction ownership

The package and its standalone entry points do not `COMMIT`. The calling
program owns the transaction so it can commit related work together or roll
it back. The batch procedure establishes a savepoint and rolls back its own
partial batch if an unexpected error or concurrent change occurs; it does not
commit the caller's work. Test scripts also use a savepoint and finish with a
rollback so test probes do not alter the Phase IV dataset.

### 6. Window-function results and decisions

`analytics/01_window_analyses.sql` answers four questions:

1. `RANK` identifies records with the highest final grades within each school
   for school-level review.
2. A school-partitioned average and difference show how each grade compares
   with its school's average.
3. `LAG` compares a record with the previous `record_id` in its school. This
   ordering is deterministic source-record order, **not** chronological exam
   progression.
4. A running school average shows how the imported record distribution
   accumulates in `record_id` order. It is not a time trend.

No result is described as a real student's progress over time.

### 7. Proving objects compiled

Each package/function/procedure creation script ends with `SHOW ERRORS`.
After all scripts, run
`tests/phase5/02_compile_check.sql`; it fails if any package, function, or
procedure in this phase has a row in `USER_ERRORS`.

### 8. Naming convention

- Package: `pkg_...`
- Procedures: `pr_...`
- Functions: `fn_...`
- Parameters: `p_...`
- Local variables: `v_...`
- Cursors: `c_...`
- Exceptions: `e_...`

Consistent prefixes make parameter direction and object purpose easier to
recognize during review, testing, and maintenance. Public package members use
verb or subject names without repeating the package prefix.

## Execution order

Connect as the Phase IV schema owner directly to the project PDB. Phase IV
tables and tablespaces must already exist. Run each script with SQL Developer
**Run Script (F5)**:

1. `setup/01_create_rules.sql` - creates and seeds the changeable business
   rules. Run once in the Phase IV schema.
2. `packages/01_pkg_examsecure.sql` - compiles the package specification and
   body, including the private rule lookup and bulk cursor process.
3. `functions/01_fn_is_valid_grade.sql` through
   `functions/04_fn_school_average.sql`.
4. `procedures/01_pr_record_result.sql` through
   `procedures/04_pr_adjust_school_grades.sql`.
5. `tests/phase5/01_plsql_tests.sql` - normal, boundary, invalid-input, and
   rollback tests. It rolls back all test data.
6. `tests/phase5/02_compile_check.sql` - checks compile errors.
7. `analytics/01_window_analyses.sql` - runs the four documented analyses.

Do not rerun the rules-table creation script in a schema where
`EXAMSECURE_RULES` already exists. The other object scripts use
`CREATE OR REPLACE` and can be recompiled.

## Test evidence

The PL/SQL test script prints `PASS` lines containing the test name and the
expected/actual results. Capture the SQL Developer Script Output with the
PDB name and desktop date/time visible, then save authentic screenshots under
`screenshots/phase 5/`. Do not fabricate or edit execution results. No Phase V
script has been run against the Oracle PDB by this implementation. The tests
roll back their inserted/updated rows, but Oracle sequence values are
non-transactional and may advance, leaving harmless ID gaps.
