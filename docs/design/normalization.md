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

**Rule Applied:** Remove partial dependencies.

**Changes Made:** In 1NF, the primary key is the single synthetic column `record_id`. Because a partial dependency can only occur when a primary key is composite (contains two or more columns), this table has no partial dependencies. Therefore, the 1NF structure automatically satisfies Second Normal Form. No table splits are required at this stage.

**Sample Data:** The table remains unchanged from 1NF.

| record_id | school | sex | age | address | famsize | Pstatus | Medu | Fedu | Mjob | Fjob | studytime | failures | absences | G1 | G2 | G3 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | GP | F | 18 | U | GT3 | A | 4 | 4 | at_home | teacher | 2 | 0 | 0 | 11 | 11 | 11 |
| 2 | GP | F | 17 | U | GT3 | T | 1 | 1 | at_home | other | 2 | 0 | 9 | 11 | 11 | 11 |
| 3 | GP | F | 15 | U | LE3 | T | 1 | 1 | at_home | other | 2 | 0 | 6 | 12 | 13 | 12 |

## 4. Third Normal Form (3NF)

**Rule Applied:** Remove transitive dependencies, where a non-key attribute depends on another non-key attribute rather than directly on the primary key.

**Changes Made:**

- The attribute `school` describes the institution, not the individual student. It is moved to a `SCHOOL` lookup table.
- The attributes `address`, `famsize`, `Pstatus`, `Medu`, `Fedu`, `Mjob`, and `Fjob` describe the family household and are moved to a `HOUSEHOLD` table.
- `G1`, `G2`, and `G3` represent academic results and are moved to a `RESULT` entity in the ExamSecure context.
- The remaining core student and academic-monitoring attributes stay in `STUDENT`.

**Final 3NF Tables:**

1. **SCHOOL:** `school_code` (PK), `school_name`
2. **HOUSEHOLD:** `household_id` (PK), `address`, `famsize`, `Pstatus`, `Medu`, `Fedu`, `Mjob`, `Fjob`
3. **STUDENT:** `record_id` (PK), `school_code` (FK -> SCHOOL), `household_id` (FK -> HOUSEHOLD), `sex`, `age`, `traveltime`, `studytime`, `failures`, `absences`
4. **RESULT:** `result_id` (PK), `record_id` (FK -> STUDENT), `G1`, `G2`, `G3`

## Mapping 3NF Tables to ExamSecure

| 3NF Table from UCI Dataset | Maps to ExamSecure Table | Justification |
|---|---|---|
| SCHOOL | SCHOOL or EXAM_VENUE | Represents the physical institution or location associated with an examination. |
| STUDENT | STUDENT | Stores the core student attributes used by ExamSecure. |
| HOUSEHOLD | Dropped or merged | Family household details are not relevant to exam attendance, identity verification, or result tracking. |
| RESULT | RESULT or EXAM_SESSION | Maps G1/G2/G3 academic scores to exam results and performance tracking; G1/G2/G3 must be treated as historical periods unless an exam-session table is added later. |
