-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 04_pr_adjust_school_grades.sql
-- =====================================================
-- Run after packages/01_pkg_examsecure.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE PROCEDURE pr_adjust_school_grades(
  p_school_code IN school.school_code%TYPE,
  p_point_delta IN result.g3%TYPE,
  p_rows_updated OUT PLS_INTEGER,
  p_rows_skipped OUT PLS_INTEGER
)
IS
BEGIN
  pkg_examsecure.adjust_school_grades(
    p_school_code => p_school_code,
    p_point_delta => p_point_delta,
    p_rows_updated => p_rows_updated,
    p_rows_skipped => p_rows_skipped
  );
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END pr_adjust_school_grades;
/

SHOW ERRORS PROCEDURE pr_adjust_school_grades
