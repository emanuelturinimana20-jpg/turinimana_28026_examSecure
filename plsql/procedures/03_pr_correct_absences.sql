-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 03_pr_correct_absences.sql
-- =====================================================
-- Run after packages/01_pkg_examsecure.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE PROCEDURE pr_correct_absences(
  p_record_id IN student.record_id%TYPE,
  p_absences IN OUT student.absences%TYPE
)
IS
BEGIN
  pkg_examsecure.correct_absences(
    p_record_id => p_record_id,
    p_absences => p_absences
  );
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END pr_correct_absences;
/

SHOW ERRORS PROCEDURE pr_correct_absences
