-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 03_indexes.sql
-- =====================================================
-- Run after 07_load_tables.sql so the execution-plan comparison has data.

SET LINESIZE 200
SET PAGESIZE 100

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DELETE FROM plan_table WHERE statement_id IN
  ('BEFORE_STUDENT_HOUSEHOLD', 'AFTER_STUDENT_HOUSEHOLD');

EXPLAIN PLAN SET STATEMENT_ID = 'BEFORE_STUDENT_HOUSEHOLD' FOR
SELECT /*+ INDEX(s idx_student_household_id) */
       s.record_id
FROM student s
WHERE s.household_id = 1;

SELECT plan_table_output
FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'BEFORE_STUDENT_HOUSEHOLD', 'BASIC +PREDICATE'));

CREATE INDEX idx_student_school_code
  ON student (school_code) TABLESPACE examsecure_idx;
CREATE INDEX idx_student_household_id
  ON student (household_id) TABLESPACE examsecure_idx;
CREATE INDEX idx_student_school_age
  ON student (school_code, age) TABLESPACE examsecure_idx;
CREATE INDEX idx_household_jobs_fn
  ON household (UPPER(mother_job), UPPER(father_job))
  TABLESPACE examsecure_idx;

-- The named unique constraint on RESULT.RECORD_ID already supplies the index
-- needed by that foreign key; do not create a duplicate physical index.

EXPLAIN PLAN SET STATEMENT_ID = 'AFTER_STUDENT_HOUSEHOLD' FOR
SELECT /*+ INDEX(s idx_student_household_id) */
       s.record_id
FROM student s
WHERE s.household_id = 1;

SELECT plan_table_output
FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'AFTER_STUDENT_HOUSEHOLD', 'BASIC +PREDICATE'));

SELECT index_name, table_name, uniqueness, tablespace_name
FROM user_indexes
WHERE table_name IN ('STUDENT', 'HOUSEHOLD', 'RESULT')
ORDER BY table_name, index_name;
