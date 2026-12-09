# Phase I Business Process

**Process:** Examination Day Attendance Check-in and Irregularity Logging

**Modeling tool:** diagrams.net (draw.io)

**Diagram:** [View the Phase I swimlane diagram](phase1_exam_attendance.png)

**Editable source:** [Open the draw.io source](phase1_exam_attendance.drawio)

## Proposed workflow

The swimlane shows the conceptual process selected for Phase I:

1. A student arrives for a scheduled examination.
2. The invigilator verifies the candidate and records check-in.
3. After the examination, the invigilator records check-out.
4. The ExamSecure system compares the recorded times with the exam schedule.
5. A record within the schedule is saved as attendance; an out-of-schedule
   event is sent to the academic administrator for review and follow-up.

The project PDB currently contains no exam schedule, attendance event, or
check-in/check-out tables. This diagram documents the proposed business
process; it is not evidence that this workflow is implemented. Phase VII
innovation and live demonstrations use the actual UCI performance records
and Phase VI policy-audit log instead.
