-- 1. Create database and raw table
CREATE DATABASE IF NOT EXISTS sales_analysis;
USE sales_analysis;

DROP TABLE IF EXISTS sales_raw;
CREATE TABLE sales_raw (
    order_id INT,
    order_date VARCHAR(20),
    customer_name VARCHAR(100),
    city VARCHAR(50),
    product_name VARCHAR(100),
    category VARCHAR(50),
    quantity INT NULL,
    unit_price DECIMAL(10,2),
    discount_pct DECIMAL(4,2),
    payment_method VARCHAR(30)
);

-- Import sales_data_raw.csv into sales_raw using MySQL Workbench:
-- Schema > Table Data Import Wizard > select CSV > choose sales_raw.
