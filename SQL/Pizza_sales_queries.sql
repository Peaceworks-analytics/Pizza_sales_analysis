-- PIZZA SALES ANALYSI

-- DROP SCHEMA IF EXISTS pizza_sales_db;

create schema pizza_sales_db;
use pizza_sales_db;

CREATE TABLE pizza_sales (
    order_date      VARCHAR(50),
    month_name      VARCHAR(20),
    day_name        VARCHAR(20),
    order_time      VARCHAR(50),
    hour            TINYINT,
    order_id        INT,
    pizza_id        VARCHAR(50),
    pizza_type_id   VARCHAR(50),
    pizza_name      VARCHAR(100),
    size            VARCHAR(10),
    category        VARCHAR(30),
    quantity        INT,
    price           DECIMAL(10,2),
    revenue         DECIMAL(10,2),
    size_rank       TINYINT,
    ingredients     TEXT
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Pizza Sales Analysis.csv'
INTO TABLE pizza_sales
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select * from pizza_sales;
select count(*) from pizza_sales;

SELECT
    order_date,
    order_time
FROM pizza_sales
LIMIT 10;

UPDATE pizza_sales
SET order_date = STR_TO_DATE(order_date, '%c/%e/%Y');

-- Disable safe update mode for the current session
SET SQL_SAFE_UPDATES = 0;

UPDATE pizza_sales
SET order_time = STR_TO_DATE(order_time, '%r');

SET SQL_SAFE_UPDATES = 1;

ALTER TABLE pizza_sales
MODIFY COLUMN order_date DATE;

ALTER TABLE pizza_sales
MODIFY COLUMN order_time TIME;

SELECT *
FROM pizza_sales
LIMIT 10;

-- Count the total number of records in the dataset.
SELECT COUNT(*) AS total_records
FROM pizza_sales;

-- Identify the earliest and latest order dates
-- to determine the analysis period.
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM pizza_sales;

-- Retrieve all unique pizza categories sold.
SELECT DISTINCT category
FROM pizza_sales
ORDER BY category;

-- Retrieve all unique pizza sizes.
SELECT DISTINCT
    size,
    size_rank
FROM pizza_sales
ORDER BY size_rank;

-- Count the number of distinct pizzas available in the menu.
SELECT COUNT(DISTINCT pizza_name) AS total_pizza_types
FROM pizza_sales;

-- Count the number of unique orders received.
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales;

-- Identify null values in key columns that may affect the analysis.
SELECT
    SUM(order_date IS NULL) AS missing_order_date,
    SUM(order_time IS NULL) AS missing_order_time,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(pizza_name IS NULL) AS missing_pizza_name,
    SUM(quantity IS NULL) AS missing_quantity,
    SUM(revenue IS NULL) AS missing_revenue
FROM pizza_sales;

-- Identify duplicate rows based on all columns.
SELECT
    order_id,
    pizza_id,
    COUNT(*) AS duplicate_count
FROM pizza_sales
GROUP BY
    order_id,
    pizza_id
HAVING COUNT(*) > 1;

-- TOTAL REVENUE
-- Calculate the total revenue earned during the analysis period.
SELECT
    ROUND(SUM(revenue), 2) AS total_revenue
FROM pizza_sales;

-- TOTAL ORDERS
-- Count the total number of unique customer orders.
SELECT
    COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales;

-- TOTAL PIZZAS SOLD
-- Calculate the total quantity of pizzas sold.
SELECT
    SUM(quantity) AS total_pizzas_sold
FROM pizza_sales;

-- AVERAGE ORDER VALUE
-- Calculate the average revenue generated from each customer order.
SELECT
    ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM pizza_sales;

-- AVERAGE PIZZA PER ORDER
-- Measure the average order size.
SELECT
    ROUND(SUM(quantity) / COUNT(DISTINCT order_id), 2) AS average_pizzas_per_order
FROM pizza_sales;

-- AVERAGE SELLING PRICE
-- Calculate the average unit selling price across all pizzas sold.
SELECT
    ROUND(AVG(price), 2) AS average_selling_price
FROM pizza_sales;

-- DAILY ORDER TREND
-- Analyze daily order volume to identify the busiest and least busy days of the week.
SELECT
    day_name,
    COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales
GROUP BY day_name
ORDER BY FIELD(
    day_name,
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
);

-- MONTHLY ORDER TREND
-- Analyze monthly order volume to identify seasonal
-- trends in customer demand.
SELECT
    month_name,
    COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales
GROUP BY month_name
ORDER BY STR_TO_DATE(month_name, '%M');

-- HOURLY ORDER TREND
-- Identify peak ordering hours to support staffing and operational planning.
SELECT
    hour,
    COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales
GROUP BY hour
ORDER BY hour;

-- MONTHLY REVENUE TREND
-- Compare monthly revenue to identify periods of high and low business performance.
SELECT
    month_name,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM pizza_sales
GROUP BY month_name
ORDER BY STR_TO_DATE(month_name, '%M');

-- DAILY REVENUE TREND
-- Compare revenue across days to identify the most profitable trading days.
SELECT
    day_name,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM pizza_sales
GROUP BY day_name
ORDER BY FIELD(
    day_name,
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
);

-- HOURLY REVENUE TREND
-- Analyze revenue by hour to identify the most profitable periods of the day.
SELECT
    hour,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM pizza_sales
GROUP BY hour
ORDER BY hour;

-- Top 10 Best-Selling Pizzas (by Quantity Sold)
-- Identify the most popular pizzas to support inventory planning and promotional strategies.
SELECT
    pizza_name,
    SUM(quantity) AS total_quantity_sold
FROM pizza_sales
GROUP BY pizza_name
ORDER BY total_quantity_sold DESC
LIMIT 10;

-- Top 10 Revenue-Generating Pizzas
-- Identify the products contributing the most revenue to the business.
SELECT
    pizza_name,
    ROUND(SUM(revenue),2) AS total_revenue
FROM pizza_sales
GROUP BY pizza_name
ORDER BY total_revenue DESC
LIMIT 10;

-- Revenue by Pizza Category
-- Compare revenue across pizza categories to identify the strongest performing category.
SELECT
    category,
    ROUND(SUM(revenue),2) AS total_revenue
FROM pizza_sales
GROUP BY category
ORDER BY total_revenue DESC;

-- Revenue by Pizza Size
-- Compare revenue contribution across pizza sizes.
SELECT
    size,
    ROUND(SUM(revenue),2) AS total_revenue
FROM pizza_sales
GROUP BY size, size_rank
ORDER BY size_rank;

-- Revenue Contribution by Category (%)
-- Measure the revenue contribution of each category to identify the most valuable product segment.
SELECT
    category,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(
        (SUM(revenue) / (SELECT SUM(revenue) FROM pizza_sales)) * 100,
        2
    ) AS revenue_percentage
FROM pizza_sales
GROUP BY category
ORDER BY total_revenue DESC;

-- Rank Pizzas by Revenue
-- Rank pizzas by revenue using a window function to identify the highest-performing products.
SELECT
    pizza_name,
    ROUND(SUM(revenue), 2) AS total_revenue,
    DENSE_RANK() OVER (
        ORDER BY SUM(revenue) DESC
    ) AS revenue_rank
FROM pizza_sales
GROUP BY pizza_name;

-- Running Monthly Revenue
-- Calculate the monthly revenue and running total to visualize cumulative business performance.
WITH monthly_revenue AS (
    SELECT
        MONTH(order_date) AS month_number,
        MONTHNAME(order_date) AS month_name,
        ROUND(SUM(revenue), 2) AS monthly_revenue
    FROM pizza_sales
    GROUP BY
        MONTH(order_date),
        MONTHNAME(order_date)
)
SELECT
    month_name,
    monthly_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (
            ORDER BY month_number
        ),
        2
    ) AS cumulative_revenue
FROM monthly_revenue
ORDER BY month_number;

-- Peak Sales Hour
-- Identify the busiest sales hour to support staffing and operational planning.
WITH hourly_orders AS (
    SELECT
        hour,
        COUNT(DISTINCT order_id) AS total_orders
    FROM pizza_sales
    GROUP BY hour
)
SELECT
    hour,
    total_orders
FROM (
    SELECT
        hour,
        total_orders,
        DENSE_RANK() OVER (
            ORDER BY total_orders DESC
        ) AS order_rank
    FROM hourly_orders
) ranked_hours
WHERE order_rank = 1;