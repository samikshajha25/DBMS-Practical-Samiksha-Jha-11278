-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 4
-- Question Number : 4.2
-- Practical Title : Normalization Case Study: 1NF to BCNF
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q42 CASCADE;
CREATE SCHEMA q42;
SET search_path TO q42;

-- 1NF: atomic values, key (order_id, product_id)
CREATE TABLE order_flat (order_id INT, order_date DATE, customer_id INT, customer_name TEXT,
  customer_city TEXT, product_id INT, product_name TEXT, unit_price NUMERIC(10,2), quantity INT,
  PRIMARY KEY (order_id, product_id));
INSERT INTO order_flat VALUES (1,'2026-10-01',10,'Anita','Raipur',100,'Pen',10,5),
 (1,'2026-10-01',10,'Anita','Raipur',101,'Bag',800,1),
 (2,'2026-10-04',11,'Bharat','Bhilai',100,'Pen',10,20),
 (3,'2026-10-09',10,'Anita','Raipur',102,'Lamp',450,2);

-- 2NF: remove partial dependencies
CREATE TABLE order_2nf AS SELECT DISTINCT order_id, order_date, customer_id, customer_name, customer_city FROM order_flat;
ALTER TABLE order_2nf ADD PRIMARY KEY (order_id);
CREATE TABLE product AS SELECT DISTINCT product_id, product_name, unit_price FROM order_flat;
ALTER TABLE product ADD PRIMARY KEY (product_id);

-- 3NF: remove transitive dependency
CREATE TABLE customer AS SELECT DISTINCT customer_id, customer_name, customer_city FROM order_2nf;
ALTER TABLE customer ADD PRIMARY KEY (customer_id);
CREATE TABLE orders AS SELECT order_id, order_date, customer_id FROM order_2nf;
ALTER TABLE orders ADD PRIMARY KEY (order_id), ADD FOREIGN KEY (customer_id) REFERENCES customer;
CREATE TABLE order_item AS SELECT order_id, product_id, quantity FROM order_flat;
ALTER TABLE order_item ADD PRIMARY KEY (order_id, product_id),
  ADD FOREIGN KEY (order_id) REFERENCES orders, ADD FOREIGN KEY (product_id) REFERENCES product;

SELECT * FROM customer ORDER BY 1;
SELECT * FROM orders ORDER BY 1;
SELECT * FROM product ORDER BY 1;
SELECT * FROM order_item ORDER BY 1,2;

-- Lossless join check: both counts must be 0
CREATE VIEW rebuilt AS SELECT o.order_id, o.order_date, c.customer_id, c.customer_name, c.customer_city,
  p.product_id, p.product_name, p.unit_price, i.quantity
  FROM order_item i JOIN orders o USING (order_id) JOIN customer c USING (customer_id)
  JOIN product p USING (product_id);
SELECT COUNT(*) AS missing_rows FROM (SELECT * FROM order_flat EXCEPT SELECT * FROM rebuilt) a;
SELECT COUNT(*) AS extra_rows FROM (SELECT * FROM rebuilt EXCEPT SELECT * FROM order_flat) b;
