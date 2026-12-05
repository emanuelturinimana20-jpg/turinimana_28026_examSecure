# Field Mapping and Logical Data Dictionary

## Raw-to-3NF Mapping

| Raw CSV Column | Target Table | Target Column | Data Type Conversion Needed? | Dropped? |
|---|---|---|---|---|
| school | SCHOOL | school_code | Map GP/MS code to an institution key | N |
| sex | STUDENT | sex | String code | N |
| age | STUDENT | age | Text to integer | N |
| address | HOUSEHOLD | address | String code | N |
| famsize | HOUSEHOLD | famsize | String code | N |
| Pstatus | HOUSEHOLD | Pstatus | String code | N |
| Medu | HOUSEHOLD | Medu | Text to integer | N |
| Fedu | HOUSEHOLD | Fedu | Text to integer | N |
| Mjob | HOUSEHOLD | Mjob | String | N |
| Fjob | HOUSEHOLD | Fjob | String | N |
| traveltime | STUDENT | traveltime | Text to integer | N |
| studytime | STUDENT | studytime | Text to integer | N |
| failures | STUDENT | failures | Text to integer | N |
| absences | STUDENT | absences | Text to integer | N |
| G1 | RESULT | G1 | Text to integer | N |
| G2 | RESULT | G2 | Text to integer | N |
| G3 | RESULT | G3 | Text to integer | N |
| reason, guardian | N/A | N/A | No ExamSecure mapping proposed | Y |
| schoolsup through romantic | N/A | N/A | Support and relationship fields are outside the focused exam-tracking schema | Y |
| famrel through health | N/A | N/A | Wellbeing fields are outside the focused exam-tracking schema | Y |
| N/A | N/A | record_id | Generate integer surrogate key | N |

## Logical Data Dictionary

### SCHOOL

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| school_code | String | Yes | Yes | Institution code or generated key for GP/MS. |
| school_name | String | Yes | No | Human-readable institution name. |

### HOUSEHOLD

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| household_id | Number | Yes | Yes | Household surrogate key. |
| address | String | Yes | No | Urban or rural address code. |
| famsize | String | Yes | No | Family size category. |
| Pstatus | String | Yes | No | Parent cohabitation status. |
| Medu | Number | Yes | No | Mother's education level code. |
| Fedu | Number | Yes | No | Father's education level code. |
| Mjob | String | Yes | No | Mother's job category. |
| Fjob | String | Yes | No | Father's job category. |

### STUDENT

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| record_id | Number | Yes | Yes | Synthetic key for one source record. |
| school_code | String | Yes | No | Foreign key to SCHOOL. |
| household_id | Number | No | No | Foreign key to HOUSEHOLD when household details are retained. |
| sex | String | Yes | No | Student sex code. |
| age | Number | Yes | No | Student age. |
| traveltime | Number | Yes | No | Travel-time category. |
| studytime | Number | Yes | No | Study-time category. |
| failures | Number | Yes | No | Past class failures. |
| absences | Number | Yes | No | Recorded absences. |

### RESULT

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| result_id | Number | Yes | Yes | Result record surrogate key. |
| record_id | Number | Yes | No | Foreign key to STUDENT. |
| G1 | Number | Yes | No | First-period grade. |
| G2 | Number | Yes | No | Second-period grade. |
| G3 | Number | Yes | No | Final grade. |

## Logical ERD

Create the logical Crow's Foot ERD in draw.io or Lucidchart using these entities and relationships:

- `SCHOOL` has one or more `STUDENT` records; a `STUDENT` belongs to one `SCHOOL`.
- `HOUSEHOLD` may have one or more `STUDENT` records; this relationship is optional if household details are dropped from the final ExamSecure schema.
- `STUDENT` has one or more `RESULT` records.
- Use logical types: String, Number, and Date only where applicable.
- Publish the diagram, set public/view access, test the link in a private window, and replace the README placeholder with the direct link.
