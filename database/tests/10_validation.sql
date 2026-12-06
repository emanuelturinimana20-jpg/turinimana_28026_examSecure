-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 10_validation.sql
-- =====================================================
-- Run with SQL Developer connected directly to the project PDB.

SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

SELECT 'STAGING' AS table_name, COUNT(*) AS row_count FROM stg_exam_data
UNION ALL SELECT 'SCHOOL', COUNT(*) FROM school
UNION ALL SELECT 'HOUSEHOLD', COUNT(*) FROM household
UNION ALL SELECT 'STUDENT', COUNT(*) FROM student
UNION ALL SELECT 'RESULT', COUNT(*) FROM result
ORDER BY table_name;

SELECT 'STAGING_TO_STUDENT' AS comparison,
       (SELECT COUNT(*) FROM stg_exam_data) AS source_count,
       (SELECT COUNT(*) FROM student) AS target_count
FROM dual
UNION ALL
SELECT 'STUDENT_TO_RESULT',
       (SELECT COUNT(*) FROM student),
       (SELECT COUNT(*) FROM result)
FROM dual;

SELECT COUNT(*) AS students_without_school
FROM student s
WHERE NOT EXISTS (
  SELECT 1 FROM school sch WHERE sch.school_code = s.school_code
);

SELECT COUNT(*) AS results_without_student
FROM result r
WHERE NOT EXISTS (
  SELECT 1 FROM student s WHERE s.record_id = r.record_id
);

SELECT COUNT(*) AS students_without_household_profile
FROM student s
WHERE s.household_id IS NOT NULL AND NOT EXISTS (
  SELECT 1 FROM household h WHERE h.household_id = s.household_id
);

SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
WHERE table_name IN ('SCHOOL', 'HOUSEHOLD', 'STUDENT', 'RESULT', 'STG_EXAM_DATA')
ORDER BY table_name, constraint_type, constraint_name;

SELECT step_name, rows_affected, recorded_at
FROM load_audit
ORDER BY audit_id;

SELECT sch.school_name, s.sex, COUNT(*) AS student_count,
       ROUND(AVG(r.g3), 2) AS average_final_grade
FROM school sch
JOIN student s ON s.school_code = sch.school_code
JOIN result r ON r.record_id = s.record_id
GROUP BY sch.school_name, s.sex
ORDER BY sch.school_name, s.sex;

SELECT record_id, school_name, final_grade
FROM vw_student_result_readonly
WHERE final_grade > (
  SELECT AVG(g3) FROM result
)
ORDER BY final_grade DESC, record_id;

DECLARE
  v_invalid_constraints PLS_INTEGER;
  v_orphans PLS_INTEGER;
  v_result_orphans PLS_INTEGER;
  v_household_orphans PLS_INTEGER;
  v_stage_rows PLS_INTEGER;
  v_household_rows PLS_INTEGER;
  v_student_rows PLS_INTEGER;
  v_result_rows PLS_INTEGER;
  v_school_rows PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_invalid_constraints
  FROM user_constraints
  WHERE table_name IN ('SCHOOL', 'HOUSEHOLD', 'STUDENT', 'RESULT', 'STG_EXAM_DATA')
    AND (status <> 'ENABLED' OR validated <> 'VALIDATED');

  SELECT COUNT(*) INTO v_orphans
  FROM student s
  WHERE NOT EXISTS (SELECT 1 FROM school sch WHERE sch.school_code = s.school_code);
  SELECT COUNT(*) INTO v_result_orphans
  FROM result r
  WHERE NOT EXISTS (SELECT 1 FROM student s WHERE s.record_id = r.record_id);
  SELECT COUNT(*) INTO v_household_orphans
  FROM student s
  WHERE s.household_id IS NOT NULL
    AND NOT EXISTS (
      SELECT 1 FROM household h WHERE h.household_id = s.household_id
    );
  v_orphans := v_orphans + v_result_orphans + v_household_orphans;

  SELECT COUNT(*) INTO v_stage_rows FROM stg_exam_data;
  SELECT COUNT(*) INTO v_school_rows FROM school;
  SELECT COUNT(*) INTO v_household_rows FROM household;
  SELECT COUNT(*) INTO v_student_rows FROM student;
  SELECT COUNT(*) INTO v_result_rows FROM result;

  IF v_invalid_constraints > 0 OR v_orphans > 0
     OR v_stage_rows <> 649 OR v_school_rows <> 2
     OR v_stage_rows <> v_household_rows
     OR v_stage_rows <> v_student_rows OR v_student_rows <> v_result_rows THEN
    RAISE_APPLICATION_ERROR(-20061,
      'Validation failed; inspect constraint states, row counts, and orphan queries above.');
  END IF;

  DBMS_OUTPUT.PUT_LINE('PASS: all constraints ENABLED and VALIDATED; no orphans; row counts match.');
END;
/
