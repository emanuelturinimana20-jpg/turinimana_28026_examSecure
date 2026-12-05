# Exam Data Source

The raw dataset is derived from the UCI Machine Learning Repository's Student Performance dataset.

- Source: https://archive.ics.uci.edu/dataset/320/student+performance
- Download: https://archive.ics.uci.edu/ml/machine-learning-databases/00320/student.zip
- Original files: `student-mat.csv` and `student-por.csv`
- Combined output: `exam_data.csv`
- Record count: 1,044 records
- Subjects: Mathematics and Portuguese
- `Score` is the final grade (`G3`) from each original course file.
- `Exam_Date`, `Check_In_Time`, and `Check_Out_Time` are blank because the source dataset does not provide those fields. Student IDs are synthetic identifiers added to combine the two course files; they are not original UCI identifiers.
