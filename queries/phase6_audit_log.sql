-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: phase6_audit_log.sql
-- =====================================================
-- Run in the project PDB as a user with SELECT on EXAMSECURE_AUDIT_LOG.

SET LINESIZE 220
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

SELECT audit_id,
       database_user,
       TO_CHAR(event_time, 'YYYY-MM-DD HH24:MI:SS.FF3 TZH:TZM') AS event_time,
       table_name,
       operation,
       result,
       rows_seen,
       details
FROM examsecure_audit_log
ORDER BY audit_id DESC
FETCH FIRST 50 ROWS ONLY;

SELECT table_name,
       operation,
       result,
       COUNT(*) AS attempts
FROM examsecure_audit_log
GROUP BY table_name, operation, result
ORDER BY table_name, operation, result;
