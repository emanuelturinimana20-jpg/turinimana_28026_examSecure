-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 08_constraint_tests.sql
-- =====================================================
-- Run after data loading. Expected failures are caught and reported; any
-- unexpected Oracle error is re-raised. The default-value probe is rolled back.

SET SERVEROUTPUT ON

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  PROCEDURE expect_rejection(
    p_label IN VARCHAR2,
    p_expected_code IN PLS_INTEGER,
    p_statement IN VARCHAR2
  ) IS
  BEGIN
    EXECUTE IMMEDIATE p_statement;
    RAISE_APPLICATION_ERROR(-20999, p_label || ' unexpectedly succeeded.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = p_expected_code THEN
        DBMS_OUTPUT.PUT_LINE(p_label || ' rejected as expected: ' || SQLERRM);
      ELSE
        RAISE;
      END IF;
  END;

  v_source_stage_id NUMBER;
  v_record_id NUMBER;
  v_default_time TIMESTAMP;
BEGIN
  expect_rejection(
    'Primary key',
    -1,
    q'[INSERT INTO school (school_code, school_name)
       SELECT school_code, 'Duplicate primary key'
       FROM school WHERE ROWNUM = 1]'
  );

  expect_rejection(
    'Unique source-stage key',
    -1,
    q'[INSERT INTO household (
         source_stage_id, address_code, family_size_code, parent_status,
         mother_education, father_education, mother_job, father_job
       )
       SELECT source_stage_id, address_code, family_size_code, parent_status,
              mother_education, father_education, mother_job, father_job
       FROM household WHERE ROWNUM = 1]'
  );

  expect_rejection(
    'Foreign key',
    -2291,
    q'[INSERT INTO student (
         source_stage_id, school_code, household_id, sex, age,
         travel_time, study_time, failures, absences
       ) VALUES (999999991, 'GP', 999999991, 'F', 15, 1, 1, 0, 0)]'
  );

  expect_rejection(
    'NOT NULL',
    -1400,
    q'[INSERT INTO student (
         source_stage_id, school_code, household_id, sex, age,
         travel_time, study_time, failures, absences
       ) VALUES (999999992, 'GP', NULL, NULL, 15, 1, 1, 0, 0)]'
  );

  expect_rejection(
    'CHECK',
    -2290,
    q'[INSERT INTO student (
         source_stage_id, school_code, household_id, sex, age,
         travel_time, study_time, failures, absences
       ) VALUES (999999993, 'GP', NULL, 'F', 99, 1, 1, 0, 0)]'
  );

  SELECT source_stage_id INTO v_source_stage_id
  FROM student WHERE ROWNUM = 1;
  expect_rejection(
    'Unique student source key',
    -1,
    'INSERT INTO student (source_stage_id, school_code, household_id, sex, ' ||
    'age, travel_time, study_time, failures, absences) ' ||
    'SELECT source_stage_id, ''GP'', NULL, ''F'', 15, 1, 1, 0, 0 ' ||
    'FROM student WHERE source_stage_id = ' || TO_CHAR(v_source_stage_id)
  );

  SAVEPOINT before_default_probe;
  INSERT INTO student (
    source_stage_id, school_code, sex, age, travel_time, study_time, failures, absences
  ) VALUES (999999994, 'GP', 'F', 15, 1, 1, 0, 0)
  RETURNING record_id INTO v_record_id;

  INSERT INTO result (record_id, g1, g2, g3)
  VALUES (v_record_id, 10, 10, 10);

  SELECT recorded_at INTO v_default_time
  FROM result WHERE record_id = v_record_id;
  IF v_default_time IS NULL THEN
    RAISE_APPLICATION_ERROR(-20998, 'RESULT.RECORDED_AT default was not applied.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('DEFAULT timestamp applied: ' ||
    TO_CHAR(v_default_time, 'YYYY-MM-DD HH24:MI:SS.FF'));
  ROLLBACK TO before_default_probe;
END;
/

SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
WHERE table_name IN ('SCHOOL', 'HOUSEHOLD', 'STUDENT', 'RESULT')
ORDER BY table_name, constraint_type, constraint_name;
