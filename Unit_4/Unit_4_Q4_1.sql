-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 4
-- Question Number : 4.1
-- Practical Title : Functional Dependency and Candidate-Key Analyzer
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q41 CASCADE;
CREATE SCHEMA q41;
SET search_path TO q41;

CREATE TABLE fd (lhs TEXT[], rhs TEXT[]);
INSERT INTO fd VALUES ('{Student_ID}','{Student_Name,Dept_ID}'), ('{Dept_ID}','{Dept_Name}'),
 ('{Course_ID}','{Course_Name,Faculty_ID}'), ('{Faculty_ID}','{Faculty_Name}'),
 ('{Student_ID,Course_ID}','{Grade}');

-- Attribute closure: apply FDs until nothing new is added
CREATE FUNCTION closure(attrs TEXT[]) RETURNS TEXT[] LANGUAGE plpgsql AS $$
DECLARE result TEXT[] := attrs; f RECORD; changed BOOLEAN := TRUE;
BEGIN
  WHILE changed LOOP
    changed := FALSE;
    FOR f IN SELECT * FROM q41.fd LOOP
      IF f.lhs <@ result AND NOT f.rhs <@ result THEN
        result := ARRAY(SELECT DISTINCT unnest(result || f.rhs) ORDER BY 1);
        changed := TRUE;
      END IF;
    END LOOP;
  END LOOP;
  RETURN result;
END $$;

SELECT x AS attributes, closure(x) AS closure, cardinality(closure(x)) = 9 AS is_superkey
FROM (VALUES ('{Student_ID}'::TEXT[]), ('{Course_ID}'), ('{Dept_ID}'), ('{Faculty_ID}'),
 ('{Student_ID,Course_ID}'), ('{Student_ID,Course_ID,Dept_ID}')) v(x);

-- Find candidate keys by testing every attribute subset
CREATE TABLE attr (bit INT, a TEXT);
INSERT INTO attr SELECT ord-1, a FROM unnest(ARRAY['Student_ID','Student_Name','Dept_ID','Dept_Name',
 'Course_ID','Course_Name','Faculty_ID','Faculty_Name','Grade']) WITH ORDINALITY u(a,ord);
WITH subsets AS (SELECT array_agg(a ORDER BY bit) AS s
   FROM generate_series(1,511) m JOIN attr ON (m & (1 << bit)) <> 0 GROUP BY m),
 superkeys AS (SELECT s FROM subsets WHERE cardinality(closure(s)) = 9)
SELECT s AS candidate_key FROM superkeys k
WHERE NOT EXISTS (SELECT 1 FROM superkeys o WHERE o.s <@ k.s AND o.s <> k.s);
