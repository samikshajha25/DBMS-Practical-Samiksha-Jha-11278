# Q1.2 Clinic Database Design

## Data dictionary
| Table.attribute | Type | Meaning / constraint |
|---|---|---|
| patient.patient_id | INT | PK |
| patient.name | VARCHAR(60) | required |
| patient.dob | DATE | required |
| patient.phone | VARCHAR(15) | required, unique |
| doctor.doctor_id | INT | PK |
| doctor.name | VARCHAR(60) | required |
| doctor.specialization | VARCHAR(40) | required |
| doctor.fee | NUMERIC(8,2) | >= 0 |
| appointment.appt_id | INT | PK |
| appointment.patient_id | INT | FK to patient |
| appointment.doctor_id | INT | FK to doctor |
| appointment.appt_time | TIMESTAMP | unique per doctor |
| appointment.status | VARCHAR(10) | BOOKED, COMPLETED, CANCELLED |
| prescription.prescription_id | INT | PK |
| prescription.appt_id | INT | FK to appointment |
| prescription.medicine | VARCHAR(60) | required |
| prescription.dosage | VARCHAR(40) | required |
| prescription.days | INT | > 0 |
| bill.bill_id | INT | PK |
| bill.appt_id | INT | FK, one bill per visit |
| bill.amount | NUMERIC(8,2) | >= 0 |
| bill.paid | BOOLEAN | default false |

## Schema vs instance
The schema is the structure (tables, columns, constraints) and changes rarely. The instance is the data at a given moment, such as Ravi Kumar's row, and changes often.

## Why a DBMS instead of files
- **Redundancy:** patient details are stored once and referenced by key.
- **Consistency:** constraints reject invalid data such as double booking.
- **Concurrent access:** transactions and locks protect simultaneous users.
- **Recovery:** write-ahead logging and backups restore data after a crash.
