# Q4.1 Functional Dependencies and Keys

Assumption: each student has one department; each course has one faculty member.

1. Student_ID -> Student_Name, Dept_ID
2. Dept_ID -> Dept_Name
3. Course_ID -> Course_Name, Faculty_ID
4. Faculty_ID -> Faculty_Name
5. Student_ID, Course_ID -> Grade

## Closures
- {Student_ID}+ = {Student_ID, Student_Name, Dept_ID, Dept_Name}
- {Course_ID}+ = {Course_ID, Course_Name, Faculty_ID, Faculty_Name}
- {Student_ID, Course_ID}+: FD1 adds Student_Name, Dept_ID; FD2 adds Dept_Name; FD3 adds Course_Name, Faculty_ID; FD4 adds Faculty_Name; FD5 adds Grade. All 9 attributes.

## Keys
- **Candidate key:** (Student_ID, Course_ID). Neither alone is enough, and neither appears on a right-hand side, so both are needed.
- **Primary key:** (Student_ID, Course_ID), the only candidate key.
- **Super key:** any superset, such as (Student_ID, Course_ID, Dept_ID).

## Problem dependencies
- **Partial:** Student_ID -> Student_Name, Dept_ID; Course_ID -> Course_Name, Faculty_ID.
- **Transitive:** Student_ID -> Dept_ID -> Dept_Name; Course_ID -> Faculty_ID -> Faculty_Name.
