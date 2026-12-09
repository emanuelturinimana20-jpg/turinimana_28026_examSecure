-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_sql_injection_test.sql
-- =====================================================
-- Demonstrates that untrusted input is bound as a value, never concatenated
-- into SQL text. Run as the schema owner or a user with SELECT on STUDENT.

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  v_query VARCHAR2(200) :=
    'SELECT COUNT(*) FROM TURINIMANA_ADMIN.student ' ||
    'WHERE school_code = :school_code';
  v_count PLS_INTEGER;
  v_injection_input VARCHAR2(100) := q'[' OR '1'='1]';
BEGIN
  EXECUTE IMMEDIATE v_query INTO v_count USING 'GP';
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20970, 'The control query found no GP rows.');
  END IF;
  DBMS_OUTPUT.PUT_LINE(
    'PASS | control bind returned ' || v_count || ' GP rows.'
  );

  EXECUTE IMMEDIATE v_query INTO v_count USING v_injection_input;
  IF v_count <> 0 THEN
    RAISE_APPLICATION_ERROR(
      -20971,
      'Injection-like input was not treated as a literal value.'
    );
  END IF;

  DBMS_OUTPUT.PUT_LINE(
    'PASS | injection-like input was bound as data; matched rows=' || v_count
  );
END;
/
