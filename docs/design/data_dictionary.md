# ExamSecure Database Data Dictionary

**Student:** Turinimana Emanuel (ID 28026)
**Group:** monday
**Project:** ExamSecure

## Data source and modeling assumptions

The load uses `data/raw/exam_data.csv`, the 649-row Portuguese subset described
in Phase II. It has 33 semicolon-delimited columns. This source has no reliable
student ID, household ID, exam date, or attendance timestamps. `record_id` is
therefore a generated identifier for a source record, not a claimed real-world
student ID. The project does not fabricate exam dates or attendance events.

The source has household attributes but no household identity. Each imported
source record therefore receives one `HOUSEHOLD` profile row. Equal attribute
values are not merged because they do not prove that two students belong to the
same household. `source_stage_id` preserves the origin of each profile and
student row. A future source with stable student/household identifiers should
replace these synthetic record-level associations.

The exact source CSV contains 649 rows, 33 columns, and no exact duplicate rows.
The loader expects 649 staging, student, household-profile, and result rows, and
two school rows. `G1`, `G2`, and `G3` are historical period grades from the
source data; they are not represented as a dated ExamSecure exam.

## Design and normalization

- **SCHOOL** represents the two institutions identified by source codes `GP`
  and `MS`. Its natural code is stable and short, so it is the primary key.
- **HOUSEHOLD** stores the family-profile attributes from one source record.
  Its generated key avoids treating those descriptive values as a real
  household identifier.
- **STUDENT** stores the student-related attributes represented by one source
  record. `record_id` is a surrogate primary key; `source_stage_id` is unique
  lineage back to staging.
- **RESULT** stores the three historical source grades. It has its own
  surrogate primary key and a unique `record_id`, because this source provides
  one grade triplet per student record.
- **STG_EXAM_DATA** preserves every source field as text for lossless import
  and cleaning. It is not part of the production entity model.
- **LOAD_AUDIT** records the number of rows changed in each cleaning/loading
  step and is operational metadata, not an ExamSecure business entity.

The production columns have single values and primary keys. Descriptive school
names are separated from student records; family attributes are separated into
their own profile table; and the grade triplet is separated from student
attributes. Surrogate identifiers remove dependence on source row values.
Because the original source provides no real student/household keys, the
record-level caveat above is part of the 3NF mapping and must not be interpreted
as inferred real-world identity.

## Raw-to-target mapping

| Raw CSV columns | Target | Handling |
|---|---|---|
| `school` | `SCHOOL.school_code`, `STUDENT.school_code` | Retain GP/MS; school names are mapped from source documentation. |
| `address`, `famsize`, `Pstatus`, `Medu`, `Fedu`, `Mjob`, `Fjob` | `HOUSEHOLD` | Trim/case-normalize, convert education fields to numbers, preserve one profile per source record. |
| `sex`, `age`, `traveltime`, `studytime`, `failures`, `absences` | `STUDENT` | Trim/case-normalize and convert numeric values. |
| `G1`, `G2`, `G3` | `RESULT.g1`, `RESULT.g2`, `RESULT.g3` | Trim and convert to numbers; retain historical period meaning. |
| `reason`, `guardian`, `schoolsup`, `famsup`, `paid`, `activities`, `nursery`, `higher`, `internet`, `romantic`, `famrel`, `freetime`, `goout`, `Dalc`, `Walc`, `health` | `STG_EXAM_DATA` only | Preserved in staging; omitted from the focused ExamSecure school/student/result model. |
| generated | `STG_EXAM_DATA.stage_id`, `HOUSEHOLD.household_id`, `STUDENT.record_id`, `RESULT.result_id` | Synthetic keys; not source identity. |
| not present | exam date, check-in/out, invigilator, student number | Not fabricated; this dataset cannot support those attributes. |

## Core tables

### SCHOOL

