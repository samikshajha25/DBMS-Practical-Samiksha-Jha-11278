-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 1
-- Question Number : 1.1
-- Practical Title : University Database Blueprint
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q11 CASCADE;
CREATE SCHEMA q11;
SET search_path TO q11;

-- Conceptual schema
CREATE TABLE department (dept_id INT PRIMARY KEY, dept_name VARCHAR(60) NOT NULL UNIQUE);
CREATE TABLE student (student_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL,
  email VARCHAR(80) NOT NULL UNIQUE, dept_id INT NOT NULL REFERENCES department);
CREATE TABLE course (course_id VARCHAR(10) PRIMARY KEY, title VARCHAR(80) NOT NULL,
  credits INT NOT NULL CHECK (credits BETWEEN 1 AND 6), dept_id INT NOT NULL REFERENCES department);
CREATE TABLE enrollment (student_id INT REFERENCES student, course_id VARCHAR(10) REFERENCES course,
  semester INT CHECK (semester BETWEEN 1 AND 8), grade CHAR(2),
  PRIMARY KEY (student_id, course_id, semester));

INSERT INTO department VALUES (1,'Computer Science'), (2,'Electronics');
INSERT INTO student VALUES (101,'Aarav Sharma','aarav@uni.edu',1), (102,'Diya Verma','diya@uni.edu',2);
INSERT INTO course VALUES ('CS301','DBMS',4,1), ('EC201','Digital Circuits',3,2);
INSERT INTO enrollment VALUES (101,'CS301',3,'A'), (102,'EC201',3,'B+');

-- External schema (user views)
CREATE VIEW student_view AS SELECT s.student_id, s.name, c.title, e.grade
  FROM student s JOIN enrollment e USING (student_id) JOIN course c USING (course_id);
CREATE VIEW faculty_view AS SELECT c.course_id, c.title, s.student_id, s.name
  FROM course c JOIN enrollment e USING (course_id) JOIN student s USING (student_id);
CREATE VIEW exam_cell_view AS SELECT student_id, course_id, semester, grade FROM enrollment;
SELECT * FROM student_view ORDER BY student_id;

-- Physical data independence: new index, same query and result
CREATE INDEX idx_student_name ON student(name);
SELECT * FROM student_view ORDER BY student_id;

-- Logical data independence: new column, view unaffected
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
SELECT * FROM student_view ORDER BY student_id;
