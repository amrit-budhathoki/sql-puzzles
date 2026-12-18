-- Title: First and Last Purchase Per Customer

-- Business Question:
-- For each customer, identify their first and last purchase dates along with order amounts.
-- This helps identify customer lifetime patterns and recency.

-- Technique Used:
-- Window functions (FIRST_VALUE, LAST_VALUE) with ROWS clause to find first and last
-- purchases while preserving all order details per customer.

CREATE TABLE customers (
  customer_id INTEGER PRIMARY KEY,
  customer_name TEXT NOT NULL
);

CREATE TABLE orders (
  order_id INTEGER PRIMARY KEY,
  customer_id INTEGER NOT NULL,
  order_date DATE NOT NULL,
  order_amount DECIMAL(10, 2) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO customers VALUES
  (1, 'Alice Johnson'),
  (2, 'Bob Smith'),
  (3, 'Carol White'),
  (4, 'David Brown');

INSERT INTO orders VALUES
  (101, 1, '2023-01-15', 150.00),
  (102, 1, '2023-03-20', 200.00),
  (103, 1, '2023-11-10', 175.50),
  (104, 2, '2023-02-01', 300.00),
  (105, 2, '2023-09-15', 250.00),
  (106, 3, '2023-04-10', 125.00),
  (107, 3, '2023-05-22', 180.00),
  (108, 3, '2023-10-30', 220.00),
  (109, 4, '2023-06-05', 450.00),
  (110, 4, '2023-12-20', 320.00),
  (111, 2, '2023-11-01', 290.00);

WITH ranked_orders AS (
  SELECT
    customer_id,
    order_id,
    order_date,
    order_amount,
    FIRST_VALUE(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) as first_purchase_date,
    LAST_VALUE(order_date) OVER (PARTITION BY customer_id ORDER BY order_date ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) as last_purchase_date,
    FIRST_VALUE(order_amount) OVER (PARTITION BY customer_id ORDER BY order_date) as first_purchase_amount,
    LAST_VALUE(order_amount) OVER (PARTITION BY customer_id ORDER BY order_date ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) as last_purchase_amount
  FROM orders
)
SELECT
  c.customer_id,
  c.customer_name,
  ro.first_purchase_date,
  ro.first_purchase_amount,
  ro.last_purchase_date,
  ro.last_purchase_amount,
  CAST((julianday(ro.last_purchase_date) - julianday(ro.first_purchase_date)) AS INTEGER) as days_between
FROM ranked_orders ro
JOIN customers c ON ro.customer_id = c.customer_id
WHERE ro.order_date = ro.first_purchase_date OR ro.order_date = ro.last_purchase_date
ORDER BY c.customer_id, ro.order_date;

-- Result (verified in SQLite):
-- customer_id | customer_name | first_purchase_date | first_purchase_amount | last_purchase_date | last_purchase_amount | days_between
-- 1 | Alice Johnson | 2023-01-15 | 150 | 2023-11-10 | 175.5 | 299
-- 1 | Alice Johnson | 2023-01-15 | 150 | 2023-11-10 | 175.5 | 299
-- 2 | Bob Smith | 2023-02-01 | 300 | 2023-11-01 | 290 | 273
-- 2 | Bob Smith | 2023-02-01 | 300 | 2023-11-01 | 290 | 273
-- 3 | Carol White | 2023-04-10 | 125 | 2023-10-30 | 220 | 203
-- 3 | Carol White | 2023-04-10 | 125 | 2023-10-30 | 220 | 203
-- 4 | David Brown | 2023-06-05 | 450 | 2023-12-20 | 320 | 198
-- 4 | David Brown | 2023-06-05 | 450 | 2023-12-20 | 320 | 198
