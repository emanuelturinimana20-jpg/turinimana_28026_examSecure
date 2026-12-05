# Dataset Card: ExamSecure Raw Data

- **Source Name:** UCI Student Performance Dataset (Portuguese course subset)
- **Source Link:** https://archive.ics.uci.edu/dataset/320/student+performance
- **Download Link:** https://archive.ics.uci.edu/ml/machine-learning-databases/00320/student.zip
- **License:** Creative Commons Attribution 4.0 International (CC BY 4.0)
- **Format:** CSV, semicolon-separated
- **Size:** 649 rows, 33 columns
- **Date Collected/Accessed:** 2026-12-06
- **What one record represents:** One record represents the demographics, school support, behavior, and final academic performance values for one student record in the Portuguese course subset.
- **Anonymization Note:** The source dataset does not contain student names or direct identifiers. The repository has not invented a student name or identity. A synthetic `record_id` may be assigned only during normalization to provide a primary key.

## Quality Issues

- Missing values: 0 missing cells across 649 rows and 33 columns.
- Duplicate rows: 0 exact duplicate rows.
- Inconsistent formatting: 0 inconsistent exam-date or attendance-time formats were found because the source has no `Exam_Date`, `Check_In_Time`, or `Check_Out_Time` columns.
- Identifier issue: 0 `Student_ID` values are present; the source has no direct identifier column.
- Name issue: 0 student names are present in the source.
- Separator/quoting issue: 0 malformed quoted fields were found. The file is semicolon-separated and all 33 header fields parse successfully.
- Score range: `G1`, `G2`, and `G3` use numeric values from the source scale. The raw file should not be altered for this phase.
