-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 03_fn_is_restricted_day.sql
-- =====================================================
-- Compile after 02_guard_package.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE FUNCTION fn_is_restricted_day(
  p_day IN DATE DEFAULT NULL
) RETURN PLS_INTEGER
AUTHID DEFINER
IS
BEGIN
  RETURN pkg_examsecure_guard.is_restricted_day(p_day);
END fn_is_restricted_day;
/

SHOW ERRORS FUNCTION fn_is_restricted_day
