-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_plsql_tests.sql
-- =====================================================
-- Run after all Phase V setup, package, function, and procedure scripts.
-- Tests use a savepoint and roll back all changes before returning.

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  v_min_grade NUMBER;
  v_max_grade NUMBER;
  v_pass_grade NUMBER;
  v_max_absences NUMBER;
  v_record_id NUMBER;
  v_existing_student_id NUMBER;
  v_result_id NUMBER;
  v_existing_result_id NUMBER;
  v_school_code VARCHAR2(2);
  v_grade NUMBER;
  v_old_grade NUMBER;
  v_new_grade NUMBER;
  v_expected_absences NUMBER;
  v_actual_absences NUMBER;
  v_absences NUMBER;
  v_expected_average NUMBER;
  v_updated PLS_INTEGER;
  v_skipped PLS_INTEGER;
  v_total PLS_INTEGER;
  v_before_students PLS_INTEGER;
  v_after_students PLS_INTEGER;
  v_before_results PLS_INTEGER;
  v_after_results PLS_INTEGER;

  PROCEDURE assert_number(
    p_name IN VARCHAR2,
    p_expected IN NUMBER,
    p_actual IN NUMBER
  ) IS
  BEGIN
    IF p_expected IS NULL AND p_actual IS NULL THEN
      DBMS_OUTPUT.PUT_LINE(
        'PASS | ' || p_name || ' | expected=NULL | actual=NULL'
      );
    ELSIF p_expected IS NULL OR p_actual IS NULL
       OR ABS(p_expected - p_actual) > 0.0001 THEN
      RAISE_APPLICATION_ERROR(
        -20991,
        p_name || ' failed; expected ' || NVL(TO_CHAR(p_expected), 'NULL') ||
        ', got ' || NVL(TO_CHAR(p_actual), 'NULL')
      );
    ELSE
      DBMS_OUTPUT.PUT_LINE(
        'PASS | ' || p_name || ' | expected=' || TO_CHAR(p_expected) ||
        ' | actual=' || TO_CHAR(p_actual)
      );
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END assert_number;

  PROCEDURE assert_text(
    p_name IN VARCHAR2,
    p_expected IN VARCHAR2,
    p_actual IN VARCHAR2
  ) IS
  BEGIN
    IF p_expected IS NULL AND p_actual IS NULL THEN
      DBMS_OUTPUT.PUT_LINE(
        'PASS | ' || p_name || ' | expected=NULL | actual=NULL'
      );
    ELSIF p_expected IS NULL OR p_actual IS NULL
       OR p_expected <> p_actual THEN
      RAISE_APPLICATION_ERROR(
        -20992,
        p_name || ' failed; expected ' || NVL(p_expected, 'NULL') ||
        ', got ' || NVL(p_actual, 'NULL')
      );
    ELSE
      DBMS_OUTPUT.PUT_LINE(
        'PASS | ' || p_name || ' | expected=' || p_expected ||
        ' | actual=' || p_actual
      );
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END assert_text;

  PROCEDURE expect_error(
    p_name IN VARCHAR2,
    p_expected_code IN PLS_INTEGER,
    p_block IN VARCHAR2
  ) IS
  BEGIN
    EXECUTE IMMEDIATE p_block;
    RAISE_APPLICATION_ERROR(-20990, p_name || ' unexpectedly succeeded.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = p_expected_code THEN
        DBMS_OUTPUT.PUT_LINE(
          'PASS | ' || p_name || ' | expected SQLCODE=' ||
          p_expected_code || ' | actual SQLCODE=' || SQLCODE ||
          ' | ' || SQLERRM
        );
      ELSE
        DBMS_OUTPUT.PUT_LINE(
          'FAIL | ' || p_name || ' | expected SQLCODE=' ||
          p_expected_code || ' | actual SQLCODE=' || SQLCODE ||
          ' | ' || SQLERRM
        );
        RAISE;
      END IF;
  END expect_error;

BEGIN
  SAVEPOINT phase5_test_start;

  SELECT numeric_value INTO v_min_grade
  FROM examsecure_rules WHERE rule_code = 'MIN_GRADE';
  SELECT numeric_value INTO v_max_grade
  FROM examsecure_rules WHERE rule_code = 'MAX_GRADE';
  SELECT numeric_value INTO v_pass_grade
  FROM examsecure_rules WHERE rule_code = 'PASS_GRADE';
  SELECT numeric_value INTO v_max_absences
  FROM examsecure_rules WHERE rule_code = 'MAX_ABSENCES';

  SELECT COUNT(*) INTO v_before_students FROM student;
  SELECT COUNT(*) INTO v_before_results FROM result;

  -- Function normal, boundary, edge, and invalid-input tests.
  assert_number('fn_is_valid_grade lower boundary', 1,
    fn_is_valid_grade(v_min_grade));
  assert_number('fn_is_valid_grade upper boundary', 1,
    fn_is_valid_grade(v_max_grade));
  assert_number('fn_is_valid_grade below boundary', 0,
    fn_is_valid_grade(v_min_grade - 1));
  assert_number('fn_is_valid_grade above boundary', 0,
    fn_is_valid_grade(v_max_grade + 1));
  assert_number('fn_is_valid_grade null input', 0,
    fn_is_valid_grade(CAST(NULL AS NUMBER)));
  assert_number('package grade validator matches wrapper', 1,
    pkg_examsecure.is_valid_grade(v_min_grade));

  assert_text('fn_grade_band at pass threshold', 'PASS',
    fn_grade_band(v_pass_grade));
  IF v_pass_grade > v_min_grade THEN
    assert_text('fn_grade_band immediately below threshold', 'BELOW_PASS',
      fn_grade_band(v_pass_grade - 1));
  END IF;
  expect_error(
    'fn_grade_band rejects out-of-range grade',
    -20001,
    'DECLARE v_band VARCHAR2(20); BEGIN v_band := fn_grade_band(' ||
      TO_CHAR(v_max_grade + 1) || '); END;'
  );

  SELECT MIN(record_id) INTO v_record_id FROM student;
  SELECT MIN(school_code) INTO v_school_code FROM school;
  SELECT g3 INTO v_grade FROM result WHERE record_id = v_record_id;
  assert_number('fn_final_grade returns stored G3', v_grade,
    fn_final_grade(v_record_id));

  SELECT AVG(r.g3)
  INTO v_expected_average
  FROM student s
  JOIN result r ON r.record_id = s.record_id
  WHERE s.school_code = v_school_code;
  assert_number('fn_school_average matches SQL AVG', v_expected_average,
    fn_school_average(v_school_code));

  expect_error(
    'fn_final_grade rejects a missing source record',
    -20002,
    'DECLARE v_grade result.g3%TYPE; BEGIN v_grade := fn_final_grade(9999999999); END;'
  );
  expect_error(
    'fn_school_average rejects an unknown school',
    -20004,
    'DECLARE v_average NUMBER; BEGIN v_average := fn_school_average(''ZZ''); END;'
  );

  -- Create one temporary student so the result-insert procedure can succeed.
  INSERT INTO student (
    source_stage_id, school_code, sex, age, travel_time, study_time,
    failures, absences
  ) VALUES (
    9999999999, v_school_code, 'F', 15, 1, 1, 0, 0
  )
  RETURNING record_id INTO v_record_id;

  v_grade := TRUNC((v_min_grade + v_max_grade) / 2);
  pr_record_result(v_record_id, v_grade, v_grade, v_grade, v_result_id);
  SELECT COUNT(*) INTO v_total FROM result WHERE result_id = v_result_id;
  assert_number('pr_record_result inserts one result', 1, v_total);
  assert_number('record_result OUT result ID is usable', v_grade,
    fn_final_grade(v_record_id));

  expect_error(
    'pr_record_result rejects duplicate result',
    -20011,
    'DECLARE v_id result.result_id%TYPE; BEGIN pr_record_result(' ||
      TO_CHAR(v_record_id) || ', ' || TO_CHAR(v_grade) || ', ' ||
      TO_CHAR(v_grade) || ', ' || TO_CHAR(v_grade) || ', v_id); END;'
  );
  expect_error(
    'pr_record_result rejects missing student',
    -20010,
    'DECLARE v_id result.result_id%TYPE; BEGIN pr_record_result(9999999999, ' ||
      TO_CHAR(v_grade) || ', ' || TO_CHAR(v_grade) || ', ' ||
      TO_CHAR(v_grade) || ', v_id); END;'
  );
  expect_error(
    'pr_record_result rejects an invalid grade',
    -20001,
    'DECLARE v_id result.result_id%TYPE; BEGIN pr_record_result(' ||
      TO_CHAR(v_record_id) || ', ' || TO_CHAR(v_max_grade + 1) || ', ' ||
      TO_CHAR(v_grade) || ', ' || TO_CHAR(v_grade) || ', v_id); END;'
  );

  -- Procedure update normal path and boundary/input errors.
  SELECT result_id, g1
  INTO v_existing_result_id, v_old_grade
  FROM result
  WHERE record_id = (SELECT MIN(record_id) FROM student WHERE record_id <> v_record_id);

  IF v_old_grade < v_max_grade THEN
    v_new_grade := v_old_grade + 1;
  ELSIF v_old_grade > v_min_grade THEN
    v_new_grade := v_old_grade - 1;
  ELSE
    v_new_grade := v_old_grade;
  END IF;

  pr_update_grade(v_existing_result_id, 'G1', v_new_grade, v_grade);
  assert_number('pr_update_grade OUT returns prior G1', v_old_grade, v_grade);
  SELECT g1 INTO v_grade FROM result WHERE result_id = v_existing_result_id;
  assert_number('pr_update_grade stores requested G1', v_new_grade, v_grade);
  pr_update_grade(v_existing_result_id, 'G1', v_min_grade, v_old_grade);
  SELECT g1 INTO v_grade FROM result WHERE result_id = v_existing_result_id;
  assert_number('pr_update_grade accepts lower grade boundary', v_min_grade, v_grade);
  pr_update_grade(v_existing_result_id, 'G1', v_max_grade, v_old_grade);
  SELECT g1 INTO v_grade FROM result WHERE result_id = v_existing_result_id;
  assert_number('pr_update_grade accepts upper grade boundary', v_max_grade, v_grade);

  expect_error(
    'pr_update_grade rejects invalid component',
    -20012,
    'DECLARE v_old result.g3%TYPE; BEGIN pr_update_grade(' ||
      TO_CHAR(v_existing_result_id) || ', ''G4'', ' ||
      TO_CHAR(v_new_grade) || ', v_old); END;'
  );
  expect_error(
    'pr_update_grade rejects null component',
    -20012,
    'DECLARE v_old result.g3%TYPE; BEGIN pr_update_grade(' ||
      TO_CHAR(v_existing_result_id) || ', NULL, ' ||
      TO_CHAR(v_new_grade) || ', v_old); END;'
  );
  expect_error(
    'pr_update_grade rejects invalid grade',
    -20001,
    'DECLARE v_old result.g3%TYPE; BEGIN pr_update_grade(' ||
      TO_CHAR(v_existing_result_id) || ', ''G1'', ' ||
      TO_CHAR(v_max_grade + 1) || ', v_old); END;'
  );
  expect_error(
    'pr_update_grade rejects missing result',
    -20013,
    'DECLARE v_old result.g3%TYPE; BEGIN pr_update_grade(9999999999, ''G1'', ' ||
      TO_CHAR(v_grade) || ', v_old); END;'
  );

  -- IN OUT correction accepts the replacement and returns the previous value.
  SELECT MIN(record_id)
  INTO v_existing_student_id
  FROM student
  WHERE record_id <> v_record_id;
  SELECT absences
  INTO v_expected_absences
  FROM student
  WHERE record_id = v_existing_student_id;
  IF v_expected_absences < v_max_absences THEN
    v_absences := v_expected_absences + 1;
  ELSIF v_expected_absences > 0 THEN
    v_absences := v_expected_absences - 1;
  ELSE
    v_absences := v_expected_absences;
  END IF;
  pr_correct_absences(
    v_existing_student_id,
    v_absences
  );
  assert_number('pr_correct_absences IN OUT returns previous count',
    v_expected_absences, v_absences);
  SELECT absences INTO v_actual_absences
  FROM student WHERE record_id = v_existing_student_id;
  assert_number('pr_correct_absences stores requested count',
    CASE WHEN v_expected_absences < v_max_absences
      THEN v_expected_absences + 1
      WHEN v_expected_absences > 0 THEN v_expected_absences - 1
      ELSE v_expected_absences
    END,
    v_actual_absences);
  v_absences := v_max_absences;
  pr_correct_absences(v_existing_student_id, v_absences);
  assert_number('pr_correct_absences accepts upper boundary and returns old count',
    v_expected_absences + CASE
      WHEN v_expected_absences < v_max_absences THEN 1
      WHEN v_expected_absences > 0 THEN -1
      ELSE 0
    END,
    v_absences);
  v_absences := 0;
  pr_correct_absences(v_existing_student_id, v_absences);
  assert_number('pr_correct_absences accepts lower boundary', v_max_absences,
    v_absences);

  expect_error(
    'pr_correct_absences rejects value above configured maximum',
    -20015,
    'DECLARE v_absences student.absences%TYPE := ' ||
      TO_CHAR(v_max_absences + 1) ||
      '; BEGIN pr_correct_absences(' ||
      TO_CHAR(v_existing_student_id) ||
      ', v_absences); END;'
  );
  expect_error(
    'pr_correct_absences rejects missing student',
    -20014,
    'DECLARE v_absences student.absences%TYPE := 0; BEGIN ' ||
      'pr_correct_absences(9999999999, v_absences); END;'
  );

  -- Exercise the explicit cursor, BULK COLLECT, and FORALL procedure.
  SELECT COUNT(*)
  INTO v_total
  FROM student s
  JOIN result r ON r.record_id = s.record_id
  WHERE s.school_code = v_school_code;
  pr_adjust_school_grades(v_school_code, 1, v_updated, v_skipped);
  assert_number(
    'pr_adjust_school_grades accounts for every school result',
    v_total,
    v_updated + v_skipped
  );
  DBMS_OUTPUT.PUT_LINE(
    'PASS | bulk adjustment counts | updated=' || v_updated ||
    ' | skipped at configured boundaries=' || v_skipped
  );

  pr_adjust_school_grades(v_school_code, 0, v_updated, v_skipped);
  assert_number('bulk adjustment zero-delta edge updates every row', v_total, v_updated);
  assert_number('bulk adjustment zero-delta edge skips no rows', 0, v_skipped);
  pr_adjust_school_grades(
    v_school_code,
    v_max_grade - v_min_grade,
    v_updated,
    v_skipped
  );
  assert_number(
    'bulk adjustment accepts upper delta boundary',
    v_total,
    v_updated + v_skipped
  );

  expect_error(
    'pr_adjust_school_grades rejects unknown school',
    -20021,
    'DECLARE v_updated PLS_INTEGER; v_skipped PLS_INTEGER; BEGIN ' ||
      'pr_adjust_school_grades(''ZZ'', 1, v_updated, v_skipped); END;'
  );
  expect_error(
    'pr_adjust_school_grades rejects adjustment outside scale',
    -20020,
    'DECLARE v_updated PLS_INTEGER; v_skipped PLS_INTEGER; BEGIN ' ||
      'pr_adjust_school_grades(''' || v_school_code || ''', ' ||
      TO_CHAR(v_max_grade - v_min_grade + 1) ||
      ', v_updated, v_skipped); END;'
  );

  -- A later failure followed by caller rollback undoes an earlier successful
  -- change; the package never commits on behalf of its caller.
  SAVEPOINT phase5_partial_work;
  SELECT g2 INTO v_old_grade
  FROM result
  WHERE result_id = v_existing_result_id;
  IF v_old_grade < v_max_grade THEN
    v_new_grade := v_old_grade + 1;
  ELSIF v_old_grade > v_min_grade THEN
    v_new_grade := v_old_grade - 1;
  ELSE
    v_new_grade := v_old_grade;
  END IF;
  pr_update_grade(v_existing_result_id, 'G2', v_new_grade, v_grade);
  expect_error(
    'later operation fails after a successful update',
    -20021,
    'DECLARE v_updated PLS_INTEGER; v_skipped PLS_INTEGER; BEGIN ' ||
      'pr_adjust_school_grades(''ZZ'', 1, v_updated, v_skipped); END;'
  );
  ROLLBACK TO phase5_partial_work;
  SELECT g2 INTO v_grade FROM result WHERE result_id = v_existing_result_id;
  assert_number('caller rollback removes earlier uncommitted update',
    v_old_grade, v_grade);

  ROLLBACK TO phase5_test_start;
  SELECT COUNT(*) INTO v_after_students FROM student;
  SELECT COUNT(*) INTO v_after_results FROM result;
  assert_number('test rollback restores student count', v_before_students, v_after_students);
  assert_number('test rollback restores result count', v_before_results, v_after_results);

  DBMS_OUTPUT.PUT_LINE('PASS | all Phase V tests completed; test data rolled back.');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO phase5_test_start;
    DBMS_OUTPUT.PUT_LINE('FAIL | Phase V test run stopped | ' || SQLERRM);
    RAISE;
END;
/
