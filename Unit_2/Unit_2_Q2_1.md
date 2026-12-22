# Q2.1 Campus Placement ER Model

```mermaid
erDiagram
  DEPARTMENT ||--o{ STUDENT : has
  STUDENT ||--o{ STUDENT_SKILL : possesses
  COMPANY ||--o{ JOB : offers
  STUDENT ||--o{ APPLICATION : submits
  JOB ||--o{ APPLICATION : receives
  APPLICATION ||--o{ INTERVIEW : has
  DEPARTMENT {
    int dept_id PK
    string dept_name UK
  }
  STUDENT {
    int student_id PK
    string first_name
    string last_name
    date dob
    decimal cgpa
    int dept_id FK
  }
  STUDENT_SKILL {
    int student_id PK, FK
    string skill PK
  }
  COMPANY {
    int company_id PK
    string name UK
    string city
  }
  JOB {
    int job_id PK
    int company_id FK
    string title
    decimal ctc_lpa
  }
  APPLICATION {
    int application_id PK
    int student_id FK
    int job_id FK
    date applied_on
    string status
  }
  INTERVIEW {
    int application_id PK, FK
    int round_no PK
    date interview_date
    string result
  }
```

## Attribute types
- **Key:** student_id, dept_id, company_id, job_id, application_id
- **Composite:** student name (first_name, last_name)
- **Multivalued:** skills (table `student_skill`)
- **Derived:** age, from dob

## Cardinality and participation
| Relationship | Cardinality | Participation |
|---|---|---|
| Department-Student | 1:N | Student total, Department partial |
| Student-Skill | 1:N | Skill total, Student partial |
| Company-Job | 1:N | Job total, Company partial |
| Student-Job | M:N via Application | Application total, Student and Job partial |
| Application-Interview | 1:N | Interview total (weak entity), Application partial |