**Purpose:** Lookup for source institutions.
**Keys:** `school_code` is the natural primary key; `school_name` is unique.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `school_code` | `VARCHAR2(2)` | No | `pk_school`, `ck_school_school_code` | Source institution code; restricted to documented values GP and MS. |
| `school_name` | `VARCHAR2(100)` | No | `uq_school_school_name` | Human-readable institution name; uniqueness prevents conflicting lookup labels. |

### HOUSEHOLD

**Purpose:** Family-profile details from one source record; not a claim that
the anonymized data identifies a real household.
**Keys:** Generated `household_id`; unique `source_stage_id` maps the profile
to its source row.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `household_id` | `NUMBER(10)` | No | `pk_household`, sequence default | Generated surrogate key so attributes are not used as identity. |
| `source_stage_id` | `NUMBER(10)` | No | `uq_household_source_stage_id` | Unique staging-row lineage; source has no household key. |
| `address_code` | `CHAR(1)` | No | `ck_household_address_code` | Urban/rural source code, U or R. |
| `family_size_code` | `VARCHAR2(3)` | No | `ck_household_family_size` | Source family-size category, LE3 or GT3. |
| `parent_status` | `CHAR(1)` | No | `ck_household_parent_status` | Parent cohabitation code, T or A. |
| `mother_education` | `NUMBER(1)` | No | `ck_household_mother_education` | Mother's source education category, 0 through 4. |
| `father_education` | `NUMBER(1)` | No | `ck_household_father_education` | Father's source education category, 0 through 4. |
| `mother_job` | `VARCHAR2(15)` | No | `ck_household_mother_job` | Mother's source job category. |
| `father_job` | `VARCHAR2(15)` | No | `ck_household_father_job` | Father's source job category. |

### STUDENT

**Purpose:** Student-related facts for one anonymized source record.
**Keys:** Generated `record_id`; unique `source_stage_id` ensures a source row
is loaded no more than once.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `record_id` | `NUMBER(10)` | No | `pk_student`, sequence default | Generated primary key; not an original student number. |
| `source_stage_id` | `NUMBER(10)` | No | `uq_student_source_stage_id` | Lineage to the raw staging row and duplicate-load protection. |
| `school_code` | `VARCHAR2(2)` | No | `fk_student_school` | Institution lookup; deleting a school cascades its source student records. |
| `household_id` | `NUMBER(10)` | Yes | `fk_student_household` | Optional profile reference; deleting a profile preserves the student and sets this column to NULL. |
| `sex` | `CHAR(1)` | No | `ck_student_sex` | Source code F or M. |
| `age` | `NUMBER(2)` | No | `ck_student_age` | Student age in years; valid source range 15-22. |
| `travel_time` | `NUMBER(1)` | No | `ck_student_travel_time` | Source travel-time category 1-4. |
| `study_time` | `NUMBER(1)` | No | `ck_student_study_time` | Source weekly study-time category 1-4. |
| `failures` | `NUMBER(1)` | No | `ck_student_failures` | Number of past class failures, restricted to the documented 0-3 encoding. |
| `absences` | `NUMBER(3)` | No | `ck_student_absences` | Nonnegative source absence count; upper bound 93 follows the source specification. |

### RESULT

**Purpose:** Historical period grades supplied by the source, not a dated
ExamSecure exam attempt.
**Keys:** Generated `result_id`; unique `record_id` provides at most one grade
triplet for each student source record.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `result_id` | `NUMBER(10)` | No | `pk_result`, sequence default | Generated result primary key. |
| `record_id` | `NUMBER(10)` | No | `uq_result_record_id`, `fk_result_student` | Student record for these grades; unique because source has one G1/G2/G3 triplet per row. |
| `g1` | `NUMBER(2)` | No | `ck_result_g1` | First-period source grade, 0-20. |
| `g2` | `NUMBER(2)` | No | `ck_result_g2` | Second-period source grade, 0-20. |
| `g3` | `NUMBER(2)` | No | `ck_result_g3` | Final source grade, 0-20. |
| `recorded_at` | `TIMESTAMP` | No | `nn_result_recorded_at`, default `SYSTIMESTAMP` | Database load/record timestamp; explicitly not an exam date. |

