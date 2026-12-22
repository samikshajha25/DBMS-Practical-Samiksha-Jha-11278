-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 1
-- Question Number : 1.2
-- Practical Title : Relational Database Design for a Clinic
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q12 CASCADE;
CREATE SCHEMA q12;
SET search_path TO q12;

CREATE TABLE patient (patient_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL, dob DATE NOT NULL,
  phone VARCHAR(15) NOT NULL UNIQUE);
CREATE TABLE doctor (doctor_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL,
  specialization VARCHAR(40) NOT NULL, fee NUMERIC(8,2) NOT NULL CHECK (fee >= 0));
CREATE TABLE appointment (appt_id INT PRIMARY KEY, patient_id INT NOT NULL REFERENCES patient,
  doctor_id INT NOT NULL REFERENCES doctor, appt_time TIMESTAMP NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'BOOKED' CHECK (status IN ('BOOKED','COMPLETED','CANCELLED')),
  UNIQUE (doctor_id, appt_time));
CREATE TABLE prescription (prescription_id INT PRIMARY KEY, appt_id INT NOT NULL REFERENCES appointment,
  medicine VARCHAR(60) NOT NULL, dosage VARCHAR(40) NOT NULL, days INT NOT NULL CHECK (days > 0));
CREATE TABLE bill (bill_id INT PRIMARY KEY, appt_id INT NOT NULL UNIQUE REFERENCES appointment,
  amount NUMERIC(8,2) NOT NULL CHECK (amount >= 0), paid BOOLEAN NOT NULL DEFAULT FALSE);

INSERT INTO patient VALUES (1,'Ravi Kumar','1990-05-14','9000000001'), (2,'Meena Das','1985-09-30','9000000002');
INSERT INTO doctor VALUES (1,'Dr. Sen','General Medicine',400), (2,'Dr. Iyer','Dermatology',600);
INSERT INTO appointment VALUES (1,1,1,'2026-12-01 10:00','COMPLETED'), (2,2,2,'2026-12-01 11:00','BOOKED');
INSERT INTO prescription VALUES (1,1,'Medicine A','As directed',5);
INSERT INTO bill VALUES (1,1,400,TRUE);

-- Database INSTANCE (data at this moment)
SELECT * FROM patient ORDER BY patient_id;
SELECT a.appt_id, p.name AS patient, d.name AS doctor, a.appt_time, a.status
  FROM appointment a JOIN patient p USING (patient_id) JOIN doctor d USING (doctor_id) ORDER BY a.appt_id;
-- Database SCHEMA (structure)
SELECT table_name, column_name, data_type, is_nullable FROM information_schema.columns
  WHERE table_schema = 'q12' ORDER BY table_name, ordinal_position;

-- EXPECTED ERROR: doctor cannot be double booked
INSERT INTO appointment VALUES (3,2,1,'2026-12-01 10:00','BOOKED');
