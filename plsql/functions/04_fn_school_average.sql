-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 04_fn_school_average.sql
-- =====================================================
-- Run after packages/01_pkg_examsecure.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE FUNCTION fn_school_average(
  p_school_code IN school.school_code%TYPE
) RETURN NUMBER
IS
BEGIN
  RETURN pkg_examsecure.school_average_for(p_school_code);
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END fn_school_average;
/

SHOW ERRORS FUNCTION fn_school_average
