-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 2
-- Question Number : 2.2
-- Practical Title : Relational Model, Keys and Integrity Constraints
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q22 CASCADE;
CREATE SCHEMA q22;
SET search_path TO q22;

CREATE DOMAIN marks_t AS INT CHECK (VALUE BETWEEN 0 AND 100);
CREATE TABLE student (student_id INT PRIMARY KEY, roll_no VARCHAR(15) NOT NULL UNIQUE,
  name VARCHAR(60) NOT NULL, email VARCHAR(80) NOT NULL UNIQUE);
CREATE TABLE subject (subject_id INT PRIMARY KEY, subject_code VARCHAR(10) NOT NULL UNIQUE,
  title VARCHAR(60) NOT NULL);
CREATE TABLE exam (exam_id INT PRIMARY KEY, subject_id INT NOT NULL REFERENCES subject,
  exam_date DATE NOT NULL, max_marks marks_t NOT NULL, UNIQUE (subject_id, exam_date));
CREATE TABLE question (question_id INT PRIMARY KEY, exam_id INT NOT NULL REFERENCES exam,
  question_text TEXT NOT NULL, correct_option CHAR(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
  marks marks_t NOT NULL);
CREATE TABLE student_response (student_id INT REFERENCES student, question_id INT REFERENCES question,
  selected_option CHAR(1) CHECK (selected_option IN ('A','B','C','D')),
  PRIMARY KEY (student_id, question_id));

INSERT INTO student VALUES (1,'R001','Kiran','kiran@uni.edu'), (2,'R002','Neha','neha@uni.edu');
INSERT INTO subject VALUES (1,'CS301','DBMS');
INSERT INTO exam VALUES (1,1,'2026-12-10',50);
INSERT INTO question VALUES (1,1,'Which key uniquely identifies a row?','A',2),
  (2,1,'Which SQL command removes a table?','C',2);
INSERT INTO student_response VALUES (1,1,'A'), (1,2,'B'), (2,1,'A');

SELECT s.name, SUM(CASE WHEN r.selected_option = q.correct_option THEN q.marks ELSE 0 END) AS score
  FROM student s JOIN student_response r USING (student_id) JOIN question q USING (question_id)
  GROUP BY s.student_id ORDER BY s.student_id;

-- INVALID CASES: every statement below is EXPECTED to fail
INSERT INTO student VALUES (NULL,'R003','Test','t@uni.edu');   -- entity: NULL key
INSERT INTO student VALUES (1,'R004','Copy','c@uni.edu');      -- entity: duplicate key
INSERT INTO student_response VALUES (1,99,'A');                -- referential: no question 99
UPDATE student_response SET selected_option = 'Z' WHERE student_id = 1 AND question_id = 1; -- domain
UPDATE exam SET max_marks = 150 WHERE exam_id = 1;             -- domain
DELETE FROM student WHERE student_id = 1;                      -- referential: has responses
