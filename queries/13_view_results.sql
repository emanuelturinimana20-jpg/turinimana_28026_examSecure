-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 13_view_results.sql
-- =====================================================
-- Run database/ddl/04_views.sql first and connect directly to the project PDB.

SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

SELECT * FROM vw_student_result_report
ORDER BY record_id
FETCH FIRST 25 ROWS ONLY;

SELECT * FROM vw_school_result_summary
ORDER BY school_code;

SELECT * FROM vw_student_result_readonly
ORDER BY record_id
FETCH FIRST 25 ROWS ONLY;
