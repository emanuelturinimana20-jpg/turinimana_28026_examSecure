# Phase VI - Guard and Audit Setup

Connect to `monday_28026_turinimana_exa_db` as the project schema owner. Use
SQL Developer **Run Script (F5)** and run these scripts in order:

1. `01_create_audit_tables.sql` - run once; creates `HOLIDAYS`, the audit log,
   its sequence, and the audit-time index.
2. `02_guard_package.sql` - creates the guard/date-test/audit package.
3. `03_fn_is_restricted_day.sql` - creates the public date-rule function.
4. `04_data_guard_triggers.sql` - guards DML on `SCHOOL`, `HOUSEHOLD`,
   `STUDENT`, and `RESULT`.
5. Run `../../tests/phase6/02_compile_check.sql`.
6. Run `../../tests/phase6/01_policy_tests.sql` to test policy outcomes and retained
   audit rows. It rolls back its student and temporary holiday data. The
   autonomous audit rows remain.
7. As a DBA/security administrator, run `../security/01_create_roles.sql`
   once. Create a separate read-only database account in the PDB and grant it
   `CREATE SESSION` and `EXAMSECURE_READONLY_ROLE`; never store its password in
   the repository. Run `tests/phase6/03_privilege_test.sql` from that account.
8. Run `../security/02_sql_injection_test.sql` as the owner or a SELECT-only
   account.

The rule denies INSERT, UPDATE, and DELETE on Monday through Friday and on any
date listed in `HOLIDAYS`. A weekend that is not listed as a public holiday is
allowed. The function uses ISO-week arithmetic rather than localized weekday
names. Holiday lookup compares the exact date, so entering next month's
calendar in advance does not make those dates stop working at month end.

`PKG_EXAMSECURE_GUARD.SET_TEST_DATE` and `CLEAR_TEST_DATE` provide a
session-local date override for deterministic tests. Do not grant execute on
the package to employee accounts; the role script intentionally grants no
such privilege. The policy test clears the override and rolls back test data
even when it fails.

`HOLIDAYS` and `EXAMSECURE_AUDIT_LOG` are intentionally outside the four
protected tables so administrators can maintain the calendar and audit data.
Only a DBA/schema administrator should receive DML on those tables. The
triggers log the schedule-policy decision in an autonomous transaction before
raising a denial, so a caller rollback does not erase it. A privilege error
that Oracle raises before a table trigger starts is not visible to these
triggers; use database auditing for that separate event if required.
