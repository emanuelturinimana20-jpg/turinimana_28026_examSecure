-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 05_staging_load.sql
-- =====================================================
-- Connect directly to monday_28026_turinimana_exa_db.
-- Then use SQL Developer's Import Data wizard on data/raw/exam_data.csv:
--   delimiter: semicolon; text qualifier: double quote; skip header: yes
--   target: STG_EXAM_DATA; map the 33 source columns by name.
-- The source file is the 649-row Portuguese dataset described in Phase II.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE SEQUENCE seq_stg_exam_data_id START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE TABLE stg_exam_data (
  stage_id NUMBER(10) DEFAULT ON NULL seq_stg_exam_data_id.NEXTVAL
    CONSTRAINT nn_stg_exam_data_stage_id NOT NULL,
  school VARCHAR2(20),
  sex VARCHAR2(20),
  age VARCHAR2(20),
  address VARCHAR2(20),
  famsize VARCHAR2(20),
  pstatus VARCHAR2(20),
  medu VARCHAR2(20),
  fedu VARCHAR2(20),
  mjob VARCHAR2(50),
  fjob VARCHAR2(50),
  reason VARCHAR2(50),
  guardian VARCHAR2(50),
  traveltime VARCHAR2(20),
  studytime VARCHAR2(20),
  failures VARCHAR2(20),
  schoolsup VARCHAR2(20),
  famsup VARCHAR2(20),
  paid VARCHAR2(20),
  activities VARCHAR2(20),
  nursery VARCHAR2(20),
  higher VARCHAR2(20),
  internet VARCHAR2(20),
  romantic VARCHAR2(20),
  famrel VARCHAR2(20),
  freetime VARCHAR2(20),
  goout VARCHAR2(20),
  dalc VARCHAR2(20),
  walc VARCHAR2(20),
  health VARCHAR2(20),
  absences VARCHAR2(20),
  g1 VARCHAR2(20),
  g2 VARCHAR2(20),
  g3 VARCHAR2(20)
) TABLESPACE examsecure_data;

ALTER TABLE stg_exam_data
  ADD CONSTRAINT pk_stg_exam_data PRIMARY KEY (stage_id)
  USING INDEX TABLESPACE examsecure_idx ENABLE VALIDATE;
