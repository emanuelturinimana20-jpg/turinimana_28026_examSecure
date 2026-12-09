-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_policy_tests.sql
-- =====================================================
-- Run as the schema owner after installing the Phase VI tables, package,
-- function, and triggers. Test rows and the temporary holiday are rolled back;
-- autonomous audit records are intentionally retained.

SET SERVEROUTPUT ON
SET LINESIZE 220
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  v_run_started TIMESTAMP WITH TIME ZONE := SYSTIMESTAMP;
  v_record_id student.record_id%TYPE;
  v_weekday DATE;
  v_weekend DATE;
  v_holiday_date DATE;
  v_candidate DATE;
  v_existing_count PLS_INTEGER;
  v_attempt_count PLS_INTEGER;

  PROCEDURE assert_number(
    p_name IN VARCHAR2,
    p_expected IN NUMBER,
    p_actual IN NUMBER
  ) IS
  BEGIN
    IF p_expected <> p_actual THEN
      RAISE_APPLICATION_ERROR(
        -20980,
        p_name || ' failed; expected ' || p_expected ||
        ', got ' || p_actual || '.'
      );
    END IF;
    DBMS_OUTPUT.PUT_LINE(
      'PASS | ' || p_name || ' | expected=' || p_expected ||
      ' | actual=' || p_actual
    );
  END assert_number;

  PROCEDURE expect_denied(
    p_name IN VARCHAR2,
    p_statement IN VARCHAR2
  ) IS
  BEGIN
    EXECUTE IMMEDIATE p_statement;
    RAISE_APPLICATION_ERROR(-20981, p_name || ' was unexpectedly allowed.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20060 THEN
        DBMS_OUTPUT.PUT_LINE(
          'PASS | ' || p_name || ' | denied with ' || SQLERRM
        );
      ELSE
        DBMS_OUTPUT.PUT_LINE(
          'FAIL | ' || p_name || ' | unexpected error ' || SQLERRM
        );
        RAISE;
      END IF;
  END expect_denied;

BEGIN
  SAVEPOINT phase6_policy_tests;
  SELECT MIN(record_id) INTO v_record_id FROM student;
  IF v_record_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20982, 'STUDENT must contain a test row.');
  END IF;

  v_weekday := TRUNC(SYSDATE, 'IW');
  pkg_examsecure_guard.set_test_date(v_weekday);
  assert_number('Monday is restricted', 1, fn_is_restricted_day());

  expect_denied(
    'SCHOOL INSERT on weekday',
    'INSERT INTO school (school_code, school_name) ' ||
    'VALUES (''ZZ'', ''Phase VI policy test'')'
  );
  expect_denied(
    'SCHOOL UPDATE on weekday',
    'UPDATE school SET school_name = school_name WHERE 1 = 0'
  );
  expect_denied(
    'SCHOOL DELETE on weekday',
    'DELETE FROM school WHERE 1 = 0'
  );

  expect_denied(
    'HOUSEHOLD INSERT on weekday',
    'INSERT INTO household (source_stage_id, address_code, family_size_code, ' ||
    'parent_status, mother_education, father_education, mother_job, father_job) ' ||
    'VALUES (-9282601, ''U'', ''LE3'', ''T'', 1, 1, ''other'', ''other'')'
  );
  expect_denied(
    'HOUSEHOLD UPDATE on weekday',
    'UPDATE household SET mother_job = mother_job WHERE 1 = 0'
  );
  expect_denied(
    'HOUSEHOLD DELETE on weekday',
    'DELETE FROM household WHERE 1 = 0'
  );

  expect_denied(
    'STUDENT INSERT on weekday',
    'INSERT INTO student (source_stage_id, school_code, sex, age, travel_time, ' ||
    'study_time, failures, absences) ' ||
    'VALUES (-9282602, ''GP'', ''F'', 18, 1, 2, 0, 0)'
  );
  expect_denied(
    'STUDENT UPDATE on weekday',
    'UPDATE student SET absences = absences WHERE 1 = 0'
  );
  expect_denied(
    'STUDENT DELETE on weekday',
    'DELETE FROM student WHERE 1 = 0'
  );

  expect_denied(
    'RESULT INSERT on weekday',
    'INSERT INTO result (record_id, g1, g2, g3) VALUES (' ||
    TO_CHAR(v_record_id) || ', 10, 10, 10)'
  );
  expect_denied(
    'RESULT UPDATE on weekday',
    'UPDATE result SET g1 = g1 WHERE 1 = 0'
  );
  expect_denied(
    'RESULT DELETE on weekday',
    'DELETE FROM result WHERE 1 = 0'
  );

  v_weekend := TRUNC(SYSDATE, 'IW') + 5;
  FOR i IN 1 .. 52 LOOP
    SELECT COUNT(*)
    INTO v_existing_count
    FROM holidays
    WHERE holiday_date = v_weekend;
    EXIT WHEN v_existing_count = 0;
    v_weekend := v_weekend + 7;
  END LOOP;
  IF v_existing_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20983, 'Could not find a non-holiday Saturday.');
  END IF;

  pkg_examsecure_guard.set_test_date(v_weekend);
  assert_number('Non-holiday Saturday is allowed', 0, fn_is_restricted_day());
  INSERT INTO student (
    source_stage_id,
    school_code,
    sex,
    age,
    travel_time,
    study_time,
    failures,
    absences
  )
  VALUES (
    -9282603,
    'GP',
    'F',
    18,
    1,
    2,
    0,
    0
  );
  DBMS_OUTPUT.PUT_LINE(
    'PASS | STUDENT INSERT on non-holiday Saturday was allowed.'
  );

  v_candidate := TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM');
  FOR i IN 0 .. 27 LOOP
    v_holiday_date := v_candidate + i;
    IF v_holiday_date - TRUNC(v_holiday_date, 'IW') >= 5 THEN
      SELECT COUNT(*)
      INTO v_existing_count
      FROM holidays
      WHERE holiday_date = v_holiday_date;
      EXIT WHEN v_existing_count = 0;
    END IF;
  END LOOP;
  IF v_existing_count <> 0 THEN
    RAISE_APPLICATION_ERROR(
      -20984,
      'Could not find an unlisted weekend date in the upcoming month.'
    );
  END IF;

  INSERT INTO holidays (holiday_date, holiday_name)
  VALUES (v_holiday_date, 'Phase VI test holiday');
  pkg_examsecure_guard.set_test_date(v_holiday_date);
  assert_number('Listed weekend holiday is restricted', 1, fn_is_restricted_day());
  expect_denied(
    'STUDENT INSERT on a listed public holiday',
    'INSERT INTO student (source_stage_id, school_code, sex, age, travel_time, ' ||
    'study_time, failures, absences) ' ||
    'VALUES (-9282604, ''GP'', ''F'', 18, 1, 2, 0, 0)'
  );

  pkg_examsecure_guard.clear_test_date;
  ROLLBACK TO phase6_policy_tests;

  SELECT COUNT(*)
  INTO v_attempt_count
  FROM examsecure_audit_log
  WHERE event_time >= v_run_started
    AND table_name IN ('SCHOOL', 'HOUSEHOLD', 'STUDENT', 'RESULT')
    AND operation IN ('INSERT', 'UPDATE', 'DELETE')
    AND result IN ('ALLOWED', 'DENIED');

  IF v_attempt_count < 14 THEN
    RAISE_APPLICATION_ERROR(
      -20988,
      'Expected at least 14 retained policy audit rows; found ' ||
      v_attempt_count || '.'
    );
  END IF;

  DBMS_OUTPUT.PUT_LINE(
    'PASS | policy test audit records retained | attempts=' || v_attempt_count
  );
  DBMS_OUTPUT.PUT_LINE(
    'PASS | all policy test data and the temporary holiday were rolled back.'
  );
EXCEPTION
  WHEN OTHERS THEN
    pkg_examsecure_guard.clear_test_date;
    ROLLBACK TO phase6_policy_tests;
    RAISE;
END;
/

SELECT audit_id,
       database_user,
       table_name,
       operation,
       result,
       rows_seen,
       details
FROM examsecure_audit_log
WHERE event_time >= SYSTIMESTAMP - INTERVAL '5' MINUTE
ORDER BY audit_id;
