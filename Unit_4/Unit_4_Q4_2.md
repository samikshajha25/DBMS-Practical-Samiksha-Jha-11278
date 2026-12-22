# Q4.2 Normalization: 1NF to BCNF

## Anomalies
- **Insertion:** a new product cannot be added until someone orders it.
- **Deletion:** deleting order 3 loses all information about the Lamp.
- **Update:** changing Anita's city means editing several rows.

## Functional dependencies
- Order_ID -> Order_Date, Customer_ID
- Customer_ID -> Customer_Name, Customer_City
- Product_ID -> Product_Name, Unit_Price (assumes a fixed price per product)
- Order_ID, Product_ID -> Quantity

Candidate key: (Order_ID, Product_ID)

## Steps
1. **1NF:** atomic values, one product per row.
2. **2NF:** split into Order(order_id PK, order_date, customer_id, customer_name, customer_city), Product(product_id PK, product_name, unit_price), Order_Item(order_id, product_id, quantity).
3. **3NF:** split Order into Customer(customer_id PK, name, city) and Orders(order_id PK, order_date, customer_id FK).
4. **BCNF:** every determinant is a key in its table, so no further split is needed.

**Lossless join:** each split shares a key of one side; the SQL check gives 0 missing and 0 extra rows.

**Dependency preservation:** every dependency sits inside one table.
