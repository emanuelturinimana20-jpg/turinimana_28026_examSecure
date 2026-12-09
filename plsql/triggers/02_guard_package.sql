-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_guard_package.sql
-- =====================================================
-- Compile after 01_create_audit_tables.sql in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE OR REPLACE PACKAGE pkg_examsecure_guard AS
  FUNCTION is_restricted_day(
    p_day IN DATE DEFAULT NULL
  ) RETURN PLS_INTEGER;

  PROCEDURE set_test_date(p_test_date IN DATE);
  PROCEDURE clear_test_date;

  PROCEDURE log_attempt(
    p_table_name IN VARCHAR2,
    p_operation IN VARCHAR2,
    p_result IN VARCHAR2,
    p_details IN VARCHAR2,
    p_audit_id OUT NUMBER
  );

  PROCEDURE complete_attempt(
    p_audit_id IN NUMBER,
    p_rows_seen IN PLS_INTEGER
  );
END pkg_examsecure_guard;
/

CREATE OR REPLACE PACKAGE BODY pkg_examsecure_guard AS
  g_test_date DATE;

  FUNCTION effective_day(p_day IN DATE) RETURN DATE IS
  BEGIN
    IF p_day IS NOT NULL THEN
      RETURN TRUNC(p_day);
    END IF;

    RETURN TRUNC(NVL(g_test_date, SYSDATE));
  END effective_day;

  FUNCTION is_restricted_day(
    p_day IN DATE
  ) RETURN PLS_INTEGER IS
    v_day DATE;
    v_holiday_count PLS_INTEGER;
  BEGIN
    v_day := effective_day(p_day);

    -- ISO weeks begin Monday; this avoids NLS-dependent weekday names.
    IF v_day - TRUNC(v_day, 'IW') < 5 THEN
      RETURN 1;
    END IF;

    SELECT COUNT(*)
    INTO v_holiday_count
    FROM holidays
    WHERE holiday_date = v_day;

    IF v_holiday_count > 0 THEN
      RETURN 1;
    END IF;

    RETURN 0;
  END is_restricted_day;

  PROCEDURE set_test_date(p_test_date IN DATE) IS
  BEGIN
    IF p_test_date IS NULL THEN
      RAISE_APPLICATION_ERROR(-20063, 'A test date is required.');
    END IF;

    g_test_date := TRUNC(p_test_date);
  END set_test_date;

  PROCEDURE clear_test_date IS
  BEGIN
    g_test_date := NULL;
  END clear_test_date;

  PROCEDURE log_attempt(
    p_table_name IN VARCHAR2,
    p_operation IN VARCHAR2,
    p_result IN VARCHAR2,
    p_details IN VARCHAR2,
    p_audit_id OUT NUMBER
  ) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO examsecure_audit_log (
      database_user,
      table_name,
      operation,
      result,
      details,
      client_identifier,
      session_id
    )
    VALUES (
      SYS_CONTEXT('USERENV', 'SESSION_USER'),
      UPPER(p_table_name),
      UPPER(p_operation),
      UPPER(p_result),
      p_details,
      SYS_CONTEXT('USERENV', 'CLIENT_IDENTIFIER'),
      SYS_CONTEXT('USERENV', 'SESSIONID')
    )
    RETURNING audit_id INTO p_audit_id;

    COMMIT;
  END log_attempt;

  PROCEDURE complete_attempt(
    p_audit_id IN NUMBER,
    p_rows_seen IN PLS_INTEGER
  ) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    UPDATE examsecure_audit_log
    SET rows_seen = p_rows_seen
    WHERE audit_id = p_audit_id
      AND result = 'ALLOWED';

    IF SQL%ROWCOUNT <> 1 THEN
      RAISE_APPLICATION_ERROR(
        -20064,
        'Could not complete the audit record for audit ID ' || p_audit_id || '.'
      );
    END IF;

    COMMIT;
  END complete_attempt;
END pkg_examsecure_guard;
/

SHOW ERRORS PACKAGE pkg_examsecure_guard
SHOW ERRORS PACKAGE BODY pkg_examsecure_guard
