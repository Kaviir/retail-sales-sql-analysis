-- ============================================================
-- Retail Sales SQL Project - Database Schema (MySQL)
-- ============================================================

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id   VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    segment       VARCHAR(20) NOT NULL,   -- Consumer, Corporate, Home Office
    region        VARCHAR(20) NOT NULL,
    state         VARCHAR(50) NOT NULL,
    signup_date   DATE NOT NULL
);

CREATE TABLE products (
    product_id   VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category     VARCHAR(50) NOT NULL,
    unit_cost    DECIMAL(10,2) NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_line_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      VARCHAR(15) NOT NULL,
    order_date    DATE NOT NULL,
    ship_date     DATE NOT NULL,
    ship_mode     VARCHAR(20) NOT NULL,   -- Standard, Express, Same Day
    customer_id   VARCHAR(10) NOT NULL,
    product_id    VARCHAR(10) NOT NULL,
    quantity      INT NOT NULL,
    discount      DECIMAL(4,2) NOT NULL,
    sales         DECIMAL(12,2) NOT NULL, -- net sales after discount
    profit        DECIMAL(12,2) NOT NULL,
    returned      VARCHAR(3) NOT NULL,    -- Yes/No
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_product ON orders(product_id);
CREATE INDEX idx_orders_date ON orders(order_date);
