-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 03_privilege_test.sql
-- =====================================================
-- Run while connected as a dedicated account granted only
-- EXAMSECURE_READONLY_ROLE. This account must not own the tables.

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  v_visible_rows PLS_INTEGER;
BEGIN
  EXECUTE IMMEDIATE
    'SELECT COUNT(*) FROM TURINIMANA_ADMIN.student'
    INTO v_visible_rows;
  DBMS_OUTPUT.PUT_LINE(
    'PASS: read-only SELECT access works; visible rows=' || v_visible_rows
  );

  BEGIN
    EXECUTE IMMEDIATE
      'UPDATE TURINIMANA_ADMIN.student ' ||
      'SET absences = absences WHERE 1 = 0';
    RAISE_APPLICATION_ERROR(
      -20987,
      'FAIL: The read-only account unexpectedly has UPDATE privilege.'
    );
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (-1031, -942, -41900) THEN
        DBMS_OUTPUT.PUT_LINE(
          'PASS: the read-only account is blocked by Oracle object privileges.'
        );
        DBMS_OUTPUT.PUT_LINE(
          'This privilege rejection occurs before a table trigger can run.'
        );
      ELSE
        RAISE;
      END IF;
  END;
END;
/
