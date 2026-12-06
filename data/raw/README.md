# Exam Data Source

The Phase IV load uses the Portuguese course subset from the UCI Machine
Learning Repository's Student Performance dataset.

- Source: https://archive.ics.uci.edu/dataset/320/student+performance
- Download: https://archive.ics.uci.edu/ml/machine-learning-databases/00320/student.zip
- Original files: `student-mat.csv` and `student-por.csv`
- Phase IV input: `exam_data.csv`, byte-for-byte identical to `student-por.csv`
- Record count: 649 rows, 33 columns
- Subject subset: Portuguese
- `G1`, `G2`, and `G3` are historical period grades from the source.
- The source does not include stable student/household IDs, exam dates, or
  attendance times. Phase IV creates source-row keys only; they are not real
  student identifiers and do not invent exam or attendance events.
- `student-merge.R` is an exploratory join of matching demographic attributes
  across the math and Portuguese files. Its 382 joined rows are not used in the
  Phase IV load because those attributes do not prove real-world identity.
