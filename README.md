# ExamSecure

## Student Information

- **Name:** Turinimana Emanuel
- **Student ID:** 28026
- **Group:** monday
- **Project PDB:** `monday_28026_turinimana_exa_db`

## Project Overview

ExamSecure is a repository for developing a secure academic examination management and monitoring system. It brings together research evidence, project documentation, presentation materials, raw data, database assets, and future innovation work in a structured layout.

## Problem and Objectives

The original project proposal targets fragmented examination attendance and
student-performance records. The data actually loaded into this Oracle
project is the UCI Portuguese student-performance dataset; it contains
historical student and grade attributes, but no exam dates, check-in/out
events, or direct student identities. Therefore, the working database
demonstrates normalized academic-performance reporting and database security;
it does not claim to detect attendance irregularities from data it does not
have.

**Main objective:** build a secure Oracle database that organizes the
available student-performance records and provides repeatable, auditable
reporting.

**Specific objectives:**

1. Validate and load the 649-row source dataset into a relational schema.
2. Organize school, source-record, household-profile, and grade data with
   constraints and documented relationships.
3. Implement reusable PL/SQL grade and school-reporting operations and
   analytic queries.
4. Enforce the Phase VI weekday/public-holiday DML rule, retain trigger audit
   decisions, and demonstrate least-privilege access and bound input.
5. Provide a live, read-only dashboard for performance summaries and audit
   events.

## Repository Structure

- `docs/research/` - Research log and supporting academic sources
- `docs/proposal/` - Project proposal documents
- `docs/business_process/` - Phase I process diagram and explanation
- `docs/pipeline/` - End-to-end data pipeline diagram
- `docs/presentation/` - Presentation slides and related materials
- `data/` - Raw and processed project datasets
- `database/` - Oracle setup, DDL, DML, and database tests
- `queries/` - Phase IV joins, summaries, subqueries, and view checks
- `innovation/` - Streamlit application, Oracle connector, and setup guide

## Phase I – Business Process Modeling

- **Selected process:** Examination Day Attendance Check-in and Irregularity
  Logging.
