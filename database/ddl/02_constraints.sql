-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_constraints.sql
-- =====================================================
-- Run after 01_create_tables.sql while connected to the project PDB.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

ALTER TABLE school
  ADD CONSTRAINT pk_school PRIMARY KEY (school_code)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE school
  ADD CONSTRAINT uq_school_school_name UNIQUE (school_name)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE school
  ADD CONSTRAINT ck_school_school_code
  CHECK (school_code IN ('GP', 'MS')) ENABLE VALIDATE;

ALTER TABLE household
  ADD CONSTRAINT pk_household PRIMARY KEY (household_id)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE household
  ADD CONSTRAINT uq_household_source_stage_id UNIQUE (source_stage_id)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE household
  ADD CONSTRAINT ck_household_address_code
  CHECK (address_code IN ('U', 'R')) ENABLE VALIDATE;
ALTER TABLE household
  ADD CONSTRAINT ck_household_family_size
  CHECK (family_size_code IN ('LE3', 'GT3')) ENABLE VALIDATE;
ALTER TABLE household
  ADD CONSTRAINT ck_household_parent_status
  CHECK (parent_status IN ('T', 'A')) ENABLE VALIDATE;
ALTER TABLE household
  ADD CONSTRAINT ck_household_mother_education
  CHECK (mother_education BETWEEN 0 AND 4) ENABLE VALIDATE;
ALTER TABLE household
  ADD CONSTRAINT ck_household_father_education
  CHECK (father_education BETWEEN 0 AND 4) ENABLE VALIDATE;
ALTER TABLE household
  ADD CONSTRAINT ck_household_mother_job
  CHECK (mother_job IN ('teacher', 'health', 'services', 'at_home', 'other'))
  ENABLE VALIDATE;
ALTER TABLE household
  ADD CONSTRAINT ck_household_father_job
  CHECK (father_job IN ('teacher', 'health', 'services', 'at_home', 'other'))
  ENABLE VALIDATE;

ALTER TABLE student
  ADD CONSTRAINT pk_student PRIMARY KEY (record_id)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE student
  ADD CONSTRAINT uq_student_source_stage_id UNIQUE (source_stage_id)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE student
  ADD CONSTRAINT ck_student_sex CHECK (sex IN ('F', 'M')) ENABLE VALIDATE;
ALTER TABLE student
  ADD CONSTRAINT ck_student_age CHECK (age BETWEEN 15 AND 22) ENABLE VALIDATE;
ALTER TABLE student
  ADD CONSTRAINT ck_student_travel_time
  CHECK (travel_time BETWEEN 1 AND 4) ENABLE VALIDATE;
ALTER TABLE student
  ADD CONSTRAINT ck_student_study_time
  CHECK (study_time BETWEEN 1 AND 4) ENABLE VALIDATE;
ALTER TABLE student
  ADD CONSTRAINT ck_student_failures
  CHECK (failures BETWEEN 0 AND 3) ENABLE VALIDATE;
ALTER TABLE student
  ADD CONSTRAINT ck_student_absences
  CHECK (absences BETWEEN 0 AND 93) ENABLE VALIDATE;

ALTER TABLE result
  ADD CONSTRAINT pk_result PRIMARY KEY (result_id)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE result
  ADD CONSTRAINT uq_result_record_id UNIQUE (record_id)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE result
  ADD CONSTRAINT ck_result_g1 CHECK (g1 BETWEEN 0 AND 20) ENABLE VALIDATE;
ALTER TABLE result
  ADD CONSTRAINT ck_result_g2 CHECK (g2 BETWEEN 0 AND 20) ENABLE VALIDATE;
ALTER TABLE result
  ADD CONSTRAINT ck_result_g3 CHECK (g3 BETWEEN 0 AND 20) ENABLE VALIDATE;

ALTER TABLE load_audit
  ADD CONSTRAINT pk_load_audit PRIMARY KEY (audit_id)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
ALTER TABLE load_audit
  ADD CONSTRAINT ck_load_audit_rows_affected
  CHECK (rows_affected >= 0) ENABLE VALIDATE;

ALTER TABLE student
  ADD CONSTRAINT fk_student_school FOREIGN KEY (school_code)
  REFERENCES school (school_code) ENABLE VALIDATE;
ALTER TABLE student
  ADD CONSTRAINT fk_student_household FOREIGN KEY (household_id)
  REFERENCES household (household_id) ON DELETE SET NULL ENABLE VALIDATE;
ALTER TABLE result
  ADD CONSTRAINT fk_result_student FOREIGN KEY (record_id)
  REFERENCES student (record_id) ON DELETE CASCADE ENABLE VALIDATE;
