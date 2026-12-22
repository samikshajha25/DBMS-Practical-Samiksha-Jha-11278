# Q2.2 Keys and Integrity Constraints

| Table | Candidate keys | Primary key | Foreign keys |
|---|---|---|---|
| student | student_id; roll_no; email | student_id | none |
| subject | subject_id; subject_code | subject_id | none |
| exam | exam_id; (subject_id, exam_date) | exam_id | subject_id |
| question | question_id | question_id | exam_id |
| student_response | (student_id, question_id) | (student_id, question_id) | student_id, question_id |

- **Domain integrity:** options must be A-D and marks 0-100.
- **Entity integrity:** primary keys are unique and not NULL.
- **Referential integrity:** foreign key values must exist in the parent table.

## Rejected cases
NULL and duplicate keys break entity integrity. A response to question 99, or deleting a student who has responses, breaks referential integrity. Option Z and 150 marks break domain integrity.
