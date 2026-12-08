-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_create_rules.sql
-- =====================================================
-- Connect directly to monday_28026_turinimana_exa_db as the project schema owner.
-- Run once before compiling the Phase V package.

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

CREATE TABLE examsecure_rules (
  rule_code VARCHAR2(30)
    CONSTRAINT nn_examsecure_rules_code NOT NULL,
  numeric_value NUMBER(8, 2)
    CONSTRAINT nn_examsecure_rules_value NOT NULL,
  description VARCHAR2(200)
    CONSTRAINT nn_examsecure_rules_description NOT NULL,
  created_at TIMESTAMP DEFAULT SYSTIMESTAMP
    CONSTRAINT nn_examsecure_rules_created_at NOT NULL,
  CONSTRAINT pk_examsecure_rules PRIMARY KEY (rule_code)
    USING INDEX TABLESPACE examsecure_idx,
  CONSTRAINT ck_examsecure_rules_value CHECK (numeric_value >= 0)
) TABLESPACE examsecure_data;

INSERT INTO examsecure_rules (rule_code, numeric_value, description)
VALUES ('MIN_GRADE', 0, 'Lowest grade allowed by the source grading scale');

INSERT INTO examsecure_rules (rule_code, numeric_value, description)
VALUES ('MAX_GRADE', 20, 'Highest grade allowed by the source grading scale');

INSERT INTO examsecure_rules (rule_code, numeric_value, description)
VALUES ('PASS_GRADE', 10, 'Configured threshold used for the PASS grade band');

INSERT INTO examsecure_rules (rule_code, numeric_value, description)
VALUES ('MAX_ABSENCES', 93, 'Maximum absences represented in the source dataset');

COMMIT;

SELECT rule_code, numeric_value, description
FROM examsecure_rules
ORDER BY rule_code;
