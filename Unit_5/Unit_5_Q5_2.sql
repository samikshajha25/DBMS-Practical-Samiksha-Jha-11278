-- ============================================================
-- Name            : YOUR_NAME
-- Roll Number     : YOUR_ROLL_NO
-- Unit Number     : 5
-- Question Number : 5.2
-- Practical Title : Automated Audit Trail Using Triggers
-- Run with        : psql -d dbms_practical -a -f <this file>
-- ============================================================

DROP SCHEMA IF EXISTS q52 CASCADE;
CREATE SCHEMA q52;
SET search_path TO q52;

CREATE TABLE product (product_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL,
  price NUMERIC(10,2) NOT NULL CHECK (price > 0), stock INT NOT NULL CHECK (stock >= 0));
CREATE TABLE product_audit (audit_id SERIAL PRIMARY KEY, product_id INT NOT NULL, operation VARCHAR(10) NOT NULL,
  old_price NUMERIC(10,2), new_price NUMERIC(10,2), old_stock INT, new_stock INT,
  changed_at TIMESTAMPTZ NOT NULL DEFAULT now(), changed_by TEXT NOT NULL);

-- SECURITY DEFINER lets the trigger write the audit table although users cannot.
-- current_setting('role') records the acting role, not the function owner.
CREATE FUNCTION audit_product() RETURNS TRIGGER LANGUAGE plpgsql
SECURITY DEFINER SET search_path = q52, pg_temp AS $$
DECLARE v_user TEXT := COALESCE(NULLIF(current_setting('role'),'none'), session_user);
BEGIN
  IF TG_OP = 'DELETE' THEN
    INSERT INTO product_audit (product_id,operation,old_price,old_stock,changed_by)
    VALUES (OLD.product_id,TG_OP,OLD.price,OLD.stock,v_user);
    RETURN OLD;
  END IF;
  INSERT INTO product_audit (product_id,operation,old_price,new_price,old_stock,new_stock,changed_by)
  VALUES (OLD.product_id,TG_OP,OLD.price,NEW.price,OLD.stock,NEW.stock,v_user);
  RETURN NEW;
END $$;

CREATE TRIGGER trg_audit_update AFTER UPDATE OF price, stock ON product FOR EACH ROW
WHEN (OLD.price IS DISTINCT FROM NEW.price OR OLD.stock IS DISTINCT FROM NEW.stock)
EXECUTE FUNCTION audit_product();
CREATE TRIGGER trg_audit_delete AFTER DELETE ON product FOR EACH ROW EXECUTE FUNCTION audit_product();

INSERT INTO product VALUES (1,'Keyboard',900,40), (2,'Monitor',8500,15), (3,'Webcam',1500,25);

-- Roles (run as a superuser such as postgres)
DROP ROLE IF EXISTS app_admin;
DROP ROLE IF EXISTS inventory_manager;
DROP ROLE IF EXISTS readonly_auditor;
CREATE ROLE app_admin NOLOGIN;
CREATE ROLE inventory_manager NOLOGIN;
CREATE ROLE readonly_auditor NOLOGIN;
GRANT USAGE ON SCHEMA q52 TO app_admin, inventory_manager, readonly_auditor;
GRANT SELECT, INSERT, UPDATE, DELETE ON product TO app_admin;
GRANT SELECT ON product_audit TO app_admin;
GRANT SELECT, UPDATE (price, stock) ON product TO inventory_manager;
GRANT SELECT ON product, product_audit TO readonly_auditor;

SET ROLE inventory_manager;
UPDATE product SET stock = 35 WHERE product_id = 1;    -- permitted
UPDATE product SET price = 8200 WHERE product_id = 2;  -- permitted
DELETE FROM product WHERE product_id = 3;              -- DENIED
RESET ROLE;
SET ROLE readonly_auditor;
SELECT * FROM product ORDER BY product_id;             -- permitted
UPDATE product SET stock = 0 WHERE product_id = 1;     -- DENIED
RESET ROLE;
SET ROLE app_admin;
DELETE FROM product WHERE product_id = 3;              -- permitted
DELETE FROM product_audit;                             -- DENIED
RESET ROLE;
SELECT * FROM product_audit ORDER BY audit_id;
