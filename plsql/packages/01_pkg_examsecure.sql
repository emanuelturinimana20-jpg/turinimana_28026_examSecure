-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_pkg_examsecure.sql
-- =====================================================
-- Run after setup/01_create_rules.sql, connected directly to the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE PACKAGE pkg_examsecure AS
  FUNCTION is_valid_grade(
    p_grade IN result.g3%TYPE
  ) RETURN NUMBER;

  FUNCTION grade_band(
    p_grade IN result.g3%TYPE
  ) RETURN VARCHAR2;

  FUNCTION final_grade_for(
    p_record_id IN student.record_id%TYPE
  ) RETURN result.g3%TYPE;

  FUNCTION school_average_for(
    p_school_code IN school.school_code%TYPE
  ) RETURN NUMBER;

  PROCEDURE record_result(
    p_record_id IN student.record_id%TYPE,
    p_g1 IN result.g1%TYPE,
    p_g2 IN result.g2%TYPE,
    p_g3 IN result.g3%TYPE,
    p_result_id OUT result.result_id%TYPE
  );

  PROCEDURE update_grade(
    p_result_id IN result.result_id%TYPE,
    p_component IN VARCHAR2,
    p_new_grade IN result.g3%TYPE,
    p_old_grade OUT result.g3%TYPE
  );

  PROCEDURE correct_absences(
    p_record_id IN student.record_id%TYPE,
    p_absences IN OUT student.absences%TYPE
  );

  PROCEDURE adjust_school_grades(
    p_school_code IN school.school_code%TYPE,
    p_point_delta IN result.g3%TYPE,
    p_rows_updated OUT PLS_INTEGER,
    p_rows_skipped OUT PLS_INTEGER
  );
END pkg_examsecure;
/

