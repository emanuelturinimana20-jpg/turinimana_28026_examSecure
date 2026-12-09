-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_create_audit_tables.sql
-- =====================================================
-- Run once as the Phase VI schema owner in the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE TABLE holidays (
  holiday_date DATE
    CONSTRAINT pk_holidays PRIMARY KEY
      USING INDEX TABLESPACE examsecure_idx,
  holiday_name VARCHAR2(100)
    CONSTRAINT nn_holidays_name NOT NULL,
  created_by VARCHAR2(128) DEFAULT SYS_CONTEXT('USERENV', 'SESSION_USER')
    CONSTRAINT nn_holidays_created_by NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP
    CONSTRAINT nn_holidays_created_at NOT NULL,
  CONSTRAINT ck_holidays_midnight
    CHECK (holiday_date = TRUNC(holiday_date))
) TABLESPACE examsecure_data;

CREATE SEQUENCE seq_examsecure_audit_id
  START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE TABLE examsecure_audit_log (
  audit_id NUMBER(12) DEFAULT seq_examsecure_audit_id.NEXTVAL
    CONSTRAINT pk_examsecure_audit_log PRIMARY KEY
      USING INDEX TABLESPACE examsecure_idx,
  database_user VARCHAR2(128)
    CONSTRAINT nn_examsecure_audit_user NOT NULL,
  event_time TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP
    CONSTRAINT nn_examsecure_audit_time NOT NULL,
  table_name VARCHAR2(128)
    CONSTRAINT nn_examsecure_audit_table NOT NULL,
  operation VARCHAR2(6)
    CONSTRAINT nn_examsecure_audit_operation NOT NULL,
  result VARCHAR2(7)
    CONSTRAINT nn_examsecure_audit_result NOT NULL,
  rows_seen NUMBER(10),
  details VARCHAR2(1000),
  client_identifier VARCHAR2(64),
  session_id VARCHAR2(64),
  CONSTRAINT ck_examsecure_audit_operation
    CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
  CONSTRAINT ck_examsecure_audit_result
    CHECK (result IN ('ALLOWED', 'DENIED')),
  CONSTRAINT ck_examsecure_audit_rows
    CHECK (rows_seen IS NULL OR rows_seen >= 0)
) TABLESPACE examsecure_data;

CREATE INDEX ix_examsecure_audit_time
  ON examsecure_audit_log (event_time)
  TABLESPACE examsecure_idx;
