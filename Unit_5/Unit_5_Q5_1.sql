-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 5
-- Question Number : 5.1
-- Practical Title : PL/pgSQL Stored Procedure and Function Toolkit
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q51 CASCADE;
CREATE SCHEMA q51;
SET search_path TO q51;

CREATE TABLE employee (emp_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, department VARCHAR(30) NOT NULL,
  basic NUMERIC(10,2) NOT NULL, allowances NUMERIC(10,2) NOT NULL, deductions NUMERIC(10,2) NOT NULL);
CREATE TABLE salary_transaction (txn_id SERIAL PRIMARY KEY, emp_id INT NOT NULL REFERENCES employee,
  pay_month DATE NOT NULL, net_salary NUMERIC(10,2) NOT NULL, remark VARCHAR(20), UNIQUE (emp_id, pay_month));
INSERT INTO employee VALUES (1,'Ishaan','IT',50000,10000,5000), (2,'Jyoti','IT',30000,4000,2000),
 (3,'Kabir','HR',40000,6000,3000);

CREATE FUNCTION net_salary(p_basic NUMERIC, p_allow NUMERIC, p_deduct NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
BEGIN
  IF p_basic < 0 OR p_allow < 0 OR p_deduct < 0 THEN
    RAISE EXCEPTION 'Salary components must be non-negative';
  END IF;
  IF p_deduct > p_basic + p_allow THEN
    RAISE EXCEPTION 'Deductions exceed gross salary';
  END IF;
  RETURN p_basic + p_allow - p_deduct;
END $$;

CREATE PROCEDURE process_payroll(p_dept VARCHAR, p_month DATE) LANGUAGE plpgsql AS $$
DECLARE
  cur CURSOR FOR SELECT * FROM q51.employee WHERE department = p_dept ORDER BY emp_id;
  emp q51.employee%ROWTYPE;
  v_net NUMERIC; v_remark VARCHAR(20); v_count INT := 0;
BEGIN
  OPEN cur;
  LOOP
    FETCH cur INTO emp;
    EXIT WHEN NOT FOUND;
    BEGIN
      v_net := q51.net_salary(emp.basic, emp.allowances, emp.deductions);
      IF v_net >= 50000 THEN v_remark := 'HIGH BAND'; ELSE v_remark := 'STANDARD'; END IF;
      INSERT INTO q51.salary_transaction (emp_id, pay_month, net_salary, remark)
      VALUES (emp.emp_id, p_month, v_net, v_remark);
      v_count := v_count + 1;
    EXCEPTION
      WHEN unique_violation THEN RAISE NOTICE 'Employee % already paid for %', emp.emp_id, p_month;
      WHEN OTHERS THEN RAISE NOTICE 'Employee %: %', emp.emp_id, SQLERRM;
    END;
  END LOOP;
  CLOSE cur;
  RAISE NOTICE '% salaries processed for %', v_count, p_dept;
END $$;

-- Valid tests
SELECT net_salary(50000,10000,5000) AS net;
CALL process_payroll('IT','2026-12-01');
SELECT * FROM salary_transaction ORDER BY txn_id;
-- Invalid tests
CALL process_payroll('IT','2026-12-01');        -- duplicate month (handled)
CALL process_payroll('Sales','2026-12-01');     -- no such department
SELECT net_salary(-1000,0,0);                   -- EXPECTED ERROR
SELECT net_salary(1000,0,5000);                 -- EXPECTED ERROR
