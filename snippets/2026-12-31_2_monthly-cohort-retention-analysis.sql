-- Title: Monthly Cohort Retention Analysis

-- Business Question: Track what percentage of customers from each signup month
-- remain active (made a purchase) in subsequent months. This reveals retention trends.
-- Technique: Cohort analysis using window functions and conditional aggregation
-- to calculate the percentage of cohort members retained month-over-month.

CREATE TABLE customers (
  customer_id INTEGER PRIMARY KEY,
  signup_date DATE
);

CREATE TABLE purchases (
  purchase_id INTEGER PRIMARY KEY,
  customer_id INTEGER,
  purchase_date DATE,
  amount DECIMAL(10,2)
);

INSERT INTO customers VALUES
(1, '2024-01-15'),
(2, '2024-01-20'),
(3, '2024-01-25'),
(4, '2024-02-05'),
(5, '2024-02-10'),
(6, '2024-02-15'),
(7, '2024-03-01'),
(8, '2024-03-05'),
(9, '2024-01-10'),
(10, '2024-02-01');

INSERT INTO purchases VALUES
(1, 1, '2024-01-20', 50.00),
(2, 1, '2024-02-15', 75.00),
(3, 1, '2024-03-10', 100.00),
(4, 2, '2024-01-25', 60.00),
(5, 2, '2024-02-20', 80.00),
(6, 3, '2024-01-28', 45.00),
(7, 4, '2024-02-10', 90.00),
(8, 5, '2024-02-15', 55.00),
(9, 5, '2024-03-05', 65.00),
(10, 6, '2024-03-20', 70.00),
(11, 7, '2024-03-05', 85.00),
(12, 10, '2024-02-10', 40.00);

WITH cohorts AS (
  SELECT
    customer_id,
    DATE(signup_date, 'start of month') AS cohort_month
  FROM customers
),
purchase_months AS (
  SELECT
    c.customer_id,
    c.cohort_month,
    DATE(p.purchase_date, 'start of month') AS purchase_month,
    (CAST((julianday(DATE(p.purchase_date, 'start of month')) - julianday(c.cohort_month)) / 30 AS INTEGER)) AS months_since_signup
  FROM cohorts c
  LEFT JOIN purchases p ON c.customer_id = p.customer_id
),
cohort_summary AS (
  SELECT
    cohort_month,
    months_since_signup,
    COUNT(DISTINCT customer_id) AS retained_customers
  FROM purchase_months
  WHERE purchase_month IS NOT NULL
  GROUP BY cohort_month, months_since_signup
),
cohort_sizes AS (
  SELECT
    cohort_month,
    COUNT(DISTINCT customer_id) AS cohort_size
  FROM cohorts
  GROUP BY cohort_month
)
SELECT
  cs.cohort_month,
  csz.cohort_size,
  cs.months_since_signup,
  cs.retained_customers,
  ROUND(100.0 * cs.retained_customers / csz.cohort_size, 1) AS retention_pct
FROM cohort_summary cs
JOIN cohort_sizes csz ON cs.cohort_month = csz.cohort_month
ORDER BY cs.cohort_month, cs.months_since_signup;

-- Result (verified in SQLite):
-- cohort_month | cohort_size | months_since_signup | retained_customers | retention_pct
-- 2024-01-01 | 4 | 0 | 3 | 75.0
-- 2024-01-01 | 4 | 1 | 2 | 50.0
-- 2024-01-01 | 4 | 2 | 1 | 25.0
-- 2024-02-01 | 4 | 0 | 4 | 100.0
-- 2024-03-01 | 2 | 0 | 1 | 50.0
