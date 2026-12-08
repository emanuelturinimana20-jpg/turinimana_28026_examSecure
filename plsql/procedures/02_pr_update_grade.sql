-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_pr_update_grade.sql
-- =====================================================
-- Run after packages/01_pkg_examsecure.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE PROCEDURE pr_update_grade(
  p_result_id IN result.result_id%TYPE,
  p_component IN VARCHAR2,
  p_new_grade IN result.g3%TYPE,
  p_old_grade OUT result.g3%TYPE
)
IS
BEGIN
  pkg_examsecure.update_grade(
    p_result_id => p_result_id,
    p_component => p_component,
    p_new_grade => p_new_grade,
    p_old_grade => p_old_grade
  );
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END pr_update_grade;
/

SHOW ERRORS PROCEDURE pr_update_grade
