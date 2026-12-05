# Field Mapping and Logical Data Dictionary

## Raw-to-3NF Mapping

| Raw CSV Column | Target Table | Target Column | Data Type Conversion Needed? | Dropped? |
|---|---|---|---|---|
| school | STUDENT_PROFILE | school | String code | N |
| sex | STUDENT_PROFILE | sex | String code | N |
| age | STUDENT_PROFILE | age | Text to integer | N |
| address | STUDENT_PROFILE | address | String code | N |
| famsize | STUDENT_PROFILE | famsize | String code | N |
| Pstatus | STUDENT_PROFILE | Pstatus | String code | N |
| Medu | FAMILY_BACKGROUND | Medu | Text to integer | N |
| Fedu | FAMILY_BACKGROUND | Fedu | Text to integer | N |
| Mjob | FAMILY_BACKGROUND | Mjob | String | N |
| Fjob | FAMILY_BACKGROUND | Fjob | String | N |
| reason | FAMILY_BACKGROUND | reason | String | N |
| guardian | FAMILY_BACKGROUND | guardian | String | N |
| traveltime | STUDENT_CONTEXT | traveltime | Text to integer | N |
| studytime | STUDENT_CONTEXT | studytime | Text to integer | N |
| failures | STUDENT_CONTEXT | failures | Text to integer | N |
| schoolsup | STUDENT_CONTEXT | schoolsup | String code | N |
| famsup | STUDENT_CONTEXT | famsup | String code | N |
| paid | STUDENT_CONTEXT | paid | String code | N |
| activities | STUDENT_CONTEXT | activities | String code | N |
| nursery | STUDENT_CONTEXT | nursery | String code | N |
| higher | STUDENT_CONTEXT | higher | String code | N |
| internet | STUDENT_CONTEXT | internet | String code | N |
| romantic | STUDENT_CONTEXT | romantic | String code | N |
| famrel | WELLBEING_BEHAVIOR | famrel | Text to integer | N |
| freetime | WELLBEING_BEHAVIOR | freetime | Text to integer | N |
| goout | WELLBEING_BEHAVIOR | goout | Text to integer | N |
| Dalc | WELLBEING_BEHAVIOR | Dalc | Text to integer | N |
| Walc | WELLBEING_BEHAVIOR | Walc | Text to integer | N |
| health | WELLBEING_BEHAVIOR | health | Text to integer | N |
| absences | ACADEMIC_PERFORMANCE | absences | Text to integer | N |
| G1 | ACADEMIC_PERFORMANCE | G1 | Text to integer | N |
| G2 | ACADEMIC_PERFORMANCE | G2 | Text to integer | N |
| G3 | ACADEMIC_PERFORMANCE | G3 | Text to integer | N |
| N/A | N/A | record_id | Generate integer surrogate key | N |

## Logical Data Dictionary

### STUDENT_PROFILE

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| record_id | Number | Yes | Yes | Synthetic key for one source row. |
| school | String | Yes | No | Source school code. |
| sex | String | Yes | No | Student sex code. |
| age | Number | Yes | No | Student age. |
| address | String | Yes | No | Urban or rural address code. |
| famsize | String | Yes | No | Family size category. |
| Pstatus | String | Yes | No | Parent cohabitation status. |

### FAMILY_BACKGROUND

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| record_id | Number | Yes | Yes | Links to STUDENT_PROFILE. |
| Medu | Number | Yes | No | Mother's education level code. |
| Fedu | Number | Yes | No | Father's education level code. |
| Mjob | String | Yes | No | Mother's job category. |
| Fjob | String | Yes | No | Father's job category. |
| reason | String | Yes | No | Reason for course-school choice. |
| guardian | String | Yes | No | Student guardian category. |

### STUDENT_CONTEXT

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| record_id | Number | Yes | Yes | Links to STUDENT_PROFILE. |
| traveltime | Number | Yes | No | Travel-time category. |
| studytime | Number | Yes | No | Weekly study-time category. |
| failures | Number | Yes | No | Past class failures. |
| schoolsup | String | Yes | No | Extra educational support. |
| famsup | String | Yes | No | Family educational support. |
| paid | String | Yes | No | Extra paid course. |
| activities | String | Yes | No | Extra-curricular activities. |
| nursery | String | Yes | No | Nursery attendance. |
| higher | String | Yes | No | Intends to pursue higher education. |
| internet | String | Yes | No | Internet access at home. |
| romantic | String | Yes | No | In a romantic relationship. |

### ACADEMIC_PERFORMANCE

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| record_id | Number | Yes | Yes | Links to STUDENT_PROFILE. |
| absences | Number | Yes | No | Recorded absences. |
| G1 | Number | Yes | No | First-period grade. |
| G2 | Number | Yes | No | Second-period grade. |
| G3 | Number | Yes | No | Final grade. |

### WELLBEING_BEHAVIOR

| Column Name | Logical Data Type | Required | Unique | Description |
|---|---|---|---|---|
| record_id | Number | Yes | Yes | Links to STUDENT_PROFILE. |
| famrel | Number | Yes | No | Family relationship quality category. |
| freetime | Number | Yes | No | Free-time category. |
| goout | Number | Yes | No | Going-out frequency category. |
| Dalc | Number | Yes | No | Workday alcohol consumption category. |
| Walc | Number | Yes | No | Weekend alcohol consumption category. |
| health | Number | Yes | No | Current health category. |

## Logical ERD

Create the logical Crow's Foot ERD in draw.io or Lucidchart using these entities and relationships:

- `STUDENT_PROFILE` has one optional/one record for `FAMILY_BACKGROUND`, `STUDENT_CONTEXT`, `ACADEMIC_PERFORMANCE`, and `WELLBEING_BEHAVIOR` because each final table is split from the same source record.
- `STUDENT_PROFILE.record_id` is the primary key.
- Each related table uses `record_id` as a foreign key and primary key in this one-to-one decomposition.
- Use logical types: String, Number only.
- Publish the diagram, set public/view access, test the link in a private window, and replace the placeholder in the README with the direct link.
