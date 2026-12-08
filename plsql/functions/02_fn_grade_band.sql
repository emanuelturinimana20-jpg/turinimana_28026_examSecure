-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_fn_grade_band.sql
-- =====================================================
-- Run after packages/01_pkg_examsecure.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE FUNCTION fn_grade_band(
  p_grade IN result.g3%TYPE
) RETURN VARCHAR2
IS
BEGIN
  RETURN pkg_examsecure.grade_band(p_grade);
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END fn_grade_band;
/

SHOW ERRORS FUNCTION fn_grade_band
