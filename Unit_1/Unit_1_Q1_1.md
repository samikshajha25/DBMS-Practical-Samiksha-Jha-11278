# Q1.1 University Database Blueprint

## Database users
| User | Responsibilities | Data required |
|---|---|---|
| Administrator | Schema, accounts, security, backup | All data and metadata |
| Faculty | Views class lists, submits grades | Courses, enrolled students, grades |
| Student | Views profile, registers, checks results | Own profile, enrolments, grades |
| Examination cell | Verifies eligibility, publishes results | Enrolments, semester, grades |

## Three-schema architecture
```mermaid
flowchart TB
  A[Student view] --> L
  B[Faculty view] --> L
  C[Exam cell view] --> L
  L["Conceptual level: Department, Student, Course, Enrollment"] --> P["Internal level: files, indexes, pages"]
  P --> D[(Disk)]
```

## Logical schema
- Department(dept_id PK, dept_name)
- Student(student_id PK, name, email, dept_id FK)
- Course(course_id PK, title, credits, dept_id FK)
- Enrollment(student_id PK FK, course_id PK FK, semester PK, grade)

## Data independence
- **Logical:** the conceptual schema changes without changing user views. Adding `phone` to Student does not affect `student_view`.
- **Physical:** storage changes without changing the conceptual schema. Adding an index leaves queries unchanged.

Removing or renaming data that a view uses would still require changing that view.
