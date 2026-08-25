# Retail Sales SQL Analysis 🛒📊

## Overview
End-to-end SQL project analyzing 2 years (2022–2023) of retail sales data across customers, products, and orders. The goal was to answer real business questions using SQL — from basic aggregation to window functions and CTEs — and turn raw transactional data into actionable insights.

## Dataset
Retail dataset (mirrors a real e-commerce/superstore dataset) with 3 relational tables:

| Table | Rows | Description |
|---|---|---|
| `customers` | 220 | Customer ID, name, segment, region, state, signup date |
| `products` | 25 | Product ID, name, category, unit cost, unit price |
| `orders` | 2,841 | Order line items — order/ship dates, ship mode, quantity, discount, sales, profit, returns |

## Tools Used
- MySQL
- Joins, Subqueries, CTEs, Window Functions (`RANK`, running totals)

## Entity Relationship
```
customers (1) ───< orders (many) >─── (1) products
```

## Business Questions & Key Insights

**1. Overall performance**
Total sales: ₹5.68 Cr across 1,500 orders, with an overall profit margin of **33.7%**.

**2. Top-selling products**
LED Lamp, Water Bottle, and Laptop Stand are the top 3 products by revenue — Home & Kitchen leads both in average unit price (₹8,079, highest of all categories) and unit volume, making it the strongest-performing category overall.

**3. Regional performance**
Central region leads in total sales (₹1.19 Cr), but East region has the **highest profit margin (34.09%)** — regional discounting strategy affects profitability more than raw sales volume.

**4. Customer loyalty**
**99.55% of customers are repeat customers** (ordered more than once) — strong retention signal, useful for cohort-style analysis.

**5. Most profitable segment**
The **Home Office segment** has the highest average profit per order line (₹7,047), even though the Consumer segment drives the most total revenue — a classic volume vs. margin trade-off.

**6. Returns**
Return rates are consistent across categories (3.5%–4.2%), with **Home & Kitchen having the highest return rate (4.15%)**.

**7. Shipping**
Standard shipping is used in 61.7% of orders with an average delivery time of 5.5 days, vs. 2.5 days for Express — a lever for future delivery-speed vs. cost analysis.

**8. Seasonality**
Best-selling month differs by year (Oct 2022 vs. Dec 2023) — shifting seasonal demand rather than a fixed peak month.

## Files in This Repo
- `schema_mysql.sql` — table definitions (DDL)
- `data_mysql.sql` — INSERT statements to load all data
- `queries.sql` — 15 business questions with full SQL solutions
- `customers.csv`, `products.csv`, `orders.csv` — raw data (for reference / alternate import)
- `README.md` — this file

## How to Run
1. Open MySQL Workbench (or any MySQL client) and connect to your server
2. Run `schema_mysql.sql` to create the database tables
3. Run `data_mysql.sql` to load all the data
4. Run any query from `queries.sql` against the database

## Sample Query
```sql
-- Rank products within each category by total sales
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
```

## Skills Demonstrated
Joins · Aggregate Functions · GROUP BY / HAVING · Subqueries · CTEs · Window Functions (RANK, running totals) · Date Functions · Data Cleaning · Business Problem Solving
