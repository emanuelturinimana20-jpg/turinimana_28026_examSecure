-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 03_fn_final_grade.sql
-- =====================================================
-- Run after packages/01_pkg_examsecure.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE FUNCTION fn_final_grade(
  p_record_id IN student.record_id%TYPE
) RETURN result.g3%TYPE
IS
BEGIN
  RETURN pkg_examsecure.final_grade_for(p_record_id);
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END fn_final_grade;
/

SHOW ERRORS FUNCTION fn_final_grade
