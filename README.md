# DBMS Practical Assignment

- **Name:** YOUR_NAME
- **Roll Number:** YOUR_ROLL_NO
- **Database:** PostgreSQL 16

## Attempted practicals
| Unit | Questions |
|---|---|
| 1 | 1.1 University Database Blueprint, 1.2 Clinic Database Design |
| 2 | 2.1 Campus Placement ER Model, 2.2 Keys and Integrity Constraints |
| 3 | 3.1 Academic Records, 3.2 Retail Analytics |
| 4 | 4.1 Functional Dependencies, 4.2 Normalization |
| 5 | 5.1 PL/pgSQL Toolkit, 5.2 Audit Triggers |

## How to run
```bash
createdb -U postgres dbms_practical
psql -U postgres -d dbms_practical -a -f Unit_1/Unit_1_Q1_1.sql
```
Run the other files the same way. Each script uses its own schema and can be run again. Statements marked EXPECTED or DENIED fail on purpose to show the constraints and permissions working. Outputs are in each `outputs/` folder; written answers are in the `.md` files.
