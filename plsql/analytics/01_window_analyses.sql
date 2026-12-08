-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_window_analyses.sql
-- =====================================================
-- Connect directly to monday_28026_turinimana_exa_db before running.

SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- Question 1: Which source records rank highest within each school?
-- Decision: identify high-performing records for school-level review.
SELECT s.school_code,
       s.record_id,
       r.g3 AS final_grade,
       RANK() OVER (
         PARTITION BY s.school_code
         ORDER BY r.g3 DESC
       ) AS school_grade_rank
FROM student s
JOIN result r ON r.record_id = s.record_id
ORDER BY s.school_code, school_grade_rank, s.record_id;

-- Question 2: How does each student's final grade compare with the average
-- for the student's school?
-- Decision: compare school performance while preserving the student's grade.
SELECT s.school_code,
       s.record_id,
       r.g3 AS final_grade,
       ROUND(AVG(r.g3) OVER (PARTITION BY s.school_code), 2) AS school_average,
       ROUND(
         r.g3 - AVG(r.g3) OVER (PARTITION BY s.school_code),
         2
       ) AS difference_from_school_average
FROM student s
JOIN result r ON r.record_id = s.record_id
ORDER BY s.school_code, difference_from_school_average DESC, s.record_id;

-- Question 3: How does a row's grade compare with the previous source record
-- in deterministic record_id order within its school?
-- Important: record_id is not an exam date or a student's longitudinal history.
SELECT s.school_code,
       s.record_id,
       r.g3 AS final_grade,
       LAG(r.g3) OVER (
         PARTITION BY s.school_code
         ORDER BY s.record_id
       ) AS previous_source_record_grade,
       r.g3 - LAG(r.g3) OVER (
         PARTITION BY s.school_code
         ORDER BY s.record_id
       ) AS difference_from_previous_source_record
FROM student s
JOIN result r ON r.record_id = s.record_id
ORDER BY s.school_code, s.record_id;

-- Question 4: How does the running average evolve in source-record order?
-- Decision: inspect distribution shifts in the imported records. This is not
-- a time-series trend because the source has no exam dates.
SELECT s.school_code,
       s.record_id,
       r.g3 AS final_grade,
       ROUND(
         AVG(r.g3) OVER (
           PARTITION BY s.school_code
           ORDER BY s.record_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
         ),
         2
       ) AS running_school_average
FROM student s
JOIN result r ON r.record_id = s.record_id
ORDER BY s.school_code, s.record_id;
