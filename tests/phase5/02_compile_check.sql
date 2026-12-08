-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_compile_check.sql
-- =====================================================
-- Run after all Phase V package, function, and procedure scripts.

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

SELECT name, type, line, position, text
FROM user_errors
WHERE name IN (
  'PKG_EXAMSECURE',
  'FN_IS_VALID_GRADE',
  'FN_GRADE_BAND',
  'FN_FINAL_GRADE',
  'FN_SCHOOL_AVERAGE',
  'PR_RECORD_RESULT',
  'PR_UPDATE_GRADE',
  'PR_CORRECT_ABSENCES',
  'PR_ADJUST_SCHOOL_GRADES'
)
ORDER BY name, sequence;

DECLARE
  v_error_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*)
  INTO v_error_count
  FROM user_errors
  WHERE name IN (
    'PKG_EXAMSECURE',
    'FN_IS_VALID_GRADE',
    'FN_GRADE_BAND',
    'FN_FINAL_GRADE',
    'FN_SCHOOL_AVERAGE',
    'PR_RECORD_RESULT',
    'PR_UPDATE_GRADE',
    'PR_CORRECT_ABSENCES',
    'PR_ADJUST_SCHOOL_GRADES'
  );

  IF v_error_count > 0 THEN
    RAISE_APPLICATION_ERROR(
      -20060,
      'Phase V compilation check failed; inspect USER_ERRORS above.'
    );
  END IF;

  DBMS_OUTPUT.PUT_LINE('PASS: all Phase V PL/SQL objects compile without errors.');
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END;
/
