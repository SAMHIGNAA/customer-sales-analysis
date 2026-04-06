-- ============================================================
--  Customer Sales Analysis — Database Setup
--  Author : T V L N Samhigna
--  Tool   : MySQL
-- ============================================================

CREATE DATABASE IF NOT EXISTS sales_analysis;
USE sales_analysis;

-- ── Drop tables if they exist ──────────────────────────────
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- ── Create customers table ─────────────────────────────────
CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50),
    segment       VARCHAR(20),   -- Premium / Regular / Budget
    region        VARCHAR(20),
    city          VARCHAR(50),
    join_date     DATE
);

-- ── Create products table ──────────────────────────────────
CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(100),
    category      VARCHAR(50),
    unit_price    DECIMAL(10,2)
);

-- ── Create orders table ────────────────────────────────────
CREATE TABLE orders (
    order_id      INT PRIMARY KEY,
    customer_id   INT,
    product_id    INT,
    quantity      INT,
    amount        DECIMAL(10,2),
    order_date    DATE,
    status        VARCHAR(20),   -- Completed / Returned / Pending
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id)  REFERENCES products(product_id)
);

-- ── Load data from CSV files ───────────────────────────────
-- NOTE: Update the file path below to match your system path
-- Example Windows : C:/Users/SAMHIGNA/Desktop/customer-sales-sql/data/

LOAD DATA INFILE 'C:/Users/SAMHIGNA/Desktop/customer-sales-sql/data/customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/Users/SAMHIGNA/Desktop/customer-sales-sql/data/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/Users/SAMHIGNA/Desktop/customer-sales-sql/data/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- ── Verify loaded data ─────────────────────────────────────
SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'products',  COUNT(*) FROM products
UNION ALL
SELECT 'orders',    COUNT(*) FROM orders;