## Phase VI security and audit tables

### HOLIDAYS

**Purpose:** Date-only public-holiday calendar used by the Phase VI DML guard.
Each exact holiday date remains active across calendar-month and year
boundaries; records may be entered while preparing the upcoming month.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `holiday_date` | `DATE` | No | `pk_holidays`, `ck_holidays_midnight` | Public holiday date, stored at midnight so exact-date matching is stable. |
| `holiday_name` | `VARCHAR2(100)` | No | `nn_holidays_name` | Human-readable holiday label. |
| `created_by` | `VARCHAR2(128)` | No | `nn_holidays_created_by` | Database user that added the calendar entry. |
| `created_at` | `TIMESTAMP WITH TIME ZONE` | No | `nn_holidays_created_at` | Timestamp for when the holiday was entered. |

### EXAMSECURE_AUDIT_LOG

**Purpose:** Autonomous audit records of the schedule-policy decision for DML
attempts on `SCHOOL`, `HOUSEHOLD`, `STUDENT`, and `RESULT`. A denied record is
committed before the trigger raises its error, so rollback of the business
transaction does not erase the denial. Oracle privilege rejections that happen
before a table trigger starts require database auditing and are not represented
as trigger-generated rows here.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `audit_id` | `NUMBER(12)` | No | `pk_examsecure_audit_log`, sequence default | Generated audit-record key. |
| `database_user` | `VARCHAR2(128)` | No | `nn_examsecure_audit_user` | Login whose statement reached the table trigger. |
| `event_time` | `TIMESTAMP WITH TIME ZONE` | No | `nn_examsecure_audit_time` | Timestamp of the schedule-policy decision. |
| `table_name` | `VARCHAR2(128)` | No | `nn_examsecure_audit_table` | Protected table named by the trigger. |
| `operation` | `VARCHAR2(6)` | No | `ck_examsecure_audit_operation` | INSERT, UPDATE, or DELETE. |
| `result` | `VARCHAR2(7)` | No | `ck_examsecure_audit_result` | ALLOWED or DENIED by the date policy. |
| `rows_seen` | `NUMBER(10)` | Yes | `ck_examsecure_audit_rows` | Row events counted by the RESULT compound trigger after a successful statement. |
| `details` | `VARCHAR2(1000)` | Yes | — | Explanation of the policy decision. |
| `client_identifier` | `VARCHAR2(64)` | Yes | — | Optional Oracle client identifier when supplied. |
| `session_id` | `VARCHAR2(64)` | Yes | — | Oracle session identifier for investigation. |

## Referential-action decisions

| Foreign key | Child | Parent | Rule | What happens when parent changes | When/why |
|---|---|---|---|---|---|
| `fk_student_school` | STUDENT | SCHOOL | Default `NO ACTION` (no delete clause) | Oracle rejects deleting a school while student records reference it. | Protects institution history from accidental deletion. `RESTRICT` is not Oracle syntax. |
| `fk_student_household` | STUDENT | HOUSEHOLD | `ON DELETE SET NULL` | Deleting a profile preserves the student record and clears its optional profile reference. | Appropriate because the profile is optional and its removal should not erase academic data. |
| `fk_result_student` | RESULT | STUDENT | `ON DELETE CASCADE` | Deleting a student record deletes its dependent result row. | A historical grade triplet cannot stand alone without the anonymized source record it describes. |

Oracle does not support `ON UPDATE CASCADE`. Primary keys in this model are
stable generated or lookup keys and are not edited during normal operation.
The default `NO ACTION` rule is demonstrated on SCHOOL; deleting a referenced
school is rejected. If a key migration is unavoidable, insert a replacement
parent row, repoint dependent rows to it, and then delete the old parent in one
controlled transaction. Verify every dependent row before committing.

