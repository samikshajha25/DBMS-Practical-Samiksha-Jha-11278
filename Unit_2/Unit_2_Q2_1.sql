-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 2
-- Question Number : 2.1
-- Practical Title : ER Model for a Campus Placement System
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q21 CASCADE;
CREATE SCHEMA q21;
SET search_path TO q21;

CREATE TABLE department (dept_id INT PRIMARY KEY, dept_name VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE student (student_id INT PRIMARY KEY,
  first_name VARCHAR(30) NOT NULL, last_name VARCHAR(30) NOT NULL,  -- composite: name
  dob DATE NOT NULL,                                                -- age is derived
  cgpa NUMERIC(4,2) CHECK (cgpa BETWEEN 0 AND 10),
  dept_id INT NOT NULL REFERENCES department);
CREATE TABLE student_skill (student_id INT REFERENCES student ON DELETE CASCADE,
  skill VARCHAR(30), PRIMARY KEY (student_id, skill));              -- multivalued
CREATE TABLE company (company_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL UNIQUE, city VARCHAR(40));
CREATE TABLE job (job_id INT PRIMARY KEY, company_id INT NOT NULL REFERENCES company,
  title VARCHAR(60) NOT NULL, ctc_lpa NUMERIC(5,2) CHECK (ctc_lpa > 0));
CREATE TABLE application (application_id INT PRIMARY KEY,         -- resolves Student M:N Job
  student_id INT NOT NULL REFERENCES student, job_id INT NOT NULL REFERENCES job,
  applied_on DATE NOT NULL, status VARCHAR(12) NOT NULL, UNIQUE (student_id, job_id));
CREATE TABLE interview (application_id INT REFERENCES application ON DELETE CASCADE,
  round_no INT CHECK (round_no > 0), interview_date DATE NOT NULL,
  result VARCHAR(10) CHECK (result IN ('PASS','FAIL','PENDING')),
  PRIMARY KEY (application_id, round_no));                          -- weak entity

INSERT INTO department VALUES (1,'CSE'), (2,'ECE');
INSERT INTO student VALUES (1,'Asha','Nair','2004-02-10',8.6,1), (2,'Rohit','Sahu','2003-07-21',7.4,2);
INSERT INTO student_skill VALUES (1,'SQL'), (1,'Python'), (2,'VLSI');
INSERT INTO company VALUES (1,'TechNova','Pune'), (2,'CircuitWorks','Hyderabad');
INSERT INTO job VALUES (1,1,'Data Analyst',7.5), (2,2,'Design Engineer',6.8);
INSERT INTO application VALUES (1,1,1,'2026-11-01','SHORTLISTED'), (2,2,2,'2026-11-03','APPLIED'),
  (3,1,2,'2026-11-04','APPLIED');
INSERT INTO interview VALUES (1,1,'2026-11-10','PASS'), (1,2,'2026-11-15','PENDING');

SELECT s.student_id, s.first_name || ' ' || s.last_name AS name, date_part('year', age(s.dob)) AS age,
  d.dept_name, string_agg(k.skill, ', ' ORDER BY k.skill) AS skills
  FROM student s JOIN department d USING (dept_id) LEFT JOIN student_skill k USING (student_id)
  GROUP BY s.student_id, d.dept_name ORDER BY s.student_id;
SELECT s.first_name, c.name AS company, j.title, a.status, i.round_no, i.result
  FROM application a JOIN student s USING (student_id) JOIN job j USING (job_id)
  JOIN company c USING (company_id) LEFT JOIN interview i USING (application_id)
  ORDER BY a.application_id, i.round_no;
