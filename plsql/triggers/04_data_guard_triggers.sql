-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 04_data_guard_triggers.sql
-- =====================================================
-- Compile after 02_guard_package.sql and 03_fn_is_restricted_day.sql.
-- Do not grant execute on PKG_EXAMSECURE_GUARD to application users.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE TRIGGER trg_school_policy_guard
BEFORE INSERT OR UPDATE OR DELETE ON school
DECLARE
  v_operation VARCHAR2(6);
  v_audit_id NUMBER;
BEGIN
  v_operation := CASE
    WHEN INSERTING THEN 'INSERT'
    WHEN UPDATING THEN 'UPDATE'
    ELSE 'DELETE'
  END;

  IF fn_is_restricted_day() = 1 THEN
    pkg_examsecure_guard.log_attempt(
      'SCHOOL',
      v_operation,
      'DENIED',
      'Weekday or public holiday; DML rejected by the Phase VI schedule rule.',
      v_audit_id
    );
    RAISE_APPLICATION_ERROR(
      -20060,
      'DML on SCHOOL is denied on weekdays and public holidays.'
    );
  END IF;

  pkg_examsecure_guard.log_attempt(
    'SCHOOL',
    v_operation,
    'ALLOWED',
    'The Phase VI schedule rule permits this statement.',
    v_audit_id
  );
END;
/

CREATE OR REPLACE TRIGGER trg_household_policy_guard
BEFORE INSERT OR UPDATE OR DELETE ON household
DECLARE
  v_operation VARCHAR2(6);
  v_audit_id NUMBER;
BEGIN
  v_operation := CASE
    WHEN INSERTING THEN 'INSERT'
    WHEN UPDATING THEN 'UPDATE'
    ELSE 'DELETE'
  END;

  IF fn_is_restricted_day() = 1 THEN
    pkg_examsecure_guard.log_attempt(
      'HOUSEHOLD',
      v_operation,
      'DENIED',
      'Weekday or public holiday; DML rejected by the Phase VI schedule rule.',
      v_audit_id
    );
    RAISE_APPLICATION_ERROR(
      -20060,
      'DML on HOUSEHOLD is denied on weekdays and public holidays.'
    );
  END IF;

  pkg_examsecure_guard.log_attempt(
    'HOUSEHOLD',
    v_operation,
    'ALLOWED',
    'The Phase VI schedule rule permits this statement.',
    v_audit_id
  );
END;
/

CREATE OR REPLACE TRIGGER trg_student_policy_guard
BEFORE INSERT OR UPDATE OR DELETE ON student
DECLARE
  v_operation VARCHAR2(6);
  v_audit_id NUMBER;
BEGIN
  v_operation := CASE
    WHEN INSERTING THEN 'INSERT'
    WHEN UPDATING THEN 'UPDATE'
    ELSE 'DELETE'
  END;

  IF fn_is_restricted_day() = 1 THEN
    pkg_examsecure_guard.log_attempt(
      'STUDENT',
      v_operation,
      'DENIED',
      'Weekday or public holiday; DML rejected by the Phase VI schedule rule.',
      v_audit_id
    );
    RAISE_APPLICATION_ERROR(
      -20060,
      'DML on STUDENT is denied on weekdays and public holidays.'
    );
  END IF;

  pkg_examsecure_guard.log_attempt(
    'STUDENT',
    v_operation,
    'ALLOWED',
    'The Phase VI schedule rule permits this statement.',
    v_audit_id
  );
END;
/

CREATE OR REPLACE TRIGGER trg_result_policy_guard
FOR INSERT OR UPDATE OR DELETE ON result
COMPOUND TRIGGER
  g_operation VARCHAR2(6);
  g_audit_id NUMBER;
  g_rows_seen PLS_INTEGER := 0;

  BEFORE STATEMENT IS
  BEGIN
    g_operation := CASE
      WHEN INSERTING THEN 'INSERT'
      WHEN UPDATING THEN 'UPDATE'
      ELSE 'DELETE'
    END;

    IF fn_is_restricted_day() = 1 THEN
      pkg_examsecure_guard.log_attempt(
        'RESULT',
        g_operation,
        'DENIED',
        'Weekday or public holiday; DML rejected by the Phase VI schedule rule.',
        g_audit_id
      );
      RAISE_APPLICATION_ERROR(
        -20060,
        'DML on RESULT is denied on weekdays and public holidays.'
      );
    END IF;

    pkg_examsecure_guard.log_attempt(
      'RESULT',
      g_operation,
      'ALLOWED',
      'The Phase VI schedule rule permits this statement.',
      g_audit_id
    );
  END BEFORE STATEMENT;

  BEFORE EACH ROW IS
  BEGIN
    g_rows_seen := g_rows_seen + 1;
  END BEFORE EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    pkg_examsecure_guard.complete_attempt(g_audit_id, g_rows_seen);
  END AFTER STATEMENT;
END trg_result_policy_guard;
/

SHOW ERRORS TRIGGER trg_school_policy_guard
SHOW ERRORS TRIGGER trg_household_policy_guard
SHOW ERRORS TRIGGER trg_student_policy_guard
SHOW ERRORS TRIGGER trg_result_policy_guard
