# Phase VI - Advanced Programming and Auditing

**Student:** Turinimana Emanuel (ID 28026)

**Group:** monday

**Project:** ExamSecure

**PDB:** `monday_28026_turinimana_exa_db`

This report includes selected genuine execution screenshots in its evidence
appendix. Confirm the evidence checklist below before final submission.

## 1. Holidays

The `HOLIDAYS` table stores a date-only value for each declared public holiday.
The guard checks whether the effective date is Monday through Friday or an
exact date in `HOLIDAYS`. It deliberately does not stop looking up a holiday
because the calendar month has changed: a holiday entered while preparing the
upcoming month's calendar remains active when that date arrives. `TRUNC` and
Oracle date arithmetic handle month and year boundaries without relying on
locale-specific weekday names. The database test uses a session-local date
override and clears it before the test connection is reused.

## 2. Triggers

Simple statement triggers protect `SCHOOL`, `HOUSEHOLD`, and `STUDENT`. The
compound trigger protects `RESULT`; it keeps the operation, audit ID, and
number of row events in shared trigger state across timing sections, so one
multirow statement is audited as one attempt with a row count. With simple
triggers alone, this cross-timing state would need package globals or duplicated
row-level audit work. Weekday/holiday denials are checked before rows change.

## 3. Auditing denied actions

The package writes each policy decision to `EXAMSECURE_AUDIT_LOG` in an
autonomous transaction and commits that audit row before a denied trigger
raises its clear application error. Rolling back the attempted business
transaction therefore does not remove its denial record. The employee role has
read access to the log but no direct insert, update, or delete privileges.
Oracle privilege failures that happen before a table trigger starts are
separate: those must be captured by database auditing if they also need a
central audit trail.

## 4. Performance

**Evidence:** the TKPROF reports are
[`phase6_transaction1.prf`](../trace/phase6_transaction1.prf) and
[`phase6_transaction2.prf`](../trace/phase6_transaction2.prf). Both reports
come from separate Oracle trace files created with distinct trace identifiers.

| Workload | Parse count / CPU / elapsed | Execute count / CPU / elapsed | Fetch count / CPU / elapsed | Observation |
|---|---|---|---|---|
| Indexed result lookup | 1 / 0.00 s / 0.00 s | 1 / 0.00 s / 0.00 s | 1 / 0.00 s / 0.00 s | One result row; Oracle used the unique result-record index and the student primary-key MIN/MAX scan. |
| School summary join/aggregate | 1 / 0.00 s / 0.00 s | 1 / 0.00 s / 0.00 s | 3 / 0.01 s / 0.01 s | Two grouped rows from a 649-row hash join; full scans of STUDENT and RESULT. |

The times above are rounded by TKPROF to hundredths of a second. The summary
does more work and needs three fetch calls to return its two grouped rows,
compared with one fetch for the point lookup. On this 649-row dataset, measured
elapsed time is very small and does not justify another index or tuning change.
For a larger dataset or repeated workload, recheck with representative
concurrency and data volume before changing the plan.

## 5. Access control

The employee role receives DML on the four protected academic tables; the
triggers enforce the weekday and public-holiday schedule. A read-only role
receives SELECT only. Neither role receives DML on the holiday calendar or
audit table, nor EXECUTE on the guard package's date-test controls. Object
owners and DBAs remain privileged administrators and should not be used as
employee application accounts.

## 6. SQL injection

The Phase VI guard and audit package use static SQL. The security test runs a
benign injection-like value through a bind variable; it is treated as a
literal school-code value and returns no rows. No user-provided text is
concatenated into SQL in the production guard logic.

## 7. Testing date-dependent rules

The tests set a package-level date override that exists only in the current
database session. They verify weekday denials, a non-holiday Saturday insert,
and a listed holiday denial on a weekend date. The test data and temporary
holiday are rolled back; the autonomous audit rows remain. The test override
is not granted to employee roles and is cleared after the tests.

## 8. Feedback

### What worked well

The structured database design in the earlier phases made later implementation
smoother. Normalizing the data to 3NF and preparing a detailed data dictionary
provided a clear blueprint for choosing data types and foreign-key
relationships. The staging-table approach also helped load and clean the raw
CSV before inserting it into constrained target tables, avoiding many
constraint violations.

### What was difficult

The advanced PL/SQL and trigger work was the most challenging. Understanding
Oracle's trigger timing and debugging Oracle-specific behavior, including
mutating-table errors encountered during trigger experiments, required careful
testing. Ensuring audit entries captured the database user and timestamp
without obscuring the DML decision also took iteration.

### What I would improve with more time

I would extend the project in Phase VII with an interactive dashboard in
Oracle APEX or Power BI so academic administrators can review relevant
examination and audit information. I would also improve application-facing
exception handling so non-technical staff receive clear, actionable messages
instead of raw Oracle errors.

## Evidence checklist

- [x] Weekday INSERT, UPDATE, and DELETE denials and clear messages.
- [x] Allowed INSERT on a non-holiday Saturday.
- [x] Holiday INSERT denial and retained audit entry.
- [ ] Audit output showing database user, event time, table, operation, and result, with PDB and run time visible together. The latest captures show PDB/run-time context and audit output, but the event-time column is not legible alongside the other fields: [audit summary](../screenshots/phase6/PDB%20and%20run%20time%20together%20with%20the%20audit%20details.png) and [audit rows](../screenshots/phase6/PDB%20and%20run%20time%20together%20with%20the%20audit%20details2.png).
- [x] Read-only user privilege denial.
- [x] SQL injection-like bind test output.
- [x] Both TKPROF reports and measured comparison.
- [x] Student feedback added.
