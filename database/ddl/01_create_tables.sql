-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_create_tables.sql
-- =====================================================
-- Run while connected to monday_28026_turinimana_exa_db.
-- Core tables are created in parent-before-child order.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE SEQUENCE seq_household_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_student_record_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_result_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_load_audit_id START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE TABLE school (
  school_code VARCHAR2(2)
    CONSTRAINT nn_school_school_code NOT NULL,
  school_name VARCHAR2(100)
    CONSTRAINT nn_school_school_name NOT NULL
) TABLESPACE examsecure_data;

CREATE TABLE household (
  household_id NUMBER(10) DEFAULT seq_household_id.NEXTVAL
    CONSTRAINT nn_household_household_id NOT NULL,
  source_stage_id NUMBER(10)
    CONSTRAINT nn_household_source_stage_id NOT NULL,
  address_code CHAR(1)
    CONSTRAINT nn_household_address_code NOT NULL,
  family_size_code VARCHAR2(3)
    CONSTRAINT nn_household_family_size_code NOT NULL,
  parent_status CHAR(1)
    CONSTRAINT nn_household_parent_status NOT NULL,
  mother_education NUMBER(1)
    CONSTRAINT nn_household_mother_education NOT NULL,
  father_education NUMBER(1)
    CONSTRAINT nn_household_father_education NOT NULL,
  mother_job VARCHAR2(15)
    CONSTRAINT nn_household_mother_job NOT NULL,
  father_job VARCHAR2(15)
    CONSTRAINT nn_household_father_job NOT NULL
) TABLESPACE examsecure_data;

CREATE TABLE student (
  record_id NUMBER(10) DEFAULT seq_student_record_id.NEXTVAL
    CONSTRAINT nn_student_record_id NOT NULL,
  source_stage_id NUMBER(10)
    CONSTRAINT nn_student_source_stage_id NOT NULL,
  school_code VARCHAR2(2)
    CONSTRAINT nn_student_school_code NOT NULL,
  household_id NUMBER(10),
  sex CHAR(1)
    CONSTRAINT nn_student_sex NOT NULL,
  age NUMBER(2)
    CONSTRAINT nn_student_age NOT NULL,
  travel_time NUMBER(1)
    CONSTRAINT nn_student_travel_time NOT NULL,
  study_time NUMBER(1)
    CONSTRAINT nn_student_study_time NOT NULL,
  failures NUMBER(1)
    CONSTRAINT nn_student_failures NOT NULL,
  absences NUMBER(3)
    CONSTRAINT nn_student_absences NOT NULL
) TABLESPACE examsecure_data;

CREATE TABLE result (
  result_id NUMBER(10) DEFAULT seq_result_id.NEXTVAL
    CONSTRAINT nn_result_result_id NOT NULL,
  record_id NUMBER(10)
    CONSTRAINT nn_result_record_id NOT NULL,
  g1 NUMBER(2)
    CONSTRAINT nn_result_g1 NOT NULL,
  g2 NUMBER(2)
    CONSTRAINT nn_result_g2 NOT NULL,
  g3 NUMBER(2)
    CONSTRAINT nn_result_g3 NOT NULL,
  recorded_at TIMESTAMP DEFAULT SYSTIMESTAMP
    CONSTRAINT nn_result_recorded_at NOT NULL
) TABLESPACE examsecure_data;

CREATE TABLE load_audit (
  audit_id NUMBER(10) DEFAULT seq_load_audit_id.NEXTVAL
    CONSTRAINT nn_load_audit_audit_id NOT NULL,
  step_name VARCHAR2(100)
    CONSTRAINT nn_load_audit_step_name NOT NULL,
  rows_affected NUMBER(10)
    CONSTRAINT nn_load_audit_rows_affected NOT NULL,
  recorded_at TIMESTAMP DEFAULT SYSTIMESTAMP
    CONSTRAINT nn_load_audit_recorded_at NOT NULL
) TABLESPACE examsecure_data;
