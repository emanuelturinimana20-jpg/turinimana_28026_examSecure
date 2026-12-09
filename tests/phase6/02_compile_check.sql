-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_compile_check.sql
-- =====================================================
-- Run after all Phase VI package, function, and trigger scripts.

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  v_error_count PLS_INTEGER;
  v_invalid_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*)
  INTO v_error_count
  FROM user_errors
  WHERE name IN (
    'PKG_EXAMSECURE_GUARD',
    'FN_IS_RESTRICTED_DAY',
    'TRG_SCHOOL_POLICY_GUARD',
    'TRG_HOUSEHOLD_POLICY_GUARD',
    'TRG_STUDENT_POLICY_GUARD',
    'TRG_RESULT_POLICY_GUARD'
  );

  IF v_error_count > 0 THEN
    DBMS_OUTPUT.PUT_LINE('FAIL: Phase VI compile errors follow.');
    FOR e IN (
      SELECT name, type, line, position, text
      FROM user_errors
      WHERE name IN (
        'PKG_EXAMSECURE_GUARD',
        'FN_IS_RESTRICTED_DAY',
        'TRG_SCHOOL_POLICY_GUARD',
        'TRG_HOUSEHOLD_POLICY_GUARD',
        'TRG_STUDENT_POLICY_GUARD',
        'TRG_RESULT_POLICY_GUARD'
      )
      ORDER BY name, sequence
    ) LOOP
      DBMS_OUTPUT.PUT_LINE(
        e.name || ' ' || e.type || ' ' || e.line || ':' ||
        e.position || ' ' || e.text
      );
    END LOOP;
    RAISE_APPLICATION_ERROR(-20985, 'Phase VI compilation check failed.');
  END IF;

  SELECT COUNT(*)
  INTO v_invalid_count
  FROM user_objects
  WHERE status <> 'VALID'
    AND object_name IN (
      'PKG_EXAMSECURE_GUARD',
      'FN_IS_RESTRICTED_DAY',
      'TRG_SCHOOL_POLICY_GUARD',
      'TRG_HOUSEHOLD_POLICY_GUARD',
      'TRG_STUDENT_POLICY_GUARD',
      'TRG_RESULT_POLICY_GUARD'
    );

  IF v_invalid_count > 0 THEN
    RAISE_APPLICATION_ERROR(
      -20986,
      'A Phase VI package, function, or trigger is not VALID.'
    );
  END IF;

  DBMS_OUTPUT.PUT_LINE(
    'PASS: Phase VI package, function, and triggers compile without errors.'
  );
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END;
/
