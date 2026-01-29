CREATE DATABASE retail_sales_db;
USE retail_sales_db;

CREATE TABLE retail_saless (
    transaction_id INT PRIMARY KEY,
    date DATE,
    customer_id VARCHAR(20),
    gender VARCHAR(10),
    age INT,
    product_category VARCHAR(50),
    quantity INT,
    price_per_unit DECIMAL(10,2),
    total_amount DECIMAL(10,2)
);

SELECT COUNT(*) FROM retail_saless;
SELECT * FROM retail_saless LIMIT 10;




CREATE TABLE dim_customer (
    customer_id VARCHAR(20) PRIMARY KEY,
    gender VARCHAR(10),
    age INT
);

INSERT INTO dim_customer (customer_id, gender, age)
SELECT DISTINCT customer_id, gender, age
FROM retail_saless;



CREATE TABLE dim_product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_category VARCHAR(50)
);

INSERT INTO dim_product (product_category)
SELECT DISTINCT product_category
FROM retail_saless;



CREATE TABLE dim_date (
    date_id INT AUTO_INCREMENT PRIMARY KEY,
    full_date DATE,
    year INT,
    month INT,
    day INT
);

INSERT INTO dim_date (full_date, year, month, day)
SELECT DISTINCT date,
       YEAR(date),
       MONTH(date),
       DAY(date)
FROM retail_saless;



CREATE TABLE fact_sales (
    transaction_id INT PRIMARY KEY,
    customer_id VARCHAR(20),
    product_id INT,
    date_id INT,
    quantity INT,
    price_per_unit DECIMAL(10,2),
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id),
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id),
    FOREIGN KEY (date_id) REFERENCES dim_date(date_id)
);





INSERT INTO fact_sales (transaction_id, customer_id, product_id, date_id, quantity, price_per_unit, total_amount)
SELECT r.transaction_id,
       r.customer_id,
       p.product_id,
       d.date_id,
       r.quantity,
       r.price_per_unit,
       r.total_amount
FROM retail_saless r
JOIN dim_product p ON r.product_category = p.product_category
JOIN dim_date d ON r.date = d.full_date;




CREATE INDEX idx_customer ON fact_sales(customer_id);
CREATE INDEX idx_product ON fact_sales(product_id);
CREATE INDEX idx_date ON fact_sales(date_id);



SELECT COUNT(*) FROM retail_saless;
SELECT COUNT(*) FROM fact_sales;



SELECT COUNT(*) 
FROM fact_sales f
LEFT JOIN dim_customer c ON f.customer_id = c.customer_id
WHERE c.customer_id IS NULL;



SELECT p.product_category, SUM(f.total_amount) AS total_sales
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_category;




SELECT d.year, d.month, SUM(f.total_amount) AS monthly_sales
FROM fact_sales f
JOIN dim_date d ON f.date_id = d.date_id
GROUP BY d.year, d.month
ORDER BY d.year, d.month;




SELECT c.gender, AVG(c.age) AS avg_age, SUM(f.total_amount) AS total_spent
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.gender;


