-- ============================================================
-- Retail Sales SQL Project - Business Analysis Queries (MySQL)
-- Run schema_mysql.sql then data_mysql.sql first
-- Tables: customers, products, orders
-- ============================================================


-- Q1. What are the total sales, profit, and number of orders overall?
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2)     AS total_sales,
    ROUND(SUM(profit), 2)    AS total_profit,
    ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin_pct
FROM orders;


-- Q2. Which 5 products generate the highest total sales?
SELECT
    p.product_name,
    p.category,
    ROUND(SUM(o.sales), 2) AS total_sales,
    SUM(o.quantity)        AS units_sold
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY total_sales DESC
LIMIT 5;


-- Q3. What is the month-wise revenue trend for each year?
SELECT
    YEAR(order_date)  AS year,
    MONTH(order_date) AS month,
    ROUND(SUM(sales), 2) AS monthly_sales
FROM orders
GROUP BY year, month
ORDER BY year, month;


-- Q4. Which region has the highest total sales and profit margin?
SELECT
    c.region,
    ROUND(SUM(o.sales), 2)  AS total_sales,
    ROUND(SUM(o.profit), 2) AS total_profit,
    ROUND(SUM(o.profit) * 100.0 / SUM(o.sales), 2) AS profit_margin_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.region
ORDER BY total_sales DESC;


-- Q5. Who are the top 10 customers by lifetime sales value?
SELECT
    c.customer_name,
    c.segment,
    c.region,
    ROUND(SUM(o.sales), 2) AS lifetime_sales,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment, c.region
ORDER BY lifetime_sales DESC
LIMIT 10;


-- Q6. What percentage of customers are "repeat customers" (more than 1 order)?
WITH customer_orders AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS order_count
    FROM orders
    GROUP BY customer_id
)
SELECT
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    SUM(CASE WHEN order_count = 1 THEN 1 ELSE 0 END) AS one_time_customers,
    ROUND(SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS repeat_customer_pct
FROM customer_orders;


-- Q7. Rank products within each category by total sales (window function)
SELECT
    category,
    product_name,
    total_sales,
    RANK() OVER (PARTITION BY category ORDER BY total_sales DESC) AS rank_in_category
FROM (
    SELECT p.category, p.product_name, ROUND(SUM(o.sales), 2) AS total_sales
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    GROUP BY p.category, p.product_name
) AS category_sales
ORDER BY category, rank_in_category;


-- Q8. What is the running total of monthly sales over time? (window function)
WITH monthly AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS year_month,
        ROUND(SUM(sales), 2) AS monthly_sales
    FROM orders
    GROUP BY year_month
)
SELECT
    year_month,
    monthly_sales,
    ROUND(SUM(monthly_sales) OVER (ORDER BY year_month), 2) AS running_total_sales
FROM monthly
ORDER BY year_month;


-- Q9. Which customer segment is the most profitable?
SELECT
    c.segment,
    ROUND(SUM(o.sales), 2)  AS total_sales,
    ROUND(SUM(o.profit), 2) AS total_profit,
    ROUND(AVG(o.profit), 2) AS avg_profit_per_order_line
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_profit DESC;


-- Q10. What is the return rate by product category?
SELECT
    p.category,
    COUNT(*) AS total_line_items,
    SUM(CASE WHEN o.returned = 'Yes' THEN 1 ELSE 0 END) AS returned_items,
    ROUND(SUM(CASE WHEN o.returned = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS return_rate_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY return_rate_pct DESC;


-- Q11. Which ship mode is used most, and what's its average delivery time?
SELECT
    ship_mode,
    COUNT(*) AS total_shipments,
    ROUND(AVG(DATEDIFF(ship_date, order_date)), 1) AS avg_delivery_days
FROM orders
GROUP BY ship_mode
ORDER BY total_shipments DESC;


-- Q12. Find customers whose total spend is above the overall average customer spend (subquery)
SELECT
    c.customer_name,
    c.segment,
    ROUND(SUM(o.sales), 2) AS total_spend
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
HAVING total_spend > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(sales) AS customer_total
        FROM orders
        GROUP BY customer_id
    ) AS customer_totals
)
ORDER BY total_spend DESC;


-- Q13. What is the average discount given per category, and how does it affect profit margin?
SELECT
    p.category,
    ROUND(AVG(o.discount) * 100, 2) AS avg_discount_pct,
    ROUND(SUM(o.profit) * 100.0 / SUM(o.sales), 2) AS profit_margin_pct
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY avg_discount_pct DESC;


-- Q14. Identify the single best-selling month of each year (CTE + window function)
WITH monthly_sales AS (
    SELECT
        YEAR(order_date)  AS year,
        MONTH(order_date) AS month,
        ROUND(SUM(sales), 2) AS total_sales,
        RANK() OVER (PARTITION BY YEAR(order_date) ORDER BY SUM(sales) DESC) AS rnk
    FROM orders
    GROUP BY year, month
)
SELECT year, month, total_sales
FROM monthly_sales
WHERE rnk = 1;


-- Q15. New vs returning customer sales contribution by year
WITH first_order AS (
    SELECT customer_id, MIN(YEAR(order_date)) AS first_year
    FROM orders
    GROUP BY customer_id
)
SELECT
    YEAR(o.order_date) AS order_year,
    CASE WHEN YEAR(o.order_date) = f.first_year THEN 'New Customer' ELSE 'Returning Customer' END AS customer_type,
    ROUND(SUM(o.sales), 2) AS total_sales
FROM orders o
JOIN first_order f ON o.customer_id = f.customer_id
GROUP BY order_year, customer_type
ORDER BY order_year, customer_type;
