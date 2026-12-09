-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_trace_school_summary.sql
-- =====================================================
-- Run in a different fresh SQL Developer connection from transaction 1.

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
SELECT SYS_CONTEXT('USERENV', 'SID') AS trace_session_sid FROM dual;
ALTER SESSION SET tracefile_identifier = 'EXAMSECURE_T2';

DECLARE
  v_school_code VARCHAR2(2);
  v_student_count PLS_INTEGER;
  v_average_grade NUMBER;
  v_trace_enabled BOOLEAN := FALSE;
  CURSOR c_school_summary IS
    SELECT s.school_code,
           COUNT(*) AS student_count,
           ROUND(AVG(r.g3), 2) AS average_grade
    FROM TURINIMANA_ADMIN.student s
    JOIN TURINIMANA_ADMIN.result r ON r.record_id = s.record_id
    GROUP BY s.school_code
    ORDER BY s.school_code;
BEGIN
  DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);
  v_trace_enabled := TRUE;

  OPEN c_school_summary;
  LOOP
    FETCH c_school_summary
      INTO v_school_code, v_student_count, v_average_grade;
    EXIT WHEN c_school_summary%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE(
      v_school_code || ' | students=' || v_student_count ||
      ' | average G3=' || v_average_grade
    );
  END LOOP;
  CLOSE c_school_summary;

  DBMS_SESSION.SESSION_TRACE_DISABLE;
  v_trace_enabled := FALSE;
  DBMS_OUTPUT.PUT_LINE('Transaction 2 completed: school summary.');
EXCEPTION
  WHEN OTHERS THEN
    IF c_school_summary%ISOPEN THEN
      CLOSE c_school_summary;
    END IF;
    IF v_trace_enabled THEN
      DBMS_SESSION.SESSION_TRACE_DISABLE;
    END IF;
    RAISE;
END;
/

SELECT value AS trace_file
FROM v$diag_info
WHERE name = 'Default Trace File';
