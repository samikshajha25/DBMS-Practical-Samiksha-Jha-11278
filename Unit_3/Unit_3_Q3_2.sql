-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 3
-- Question Number : 3.2
-- Practical Title : Retail Analytics: Joins, Subqueries and Aggregates
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q32 CASCADE;
CREATE SCHEMA q32;
SET search_path TO q32;

CREATE TABLE customer (customer_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, city VARCHAR(40));
CREATE TABLE product (product_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL,
  category VARCHAR(30) NOT NULL, price NUMERIC(10,2) CHECK (price > 0));
CREATE TABLE orders (order_id INT PRIMARY KEY, customer_id INT NOT NULL REFERENCES customer,
  order_date DATE NOT NULL);
CREATE TABLE order_item (order_id INT REFERENCES orders, product_id INT REFERENCES product,
  quantity INT CHECK (quantity > 0), unit_price NUMERIC(10,2) NOT NULL, PRIMARY KEY (order_id, product_id));

INSERT INTO customer VALUES (1,'Anita','Raipur'), (2,'Bharat','Bhilai'), (3,'Charu','Nagpur'), (4,'Deepak','Raipur');
INSERT INTO product VALUES (1,'Laptop','Electronics',55000), (2,'Mouse','Electronics',600),
 (3,'Chair','Furniture',3500), (4,'Desk','Furniture',7000), (5,'Notebook','Stationery',60),
 (6,'Printer','Electronics',9000);
INSERT INTO orders VALUES (101,1,'2026-09-05'), (102,2,'2026-09-18'), (103,1,'2026-10-02'),
 (104,3,'2026-10-20'), (105,2,'2026-11-11');
INSERT INTO order_item VALUES (101,1,1,55000), (101,2,2,600), (102,3,2,3500), (103,5,10,60),
 (104,4,1,7000), (104,3,1,3500), (105,2,1,600);

-- 1. Customer-wise order totals
SELECT c.customer_id, c.name, COALESCE(SUM(oi.quantity*oi.unit_price),0) AS total
FROM customer c LEFT JOIN orders o USING (customer_id) LEFT JOIN order_item oi USING (order_id)
GROUP BY c.customer_id ORDER BY total DESC;

-- 2. Products never ordered (correlated subquery)
SELECT p.product_id, p.name FROM product p
WHERE NOT EXISTS (SELECT 1 FROM order_item oi WHERE oi.product_id = p.product_id);

-- 3. Highest-value order (subquery)
SELECT order_id, SUM(quantity*unit_price) AS value FROM order_item GROUP BY order_id
HAVING SUM(quantity*unit_price) =
 (SELECT MAX(v) FROM (SELECT SUM(quantity*unit_price) AS v FROM order_item GROUP BY order_id) t);

-- 4. Monthly revenue
SELECT to_char(o.order_date,'YYYY-MM') AS month, SUM(oi.quantity*oi.unit_price) AS revenue
FROM orders o INNER JOIN order_item oi USING (order_id) GROUP BY month ORDER BY month;

-- 5. Category-wise sales above 1000
SELECT p.category, SUM(oi.quantity) AS units, SUM(oi.quantity*oi.unit_price) AS sales
FROM product p JOIN order_item oi USING (product_id)
GROUP BY p.category HAVING SUM(oi.quantity*oi.unit_price) > 1000 ORDER BY sales DESC;

-- 6. Customers spending above the average of ordering customers
SELECT c.name, SUM(oi.quantity*oi.unit_price) AS total
FROM customer c JOIN orders o USING (customer_id) JOIN order_item oi USING (order_id)
GROUP BY c.customer_id
HAVING SUM(oi.quantity*oi.unit_price) >
 (SELECT AVG(t) FROM (SELECT SUM(i.quantity*i.unit_price) AS t
   FROM orders x JOIN order_item i USING (order_id) GROUP BY x.customer_id) s);
