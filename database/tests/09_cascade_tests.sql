-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 09_cascade_tests.sql
-- =====================================================
-- Each probe is rolled back; the loaded project data remains unchanged.

SET SERVEROUTPUT ON

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  v_school_code school.school_code%TYPE;
  v_household_id household.household_id%TYPE;
  v_record_id student.record_id%TYPE;
  v_count PLS_INTEGER;
BEGIN
  SAVEPOINT before_referential_tests;

  SELECT record_id INTO v_record_id
  FROM result
  WHERE ROWNUM = 1;
  DELETE FROM student WHERE record_id = v_record_id;
  SELECT COUNT(*) INTO v_count FROM result WHERE record_id = v_record_id;
  IF v_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20981, 'ON DELETE CASCADE did not remove the result child row.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('ON DELETE CASCADE: result child row removed with its student.');
  ROLLBACK TO before_referential_tests;

  SELECT household_id, record_id
  INTO v_household_id, v_record_id
  FROM (
    SELECT h.household_id, s.record_id
    FROM household h
    JOIN student s ON s.household_id = h.household_id
    ORDER BY h.household_id
  )
  WHERE ROWNUM = 1;
  DELETE FROM household WHERE household_id = v_household_id;
  SELECT COUNT(*) INTO v_count
  FROM student
  WHERE record_id = v_record_id AND household_id IS NULL;
  IF v_count <> 1 THEN
    RAISE_APPLICATION_ERROR(-20982, 'ON DELETE SET NULL did not preserve the student and clear its FK.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('ON DELETE SET NULL: student retained; household_id is NULL.');
  ROLLBACK TO before_referential_tests;

  SELECT school_code INTO v_school_code
  FROM school
  WHERE EXISTS (SELECT 1 FROM student WHERE student.school_code = school.school_code)
    AND ROWNUM = 1;
  BEGIN
    DELETE FROM school WHERE school_code = v_school_code;
    RAISE_APPLICATION_ERROR(-20983, 'NO ACTION unexpectedly allowed deleting a school with students.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -2292 THEN
        DBMS_OUTPUT.PUT_LINE('NO ACTION: parent deletion rejected as expected: ' || SQLERRM);
      ELSE
        RAISE;
      END IF;
  END;

  SELECT COUNT(*) INTO v_count FROM school WHERE school_code = v_school_code;
  IF v_count <> 1 THEN
    RAISE_APPLICATION_ERROR(-20984, 'The NO ACTION school parent was unexpectedly removed.');
  END IF;

  ROLLBACK TO before_referential_tests;
END;
/
