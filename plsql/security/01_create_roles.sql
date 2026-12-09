-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_create_roles.sql
-- =====================================================
-- Run once in the project PDB as a DBA/security administrator.
-- Create a separate application account and grant it one role; do not use
-- the schema owner as an employee login.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE ROLE examsecure_employee_role;
CREATE ROLE examsecure_readonly_role;

GRANT SELECT, INSERT, UPDATE, DELETE ON TURINIMANA_ADMIN.school
  TO examsecure_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON TURINIMANA_ADMIN.household
  TO examsecure_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON TURINIMANA_ADMIN.student
  TO examsecure_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON TURINIMANA_ADMIN.result
  TO examsecure_employee_role;
GRANT SELECT ON TURINIMANA_ADMIN.holidays TO examsecure_employee_role;
GRANT SELECT ON TURINIMANA_ADMIN.examsecure_audit_log
  TO examsecure_employee_role;

GRANT SELECT ON TURINIMANA_ADMIN.school TO examsecure_readonly_role;
GRANT SELECT ON TURINIMANA_ADMIN.household TO examsecure_readonly_role;
GRANT SELECT ON TURINIMANA_ADMIN.student TO examsecure_readonly_role;
GRANT SELECT ON TURINIMANA_ADMIN.result TO examsecure_readonly_role;
GRANT SELECT ON TURINIMANA_ADMIN.holidays TO examsecure_readonly_role;
GRANT SELECT ON TURINIMANA_ADMIN.examsecure_audit_log
  TO examsecure_readonly_role;

-- Do not grant EXECUTE on PKG_EXAMSECURE_GUARD or DML on the audit tables.
