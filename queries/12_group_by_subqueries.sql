-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 12_group_by_subqueries.sql
-- =====================================================
-- Connect directly to monday_28026_turinimana_exa_db before running.

SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- GROUP BY: compare historical final-grade summaries by school and sex.
SELECT sch.school_name,
       s.sex,
       COUNT(*) AS result_count,
       ROUND(AVG(r.g3), 2) AS average_final_grade,
       MIN(r.g3) AS lowest_grade,
       MAX(r.g3) AS highest_grade
FROM school sch
JOIN student s ON s.school_code = sch.school_code
JOIN result r ON r.record_id = s.record_id
GROUP BY sch.school_name, s.sex
ORDER BY sch.school_name, s.sex;

-- Subquery: source records with a final grade above the overall average.
SELECT s.record_id, sch.school_name, r.g3
FROM student s
JOIN school sch ON sch.school_code = s.school_code
JOIN result r ON r.record_id = s.record_id
WHERE r.g3 > (SELECT AVG(g3) FROM result)
ORDER BY r.g3 DESC, s.record_id
FETCH FIRST 25 ROWS ONLY;

-- Correlated subquery: students whose grade is above their school's average.
SELECT s.record_id, sch.school_name, r.g3
FROM student s
JOIN school sch ON sch.school_code = s.school_code
JOIN result r ON r.record_id = s.record_id
WHERE r.g3 > (
  SELECT AVG(r2.g3)
  FROM student s2
  JOIN result r2 ON r2.record_id = s2.record_id
  WHERE s2.school_code = s.school_code
)
ORDER BY sch.school_name, r.g3 DESC;
