-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 04_views.sql
-- =====================================================
-- Run after the core tables and constraints have been created.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE VIEW vw_student_result_report AS
SELECT s.record_id,
       s.school_code,
       sch.school_name,
       s.sex,
       s.age,
       h.address_code,
       h.family_size_code,
       r.g1,
       r.g2,
       r.g3,
       r.recorded_at
FROM student s
JOIN school sch ON sch.school_code = s.school_code
LEFT JOIN household h ON h.household_id = s.household_id
JOIN result r ON r.record_id = s.record_id;

CREATE OR REPLACE VIEW vw_school_result_summary AS
SELECT sch.school_code,
       sch.school_name,
       COUNT(r.result_id) AS result_count,
       ROUND(AVG(r.g3), 2) AS average_final_grade,
       SUM(CASE WHEN r.g3 >= 10 THEN 1 ELSE 0 END) AS passing_count
FROM school sch
JOIN student s ON s.school_code = sch.school_code
JOIN result r ON r.record_id = s.record_id
GROUP BY sch.school_code, sch.school_name;

CREATE OR REPLACE VIEW vw_student_result_readonly AS
SELECT s.record_id,
       sch.school_name,
       s.sex,
       s.age,
       r.g3 AS final_grade
FROM student s
JOIN school sch ON sch.school_code = s.school_code
JOIN result r ON r.record_id = s.record_id
WITH READ ONLY;