## Indexes

| Index | Columns | Reason |
|---|---|---|
| `idx_student_school_code` | `STUDENT(school_code)` | Supports the school foreign key, school joins, and school filters. |
| `idx_student_household_id` | `STUDENT(household_id)` | Supports the nullable household foreign key and profile joins/deletes. |
| Unique index backing `uq_result_record_id` | `RESULT(record_id)` | Unique constraint index also supports the result foreign key; no duplicate index is created. |
| `idx_student_school_age` | `STUDENT(school_code, age)` | Composite index for school-specific age filters and ordering. |
| `idx_household_jobs_fn` | `UPPER(mother_job), UPPER(father_job)` | Function-based index for case-insensitive job-category searches. |

The index script compares the hinted household lookup plan before and after
creating the child-FK index. The test scripts query Oracle's data dictionary
to confirm every constraint remains enabled and validated.

## Views

| View | Purpose |
|---|---|
| `vw_student_result_report` | Joins school, student, optional household profile, and result into a report. |
| `vw_school_result_summary` | Groups row counts and average/passing grades by school. |
| `vw_student_result_readonly` | Limited student/result projection protected with `WITH READ ONLY`. |

## Referential integrity and supporting objects

`STG_EXAM_DATA` has a named primary key on its generated `stage_id`; all 33 raw
columns remain nullable text so import does not reject values before cleaning.
`LOAD_AUDIT` stores one row-count record per cleaning or load step. Every
constraint is explicitly named; every separately created index is explicitly
named by the scripts.

### STG_EXAM_DATA

**Purpose:** Text-only landing table for all source columns and generated
source-row lineage. Raw columns intentionally remain nullable during import.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `stage_id` | `NUMBER(10)` | No | `pk_stg_exam_data`, sequence default | Generated key used to trace a cleaned row into target tables. |
| `school` | `VARCHAR2(20)` | Yes | — | Raw school code; validated as GP or MS before load. |
| `sex` | `VARCHAR2(20)` | Yes | — | Raw sex code; validated and converted to `STUDENT.sex`. |
| `age` | `VARCHAR2(20)` | Yes | — | Raw age text; validated and converted to `STUDENT.age`. |
| `address` | `VARCHAR2(20)` | Yes | — | Raw address code; converted to `HOUSEHOLD.address_code`. |
| `famsize` | `VARCHAR2(20)` | Yes | — | Raw family-size category; converted to `HOUSEHOLD.family_size_code`. |
| `pstatus` | `VARCHAR2(20)` | Yes | — | Raw parent-status code; converted to `HOUSEHOLD.parent_status`. |
| `medu` | `VARCHAR2(20)` | Yes | — | Raw mother education code; validated and converted to `HOUSEHOLD.mother_education`. |
| `fedu` | `VARCHAR2(20)` | Yes | — | Raw father education code; validated and converted to `HOUSEHOLD.father_education`. |
| `mjob` | `VARCHAR2(50)` | Yes | — | Raw mother job category; converted to `HOUSEHOLD.mother_job`. |
| `fjob` | `VARCHAR2(50)` | Yes | — | Raw father job category; converted to `HOUSEHOLD.father_job`. |
| `reason` | `VARCHAR2(50)` | Yes | — | Raw school-choice reason retained in staging; outside the Phase IV target model. |
| `guardian` | `VARCHAR2(50)` | Yes | — | Raw guardian category retained in staging; outside the Phase IV target model. |
| `traveltime` | `VARCHAR2(20)` | Yes | — | Raw travel-time category; validated and converted to `STUDENT.travel_time`. |
| `studytime` | `VARCHAR2(20)` | Yes | — | Raw study-time category; validated and converted to `STUDENT.study_time`. |
| `failures` | `VARCHAR2(20)` | Yes | — | Raw past-failure count; validated and converted to `STUDENT.failures`. |
| `schoolsup` | `VARCHAR2(20)` | Yes | — | Raw school-support indicator retained in staging; outside the target model. |
| `famsup` | `VARCHAR2(20)` | Yes | — | Raw family-support indicator retained in staging; outside the target model. |
| `paid` | `VARCHAR2(20)` | Yes | — | Raw paid-class indicator retained in staging; outside the target model. |
| `activities` | `VARCHAR2(20)` | Yes | — | Raw activity indicator retained in staging; outside the target model. |
| `nursery` | `VARCHAR2(20)` | Yes | — | Raw nursery indicator retained in staging; outside the target model. |
| `higher` | `VARCHAR2(20)` | Yes | — | Raw higher-education intention retained in staging; outside the target model. |
| `internet` | `VARCHAR2(20)` | Yes | — | Raw internet-access indicator retained in staging; outside the target model. |
| `romantic` | `VARCHAR2(20)` | Yes | — | Raw relationship indicator retained in staging; outside the target model. |
| `famrel` | `VARCHAR2(20)` | Yes | — | Raw family-relationship category retained in staging; outside the target model. |
| `freetime` | `VARCHAR2(20)` | Yes | — | Raw free-time category retained in staging; outside the target model. |
| `goout` | `VARCHAR2(20)` | Yes | — | Raw going-out category retained in staging; outside the target model. |
| `dalc` | `VARCHAR2(20)` | Yes | — | Raw workday alcohol-consumption category retained in staging; outside the target model. |
| `walc` | `VARCHAR2(20)` | Yes | — | Raw weekend alcohol-consumption category retained in staging; outside the target model. |
| `health` | `VARCHAR2(20)` | Yes | — | Raw health category retained in staging; outside the target model. |
| `absences` | `VARCHAR2(20)` | Yes | — | Raw absence count; validated and converted to `STUDENT.absences`. |
| `g1` | `VARCHAR2(20)` | Yes | — | Raw first-period grade; validated and converted to `RESULT.g1`. |
| `g2` | `VARCHAR2(20)` | Yes | — | Raw second-period grade; validated and converted to `RESULT.g2`. |
| `g3` | `VARCHAR2(20)` | Yes | — | Raw final grade; validated and converted to `RESULT.g3`. |

