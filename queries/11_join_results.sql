-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 11_join_results.sql
-- =====================================================
-- Connect directly to monday_28026_turinimana_exa_db before running.

SET LINESIZE 200
SET PAGESIZE 50

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

SELECT s.record_id,
       sch.school_name,
       s.sex,
       s.age,
       h.address_code,
       h.family_size_code,
       r.g1,
       r.g2,
       r.g3
FROM student s
JOIN school sch ON sch.school_code = s.school_code
LEFT JOIN household h ON h.household_id = s.household_id
JOIN result r ON r.record_id = s.record_id
ORDER BY s.record_id
FETCH FIRST 25 ROWS ONLY;