CREATE OR REPLACE PACKAGE BODY pkg_examsecure AS
  c_bulk_limit CONSTANT PLS_INTEGER := 100;
  e_invalid_grade EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_invalid_grade, -20001);

  CURSOR c_adjustable_results (
    cp_school_code IN school.school_code%TYPE,
    cp_point_delta IN result.g3%TYPE,
    cp_min_grade IN NUMBER,
    cp_max_grade IN NUMBER
  ) IS
    SELECT r.result_id, r.g3
    FROM student s
    JOIN result r ON r.record_id = s.record_id
    WHERE s.school_code = cp_school_code
      AND r.g3 + cp_point_delta BETWEEN cp_min_grade AND cp_max_grade
    ORDER BY s.record_id;

  TYPE t_result_ids IS TABLE OF result.result_id%TYPE
    INDEX BY PLS_INTEGER;
  TYPE t_grade_values IS TABLE OF result.g3%TYPE
    INDEX BY PLS_INTEGER;

  FUNCTION rule_value(
    p_rule_code IN examsecure_rules.rule_code%TYPE
  ) RETURN examsecure_rules.numeric_value%TYPE IS
    v_value examsecure_rules.numeric_value%TYPE;
  BEGIN
    SELECT numeric_value
    INTO v_value
    FROM examsecure_rules
    WHERE rule_code = p_rule_code;

    RETURN v_value;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(
        -20030,
        'Required ExamSecure rule is not configured: ' || p_rule_code
      );
    WHEN OTHERS THEN
      RAISE;
  END rule_value;

  PROCEDURE assert_valid_grade(
    p_grade IN result.g3%TYPE,
    p_component IN VARCHAR2
  ) IS
    v_min_grade examsecure_rules.numeric_value%TYPE;
    v_max_grade examsecure_rules.numeric_value%TYPE;
  BEGIN
    v_min_grade := rule_value('MIN_GRADE');
    v_max_grade := rule_value('MAX_GRADE');

    IF p_grade IS NULL OR p_grade < v_min_grade OR p_grade > v_max_grade THEN
      RAISE e_invalid_grade;
    END IF;
  EXCEPTION
    WHEN e_invalid_grade THEN
      RAISE_APPLICATION_ERROR(
        -20001,
        p_component || ' must be between ' || v_min_grade ||
        ' and ' || v_max_grade || '. Received: ' ||
        NVL(TO_CHAR(p_grade), 'NULL')
      );
    WHEN OTHERS THEN
      RAISE;
  END assert_valid_grade;

  FUNCTION is_valid_grade(
    p_grade IN result.g3%TYPE
  ) RETURN NUMBER IS
    v_min_grade examsecure_rules.numeric_value%TYPE;
    v_max_grade examsecure_rules.numeric_value%TYPE;
  BEGIN
    v_min_grade := rule_value('MIN_GRADE');
    v_max_grade := rule_value('MAX_GRADE');

    IF p_grade IS NOT NULL
       AND p_grade BETWEEN v_min_grade AND v_max_grade THEN
      RETURN 1;
    END IF;

    RETURN 0;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END is_valid_grade;

  FUNCTION grade_band(
    p_grade IN result.g3%TYPE
  ) RETURN VARCHAR2 IS
    v_pass_grade examsecure_rules.numeric_value%TYPE;
  BEGIN
    assert_valid_grade(p_grade, 'Grade');
    v_pass_grade := rule_value('PASS_GRADE');

    IF v_pass_grade < rule_value('MIN_GRADE')
       OR v_pass_grade > rule_value('MAX_GRADE') THEN
      RAISE_APPLICATION_ERROR(
        -20031,
        'PASS_GRADE must be within the configured grade range.'
      );
    END IF;

    IF p_grade >= v_pass_grade THEN
      RETURN 'PASS';
    END IF;

    RETURN 'BELOW_PASS';
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END grade_band;

  FUNCTION final_grade_for(
    p_record_id IN student.record_id%TYPE
  ) RETURN result.g3%TYPE IS
    v_grade result.g3%TYPE;
  BEGIN
    SELECT g3
    INTO v_grade
    FROM result
    WHERE record_id = p_record_id;

    RETURN v_grade;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(
        -20002,
        'No result exists for source record ' || p_record_id || '.'
      );
    WHEN OTHERS THEN
      RAISE;
  END final_grade_for;

  FUNCTION school_average_for(
    p_school_code IN school.school_code%TYPE
  ) RETURN NUMBER IS
    v_school_count PLS_INTEGER;
    v_result_count PLS_INTEGER;
    v_average NUMBER;
  BEGIN
    SELECT COUNT(*)
    INTO v_school_count
    FROM school
    WHERE school_code = p_school_code;

    IF v_school_count = 0 THEN
      RAISE_APPLICATION_ERROR(
        -20004,
        'Unknown school code: ' || NVL(p_school_code, 'NULL')
      );
    END IF;

    SELECT COUNT(*), AVG(r.g3)
    INTO v_result_count, v_average
    FROM student s
    JOIN result r ON r.record_id = s.record_id
    WHERE s.school_code = p_school_code;

    IF v_result_count = 0 THEN
      RAISE_APPLICATION_ERROR(
        -20003,
        'No final grades are available for school ' || p_school_code || '.'
      );
    END IF;

    RETURN v_average;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END school_average_for;

  PROCEDURE record_result(
    p_record_id IN student.record_id%TYPE,
    p_g1 IN result.g1%TYPE,
    p_g2 IN result.g2%TYPE,
    p_g3 IN result.g3%TYPE,
    p_result_id OUT result.result_id%TYPE
  ) IS
    v_locked_record_id student.record_id%TYPE;
  BEGIN
    assert_valid_grade(p_g1, 'G1');
    assert_valid_grade(p_g2, 'G2');
    assert_valid_grade(p_g3, 'G3');

    SELECT record_id
    INTO v_locked_record_id
    FROM student
    WHERE record_id = p_record_id
    FOR UPDATE;

    INSERT INTO result (record_id, g1, g2, g3)
    VALUES (v_locked_record_id, p_g1, p_g2, p_g3)
    RETURNING result_id INTO p_result_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(
        -20010,
        'Cannot record a result: source record ' || p_record_id || ' does not exist.'
      );
    WHEN DUP_VAL_ON_INDEX THEN
      RAISE_APPLICATION_ERROR(
        -20011,
        'A result already exists for source record ' || p_record_id || '.'
      );
    WHEN OTHERS THEN
      RAISE;
  END record_result;

  PROCEDURE update_grade(
    p_result_id IN result.result_id%TYPE,
    p_component IN VARCHAR2,
    p_new_grade IN result.g3%TYPE,
    p_old_grade OUT result.g3%TYPE
  ) IS
    v_g1 result.g1%TYPE;
    v_g2 result.g2%TYPE;
    v_g3 result.g3%TYPE;
    v_component VARCHAR2(2);
  BEGIN
    assert_valid_grade(p_new_grade, 'New grade');
    v_component := UPPER(TRIM(p_component));

    IF v_component IS NULL OR v_component NOT IN ('G1', 'G2', 'G3') THEN
      RAISE_APPLICATION_ERROR(
        -20012,
        'Grade component must be G1, G2, or G3.'
      );
    END IF;

    SELECT g1, g2, g3
    INTO v_g1, v_g2, v_g3
    FROM result
    WHERE result_id = p_result_id
    FOR UPDATE;

    IF v_component = 'G1' THEN
      p_old_grade := v_g1;
    ELSIF v_component = 'G2' THEN
      p_old_grade := v_g2;
    ELSE
      p_old_grade := v_g3;
    END IF;

    UPDATE result
    SET g1 = CASE WHEN v_component = 'G1' THEN p_new_grade ELSE g1 END,
        g2 = CASE WHEN v_component = 'G2' THEN p_new_grade ELSE g2 END,
        g3 = CASE WHEN v_component = 'G3' THEN p_new_grade ELSE g3 END
    WHERE result_id = p_result_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(
        -20013,
        'No result exists with result ID ' || p_result_id || '.'
      );
    WHEN OTHERS THEN
      RAISE;
  END update_grade;

  PROCEDURE correct_absences(
    p_record_id IN student.record_id%TYPE,
    p_absences IN OUT student.absences%TYPE
  ) IS
    v_max_absences examsecure_rules.numeric_value%TYPE;
    v_old_absences student.absences%TYPE;
  BEGIN
    v_max_absences := rule_value('MAX_ABSENCES');

    IF p_absences IS NULL
       OR p_absences < 0
       OR p_absences > v_max_absences
       OR p_absences <> TRUNC(p_absences) THEN
      RAISE_APPLICATION_ERROR(
        -20015,
        'Corrected absences must be a whole number between 0 and ' ||
        v_max_absences || '.'
      );
    END IF;

    SELECT absences
    INTO v_old_absences
    FROM student
    WHERE record_id = p_record_id
    FOR UPDATE;

    UPDATE student
    SET absences = p_absences
    WHERE record_id = p_record_id;

    p_absences := v_old_absences;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(
        -20014,
        'Cannot correct absences: source record ' || p_record_id || ' does not exist.'
      );
    WHEN OTHERS THEN
      RAISE;
  END correct_absences;

  PROCEDURE adjust_school_grades(
    p_school_code IN school.school_code%TYPE,
    p_point_delta IN result.g3%TYPE,
    p_rows_updated OUT PLS_INTEGER,
    p_rows_skipped OUT PLS_INTEGER
  ) IS
    v_school_count PLS_INTEGER;
    v_min_grade examsecure_rules.numeric_value%TYPE;
    v_max_grade examsecure_rules.numeric_value%TYPE;
    v_total_rows PLS_INTEGER;
    v_batch_rows PLS_INTEGER;
    v_rows_affected PLS_INTEGER := 0;
    v_result_ids t_result_ids;
    v_grades t_grade_values;
  BEGIN
    SAVEPOINT pkg_examsecure_batch_start;
    p_rows_updated := 0;
    p_rows_skipped := 0;

    v_min_grade := rule_value('MIN_GRADE');
    v_max_grade := rule_value('MAX_GRADE');

    IF p_point_delta IS NULL
       OR p_point_delta < (v_min_grade - v_max_grade)
       OR p_point_delta > (v_max_grade - v_min_grade) THEN
      RAISE_APPLICATION_ERROR(
        -20020,
        'Point adjustment must be between ' || (v_min_grade - v_max_grade) ||
        ' and ' || (v_max_grade - v_min_grade) || '.'
      );
    END IF;

    SELECT COUNT(*)
    INTO v_school_count
    FROM school
    WHERE school_code = p_school_code;

    IF v_school_count = 0 THEN
      RAISE_APPLICATION_ERROR(
        -20021,
        'Unknown school code: ' || NVL(p_school_code, 'NULL')
      );
    END IF;

    SELECT COUNT(*)
    INTO v_total_rows
    FROM student s
    JOIN result r ON r.record_id = s.record_id
    WHERE s.school_code = p_school_code;

    OPEN c_adjustable_results(
      p_school_code,
      p_point_delta,
      v_min_grade,
      v_max_grade
    );

    LOOP
      FETCH c_adjustable_results
        BULK COLLECT INTO v_result_ids, v_grades
        LIMIT c_bulk_limit;

      EXIT WHEN v_result_ids.COUNT = 0;

      FORALL i IN 1 .. v_result_ids.COUNT
        UPDATE result
        SET g3 = v_grades(i) + p_point_delta
        WHERE result_id = v_result_ids(i)
          AND g3 = v_grades(i);

      v_batch_rows := 0;
      FOR i IN 1 .. v_result_ids.COUNT LOOP
        v_batch_rows := v_batch_rows + SQL%BULK_ROWCOUNT(i);
      END LOOP;

      IF v_batch_rows <> v_result_ids.COUNT THEN
        RAISE_APPLICATION_ERROR(
          -20022,
          'A result changed during batch processing; the adjustment was rolled back.'
        );
      END IF;

      v_rows_affected := v_rows_affected + v_batch_rows;
    END LOOP;

    CLOSE c_adjustable_results;

    p_rows_updated := v_rows_affected;
    p_rows_skipped := v_total_rows - v_rows_affected;
  EXCEPTION
    WHEN OTHERS THEN
      IF c_adjustable_results%ISOPEN THEN
        CLOSE c_adjustable_results;
      END IF;
      ROLLBACK TO pkg_examsecure_batch_start;
      p_rows_updated := 0;
      p_rows_skipped := 0;
      RAISE;
  END adjust_school_grades;
END pkg_examsecure;
/

SHOW ERRORS PACKAGE pkg_examsecure
SHOW ERRORS PACKAGE BODY pkg_examsecure