- **Modeling tool:** diagrams.net (draw.io).
- **Published diagram:** [Phase I attendance check-in and irregularity
  workflow](https://github.com/emanuelturinimana20-jpg/turinimana_28026_examSecure/blob/main/docs/business_process/phase1_exam_attendance.png).
- **Explanation:** [Phase I process notes](docs/business_process/README.md).

This is the proposed Phase I workflow. It is not an implemented attendance
feature in the current PDB: the loaded UCI dataset has no attendance events
or exam schedule.

## Phase 2: Data Preparation

The raw Phase II dataset is the UCI Student Performance dataset
([dataset page](https://archive.ics.uci.edu/dataset/320/student+performance),
[download](https://archive.ics.uci.edu/ml/machine-learning-databases/00320/student.zip)),
licensed under CC BY 4.0. The Portuguese-course CSV in
[`data/raw/exam_data.csv`](data/raw/exam_data.csv) has 649 rows and 33
columns. Quality checks and limitations are documented in the
[dataset card](data/dataset_card.md).

## Phase II – Logical Data Design

- [Normalization process](docs/design/normalization.md)
- [Field mapping and logical data dictionary](docs/design/data_dictionary.md)
- **Published logical ERD:** [View the ERD image](https://github.com/emanuelturinimana20-jpg/turinimana_28026_examSecure/blob/main/docs/design/erd.png).
- **Editable ERD source:** [Open the diagrams.net source](docs/design/erd.drawio).

The logical ERD must use Crow's Foot notation and logical data types such as String, Number, and Date.

## Phase III – Oracle Database Setup

- **Project:** ExamSecure
- **Student:** Turinimana Emanuel (ID 28026)
- **Group:** monday
- **PDB:** `monday_28026_turinimana_exa_db`

See the [Phase III database setup guide, including screenshots and query output](database/setup/README.md).
The numbered scripts are in `database/setup/` and the screenshot evidence is
in [`screenshots/`](screenshots/).

## Phase IV - Tables, Data Loading and Validation

The [Phase IV run guide](database/README.md) explains the script order, Oracle
connection, staging import, validation, and evidence still to capture. The
[updated data dictionary](docs/design/data_dictionary.md) documents the schema
and referential rules; the [ERD diagram](docs/design/erd.png) and
[editable draw.io source](docs/design/erd.drawio) are in `docs/design/`. The
load uses the documented 649-row Portuguese subset and
explicitly does not infer student identities or fabricate exam/attendance
data.

## Phase V - PL/SQL Development

The [Phase V PL/SQL guide](plsql/README.md) records the assignment design
answers, execution order, and test approach. Package logic and callable
procedures/functions are in `plsql/`; the four documented analytic queries
are in `plsql/analytics/`, with tests in `tests/phase5/`.

## Phase VI - Advanced Programming and Auditing

The [Phase VI report](docs/phase6_report.pdf), its
[editable source](docs/phase6_report.md), and the
[trace/TKPROF guide](trace/README.md) document the date policy, auditing,
security and performance evidence. Guard functions and triggers are in
`plsql/triggers/`; role setup is in `plsql/security/`; policy tests are in
`tests/phase6/`; and audit queries are in `queries/phase6_audit_log.sql`.
The report includes the available SQL Developer screenshots and TKPROF
outputs; check its evidence checklist for the one remaining audit-detail
capture gap before final submission.

## Phase VII - Innovation

The selected innovation for this implementation is a Streamlit dashboard
designed to connect to the project PDB using `python-oracledb`. It reads
student-grade summaries and the Phase VI audit log through the dedicated
`EXAMSECURE_RO` account. See [innovation setup and security instructions](innovation/README.md).
The dashboard is read-only and refuses to show data unless its session is in
the named project PDB. Its code and local startup are checked, but the live
PDB connection and screenshots are pending local credentials. Capture
genuine screenshots in [`innovation/screenshots/`](innovation/screenshots/)
only after the live queries succeed.

The Phase 0 proposal described scheduled attendance-anomaly analysis.
That feature was changed because the loaded UCI source contains no exam
attendance records or dates. The dashboard is designed to display data that exists in the real database
and its real trigger audit log.

## Data Pipeline

![ExamSecure data pipeline](docs/pipeline/data_pipeline.png)

The pipeline runs from the UCI CSV through quality checks and 3NF-oriented
design, Oracle staging and validated loads, PL/SQL reporting, Phase VI
triggers/auditing, and the read-only dashboard. It produces school summaries,
grade reports, and recorded schedule-policy decisions; it does not produce
attendance alerts. The editable diagram is
[`docs/pipeline/data_pipeline.drawio`](docs/pipeline/data_pipeline.drawio).

## Challenges and Future Work

- **Dataset scope:** the original proposal anticipated exam attendance, but
  the available UCI file has no direct student identifiers, exam dates, or
  check-in/out events. The database uses generated record keys only for
  imported rows and avoids fabricating those missing facts.
- **Oracle/PL/SQL behavior:** getting trigger audit decisions to persist when
  denied DML is rolled back required autonomous audit transactions; separate
  trace identifiers were needed because SQL Developer can reuse a session.
- **Future work:** connect an institution-approved attendance source with
  real exam schedules and privacy controls; add authenticated, role-specific
  application access; and deploy the dashboard behind TLS with managed
  secrets and human review for any future irregularity alerts.

## How to Run

Run the phases in order. SQL Developer scripts that use `SHOW`,
`DBMS_OUTPUT`, or PL/SQL blocks should be executed with **Run Script (F5)**.
Use private passwords locally; never commit them.

1. **Create the Oracle PDB (fresh setup only):** connect as SYSDBA and run
   `database/setup/01_create_pdb.sql` through `05_verify.sql` in numerical
   order. Replace documented password placeholders locally and adjust data
   file paths to the Oracle host. See the [Phase III setup guide](database/setup/README.md).
2. **Create and load the Phase IV schema:** connect as `TURINIMANA_ADMIN` to
   `monday_28026_turinimana_exa_db`; follow the numbered DDL, staging import,
   cleaning/load, indexes, views, and validation steps in the
   [Phase IV run guide](database/README.md). Do not rerun creation scripts
   against an already populated schema.
3. **Compile and test Phase V:** follow the exact package, function,
   procedure, test, compile-check, and analytics order in
   [`plsql/README.md`](plsql/README.md). Test scripts roll back their test
   data.
4. **Install Phase VI triggers and audit:** follow the ordered scripts in
   [`plsql/triggers/README.md`](plsql/triggers/README.md), then run its
   compile check and policy tests. As a DBA, create the read-only role/account
   and run the privilege test as that account. Run the bind-variable SQL
   injection test as documented.
5. **Run Phase VII dashboard:** install
   [`innovation/requirements.txt`](innovation/requirements.txt), set local
   connection environment variables, and start Streamlit on loopback using
   the instructions in [`innovation/README.md`](innovation/README.md).
   Verify the displayed PDB name and capture genuine screenshots only after
   the live query succeeds.

## References

- Cortez, P., & Silva, A. (2008). Using data mining to predict secondary
  school student performance. In *Proceedings of the 5th Future Business
  Technology Conference (FUBUTEC)* (pp. 5–12).
  https://archive.ics.uci.edu/dataset/320/student+performance
- University of California, Irvine, Machine Learning Repository. (n.d.).
  *Student Performance* [Data set]. Retrieved December 6, 2026, from
  https://archive.ics.uci.edu/dataset/320/student+performance
- Kamalov, F., Sulieman, H., & Santandreu Calonge, D. (2021). Machine
  learning based approach to exam cheating detection. *PLOS ONE, 16*(8),
  e0254340. https://doi.org/10.1371/journal.pone.0254340
- Oracle. (2024). *Oracle Database 23ai SQL Language Reference*.
  https://docs.oracle.com/en/database/oracle/oracle-database/23/sqlrf/

## Final Presentation

The Phase VII deck is
[`monday_28026_Turinimana_ExamSecure_presentation.pptx`](docs/presentation/monday_28026_Turinimana_ExamSecure_presentation.pptx)
and contains 10 slides. It describes the historical performance data and
labels the attendance process as a Phase I proposal, not a feature in the
current database. Run the dashboard locally for the slide 8 live demo rather
than treating a screenshot as proof of the connection.

## Repository Status

Phase VII deliverables are prepared, but the live Oracle connection and
dashboard screenshots still need to be verified locally before final
submission.
