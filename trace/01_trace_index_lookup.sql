-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_trace_index_lookup.sql
-- =====================================================
-- Run in a fresh SQL Developer connection. Save the trace-file path after
-- running this script; then format that file with TKPROF.

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
SELECT SYS_CONTEXT('USERENV', 'SID') AS trace_session_sid FROM dual;
ALTER SESSION SET tracefile_identifier = 'EXAMSECURE_T1';

DECLARE
  v_result_count PLS_INTEGER;
  v_trace_enabled BOOLEAN := FALSE;
BEGIN
  DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);
  v_trace_enabled := TRUE;

  SELECT COUNT(*)
  INTO v_result_count
  FROM TURINIMANA_ADMIN.result
  WHERE record_id = (
    SELECT MIN(record_id)
    FROM TURINIMANA_ADMIN.student
  );

  DBMS_SESSION.SESSION_TRACE_DISABLE;
  v_trace_enabled := FALSE;
  DBMS_OUTPUT.PUT_LINE(
    'Transaction 1 completed: indexed result lookup rows=' || v_result_count
  );
EXCEPTION
  WHEN OTHERS THEN
    IF v_trace_enabled THEN
      DBMS_SESSION.SESSION_TRACE_DISABLE;
    END IF;
    RAISE;
END;
/

SELECT value AS trace_file
FROM v$diag_info
WHERE name = 'Default Trace File';
