-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_fn_is_valid_grade.sql
-- =====================================================
-- Run after packages/01_pkg_examsecure.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE FUNCTION fn_is_valid_grade(
  p_grade IN result.g3%TYPE
) RETURN NUMBER
IS
BEGIN
  RETURN pkg_examsecure.is_valid_grade(p_grade);
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END fn_is_valid_grade;
/

SHOW ERRORS FUNCTION fn_is_valid_grade
