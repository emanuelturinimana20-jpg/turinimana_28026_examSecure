# Normalization Process

## Source Note

The source is the UCI Portuguese student-performance subset. It contains 649 rows and 33 columns. It does not contain `Student_Name`, `Exam_Date`, `Check_In_Time`, `Check_Out_Time`, or invigilator fields. The examples below use actual source values and add only a synthetic `record_id` for table design. They do not invent a student identity or exam session.

## 1. Unnormalized Form (UNF)

**Description:** The raw record combines student demographics, family context, school support, behavior, attendance, and academic results in one row.

**Sample Data (3 real rows):**

| record_id | school | sex | age | address | famsize | Pstatus | Medu | Fedu | Mjob | Fjob | studytime | failures | absences | G1 | G2 | G3 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | GP | F | 18 | U | GT3 | A | 4 | 4 | at_home | teacher | 2 | 0 | 0 | 11 | 11 | 11 |
| 2 | GP | F | 17 | U | GT3 | T | 1 | 1 | at_home | other | 2 | 0 | 9 | 11 | 11 | 11 |
| 3 | GP | F | 15 | U | LE3 | T | 1 | 1 | at_home | other | 2 | 0 | 6 | 12 | 13 | 12 |

## 2. First Normal Form (1NF)

**Rule Applied:** Remove repeating groups and ensure every column holds one atomic value.

**Changes Made:** The source values are already atomic and the semicolon-separated fields are separate columns. Each source row receives a synthetic `record_id`, used as a unique row key. No raw values are replaced or split across repeating cells.

**Sample Data (3 real rows):**

| record_id | school | sex | age | address | famsize | Pstatus | Medu | Fedu | Mjob | Fjob | studytime | failures | absences | G1 | G2 | G3 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | GP | F | 18 | U | GT3 | A | 4 | 4 | at_home | teacher | 2 | 0 | 0 | 11 | 11 | 11 |
| 2 | GP | F | 17 | U | GT3 | T | 1 | 1 | at_home | other | 2 | 0 | 9 | 11 | 11 | 11 |
| 3 | GP | F | 15 | U | LE3 | T | 1 | 1 | at_home | other | 2 | 0 | 6 | 12 | 13 | 12 |

## 3. Second Normal Form (2NF)

**Rule Applied:** Remove partial dependencies in the one-row-per-observation structure.

**Changes Made:** After assigning `record_id` as the primary key, attributes are separated into groups that describe distinct facts about the same source record. The student-profile attributes, school-support attributes, academic performance, and lifestyle/health attributes are placed in separate tables. In this source, `record_id` is a row surrogate, not evidence of the same real person across multiple rows.

**Sample Table: STUDENT_PROFILE**

| record_id | school | sex | age | address | famsize | Pstatus |
|---|---|---|---|---|---|---|
| 1 | GP | F | 18 | U | GT3 | A |
| 2 | GP | F | 17 | U | GT3 | T |
| 3 | GP | F | 15 | U | LE3 | T |

**Sample Table: FAMILY_BACKGROUND**

| record_id | Medu | Fedu | Mjob | Fjob | reason | guardian |
|---|---|---|---|---|---|---|
| 1 | 4 | 4 | at_home | teacher | course | mother |
| 2 | 1 | 1 | at_home | other | course | father |
| 3 | 1 | 1 | at_home | other | other | mother |

**Sample Table: ACADEMIC_PERFORMANCE**

| record_id | studytime | failures | absences | G1 | G2 | G3 |
|---|---|---|---|---|---|---|
| 1 | 2 | 0 | 0 | 11 | 11 | 11 |
| 2 | 2 | 0 | 9 | 11 | 11 | 11 |
| 3 | 2 | 0 | 6 | 12 | 13 | 12 |

## 4. Third Normal Form (3NF)

**Rule Applied:** Remove transitive dependencies.

**Changes Made:** Multi-valued descriptors are grouped by the subject or fact they describe, and every non-key column depends directly on `record_id`. The raw categorical codes remain atomic. Separate lookup tables may be added in Phase 4 only if the source values are repeated and require controlled-domain reference lists.

**Final Tables:**

- **STUDENT_PROFILE**: `record_id` (PK), `school`, `sex`, `age`, `address`, `famsize`, `Pstatus`.
- **FAMILY_BACKGROUND**: `record_id` (PK/FK), `Medu`, `Fedu`, `Mjob`, `Fjob`, `reason`, `guardian`.
- **STUDENT_CONTEXT**: `record_id` (PK/FK), `traveltime`, `studytime`, `failures`, `schoolsup`, `famsup`, `paid`, `activities`, `nursery`, `higher`, `internet`, `romantic`.
- **ACADEMIC_PERFORMANCE**: `record_id` (PK/FK), `absences`, `G1`, `G2`, `G3`.
- **WELLBEING_BEHAVIOR**: `record_id` (PK/FK), `famrel`, `freetime`, `goout`, `Dalc`, `Walc`, `health`.
