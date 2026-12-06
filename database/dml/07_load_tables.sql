-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 07_load_tables.sql
-- =====================================================
-- Run once after 06_clean.sql. This loader deliberately does not infer a real
-- student/household identity from anonymous demographic attributes.

SET SERVEROUTPUT ON

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  v_stage_count PLS_INTEGER;
  v_existing_count PLS_INTEGER;
  v_rows PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_stage_count FROM stg_exam_data;
  IF v_stage_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20051, 'STG_EXAM_DATA is empty; import the source CSV first.');
  END IF;

  SELECT COUNT(*) INTO v_existing_count FROM student;
  IF v_existing_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20052,
      'Target tables already contain student rows; clear or use a fresh schema before loading.');
  END IF;

  INSERT INTO school (school_code, school_name)
  SELECT 'GP', 'Gabriel Pereira' FROM dual
  UNION ALL
  SELECT 'MS', 'Mousinho da Silveira' FROM dual;
  v_rows := SQL%ROWCOUNT;
  INSERT INTO load_audit (step_name, rows_affected)
  VALUES ('Loaded school parent rows', v_rows);
  DBMS_OUTPUT.PUT_LINE('School rows loaded: ' || v_rows);

  INSERT INTO household (
    source_stage_id, address_code, family_size_code, parent_status,
    mother_education, father_education, mother_job, father_job
  )
  SELECT stage_id, address, famsize, pstatus, TO_NUMBER(medu), TO_NUMBER(fedu),
         mjob, fjob
  FROM stg_exam_data;
  v_rows := SQL%ROWCOUNT;
  INSERT INTO load_audit (step_name, rows_affected)
  VALUES ('Loaded household profile parent rows', v_rows);
  DBMS_OUTPUT.PUT_LINE('Household profile rows loaded: ' || v_rows);
  IF v_rows <> v_stage_count THEN
    RAISE_APPLICATION_ERROR(-20054,
      'Household profile count does not match staging row count.');
  END IF;

  INSERT INTO student (
    source_stage_id, school_code, household_id, sex, age,
    travel_time, study_time, failures, absences
  )
  SELECT s.stage_id, s.school, h.household_id, s.sex, TO_NUMBER(s.age),
         TO_NUMBER(s.traveltime), TO_NUMBER(s.studytime),
         TO_NUMBER(s.failures), TO_NUMBER(s.absences)
  FROM stg_exam_data s
  JOIN household h ON h.source_stage_id = s.stage_id;
  v_rows := SQL%ROWCOUNT;
  INSERT INTO load_audit (step_name, rows_affected)
  VALUES ('Loaded student child rows', v_rows);
  DBMS_OUTPUT.PUT_LINE('Student rows loaded: ' || v_rows);
  IF v_rows <> v_stage_count THEN
    RAISE_APPLICATION_ERROR(-20055,
      'Student count does not match staging row count.');
  END IF;

  INSERT INTO result (record_id, g1, g2, g3)
  SELECT s.record_id, TO_NUMBER(stg.g1), TO_NUMBER(stg.g2), TO_NUMBER(stg.g3)
  FROM stg_exam_data stg
  JOIN student s ON s.source_stage_id = stg.stage_id;
  v_rows := SQL%ROWCOUNT;
  INSERT INTO load_audit (step_name, rows_affected)
  VALUES ('Loaded result child rows', v_rows);
  DBMS_OUTPUT.PUT_LINE('Result rows loaded: ' || v_rows);

  IF v_rows <> v_stage_count THEN
    RAISE_APPLICATION_ERROR(-20053,
      'Loaded result count does not match staging row count; transaction rolled back.');
  END IF;

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END;
/

SELECT 'STAGING' AS table_name, COUNT(*) AS row_count FROM stg_exam_data
UNION ALL SELECT 'SCHOOL', COUNT(*) FROM school
UNION ALL SELECT 'HOUSEHOLD', COUNT(*) FROM household
UNION ALL SELECT 'STUDENT', COUNT(*) FROM student
UNION ALL SELECT 'RESULT', COUNT(*) FROM result
ORDER BY table_name;
