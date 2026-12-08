-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_pr_record_result.sql
-- =====================================================
-- Run after packages/01_pkg_examsecure.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE PROCEDURE pr_record_result(
  p_record_id IN student.record_id%TYPE,
  p_g1 IN result.g1%TYPE,
  p_g2 IN result.g2%TYPE,
  p_g3 IN result.g3%TYPE,
  p_result_id OUT result.result_id%TYPE
)
IS
BEGIN
  pkg_examsecure.record_result(
    p_record_id => p_record_id,
    p_g1 => p_g1,
    p_g2 => p_g2,
    p_g3 => p_g3,
    p_result_id => p_result_id
  );
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END pr_record_result;
/

SHOW ERRORS PROCEDURE pr_record_result