### LOAD_AUDIT

**Purpose:** Records row counts changed by each cleaning or target-load step.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `audit_id` | `NUMBER(10)` | No | `pk_load_audit`, sequence default | Generated audit-record key. |
| `step_name` | `VARCHAR2(100)` | No | `nn_load_audit_step_name` | Describes the cleaning or load operation. |
| `rows_affected` | `NUMBER(10)` | No | `ck_load_audit_rows_affected` | Number of rows changed or inserted; cannot be negative. |
| `recorded_at` | `TIMESTAMP` | No | Named NOT NULL, default `SYSTIMESTAMP` | Time the operation count was recorded. |

## Phase V supporting configuration

### EXAMSECURE_RULES

**Purpose:** Stores policy values used by the Phase V PL/SQL package so grade
and absence limits can be changed without editing and recompiling business
logic. This is a configuration table, not a source-data entity.

| Column | Oracle type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `rule_code` | `VARCHAR2(30)` | No | `pk_examsecure_rules` | Unique name for a setting such as `MAX_GRADE`. |
| `numeric_value` | `NUMBER(8,2)` | No | `ck_examsecure_rules_value` | Configured numeric threshold or limit. |
| `description` | `VARCHAR2(200)` | No | Named NOT NULL | Human-readable purpose of the setting. |
| `created_at` | `TIMESTAMP` | No | Named NOT NULL, default `SYSTIMESTAMP` | Time the setting row was created. |

The initial values are `MIN_GRADE = 0`, `MAX_GRADE = 20`,
`PASS_GRADE = 10`, and `MAX_ABSENCES = 93`, based on the range represented
by the Phase IV source and the configured pass-band assumption. If the
institution adopts a different grading policy, update the configuration
values after reviewing the dependent Phase IV check constraints.
