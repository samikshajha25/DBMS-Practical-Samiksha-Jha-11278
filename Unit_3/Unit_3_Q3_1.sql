-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 3
-- Question Number : 3.1
-- Practical Title : Academic Records: DDL, DML and Constraints
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q31 CASCADE;
CREATE SCHEMA q31;
SET search_path TO q31;

-- CREATE
CREATE TABLE department (dept_id INT PRIMARY KEY, dept_name VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE student (student_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL,
  email VARCHAR(80) NOT NULL UNIQUE, age INT CHECK (age BETWEEN 16 AND 40),
  dept_id INT NOT NULL REFERENCES department);
CREATE TABLE faculty (faculty_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL,
  salary NUMERIC(10,2) CHECK (salary > 0), dept_id INT NOT NULL REFERENCES department);
CREATE TABLE course (course_id VARCHAR(8) PRIMARY KEY, title VARCHAR(60) NOT NULL,
  credits INT CHECK (credits BETWEEN 1 AND 6), dept_id INT NOT NULL REFERENCES department,
  faculty_id INT REFERENCES faculty);
CREATE TABLE enrollment (student_id INT REFERENCES student ON DELETE CASCADE,
  course_id VARCHAR(8) REFERENCES course, grade CHAR(2) CHECK (grade IN ('O','A+','A','B+','B','C','F')),
  PRIMARY KEY (student_id, course_id));

-- INSERT
INSERT INTO department VALUES (1,'CSE'), (2,'ECE'), (3,'Mathematics');
INSERT INTO student VALUES (1,'Aman','aman@u.edu',19,1), (2,'Bhavna','bhavna@u.edu',20,1),
 (3,'Chirag','chirag@u.edu',21,2), (4,'Divya','divya@u.edu',19,2), (5,'Esha','esha@u.edu',22,3),
 (6,'Farhan','farhan@u.edu',20,3), (7,'Gauri','gauri@u.edu',18,1), (8,'Harsh','harsh@u.edu',21,2);
INSERT INTO faculty VALUES (1,'Prof. Rao',90000,1), (2,'Prof. Khan',85000,2),
 (3,'Prof. Joshi',80000,3), (4,'Prof. Mitra',95000,1);
INSERT INTO course VALUES ('CS301','DBMS',4,1,1), ('CS302','Operating Systems',4,1,4),
 ('EC201','Digital Circuits',3,2,2), ('EC202','Signals',3,2,2),
 ('MA101','Calculus',4,3,3), ('MA102','Linear Algebra',3,3,3);
INSERT INTO enrollment VALUES (1,'CS301','A'), (1,'CS302','B+'), (2,'CS301','O'), (2,'MA101','A'),
 (3,'EC201','B'), (3,'EC202','C'), (4,'EC201','A+'), (5,'MA101','A'), (5,'MA102','B+'),
 (6,'MA102','F'), (7,'CS301','B'), (8,'EC202','A');

-- ALTER
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
ALTER TABLE course ALTER COLUMN title TYPE VARCHAR(100);

-- UPDATE
UPDATE student SET phone = '9000000010' WHERE student_id = 1;
UPDATE faculty SET salary = salary * 1.10 WHERE dept_id = 1;
SELECT * FROM student ORDER BY student_id;
SELECT faculty_id, name, salary FROM faculty ORDER BY faculty_id;

-- Safe DELETE inside a transaction
BEGIN;
SELECT * FROM enrollment WHERE student_id = 8;
DELETE FROM student WHERE student_id = 8;   -- enrolments cascade
SELECT COUNT(*) AS remaining_students FROM student;
COMMIT;

-- DROP (temporary table)
CREATE TABLE temp_notes (note TEXT);
DROP TABLE temp_notes;

-- CONSTRAINT TESTS: all EXPECTED to fail
INSERT INTO student VALUES (9,'Ira','aman@u.edu',20,1,NULL);   -- UNIQUE
INSERT INTO student VALUES (10,NULL,'x@u.edu',20,1,NULL);      -- NOT NULL
INSERT INTO student VALUES (11,'Jai','jai@u.edu',12,1,NULL);   -- CHECK
INSERT INTO student VALUES (12,'Kia','kia@u.edu',20,9,NULL);   -- FOREIGN KEY
INSERT INTO enrollment VALUES (1,'CS301','A');                 -- PRIMARY KEY
