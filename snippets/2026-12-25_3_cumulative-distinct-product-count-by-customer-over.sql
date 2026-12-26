-- Title: Cumulative Distinct Product Count by Customer Over Time

-- Business Question: Track how many unique products each customer has purchased 
-- as of each transaction date, ordered chronologically. This helps identify 
-- customer expansion and product discovery patterns.

-- Technique: Window function with cumulative distinct count using 
-- SUM(CASE...) and ROW_NUMBER to handle duplicates within the partition.

CREATE TABLE transactions (
  transaction_id INTEGER PRIMARY KEY,
  customer_id INTEGER,
  product_id INTEGER,
  transaction_date DATE,
  amount DECIMAL(10, 2)
);

INSERT INTO transactions VALUES
(1, 101, 'P001', '2024-01-05', 29.99),
(2, 101, 'P002', '2024-01-15', 49.99),
(3, 102, 'P001', '2024-01-10', 29.99),
(4, 101, 'P001', '2024-01-20', 29.99),
(5, 102, 'P003', '2024-01-25', 59.99),
(6, 103, 'P002', '2024-02-01', 49.99),
(7, 101, 'P003', '2024-02-05', 59.99),
(8, 102, 'P002', '2024-02-10', 49.99),
(9, 103, 'P001', '2024-02-15', 29.99),
(10, 101, 'P004', '2024-02-20', 39.99),
(11, 102, 'P004', '2024-02-25', 39.99),
(12, 103, 'P003', '2024-03-01', 59.99);

WITH ranked_transactions AS (
  SELECT
    customer_id,
    product_id,
    transaction_date,
    ROW_NUMBER() OVER (PARTITION BY customer_id, product_id ORDER BY transaction_date) as product_occurrence
  FROM transactions
),
cumulative_distinct AS (
  SELECT
    customer_id,
    transaction_date,
    SUM(CASE WHEN product_occurrence = 1 THEN 1 ELSE 0 END) 
      OVER (PARTITION BY customer_id ORDER BY transaction_date) as cumulative_distinct_products
  FROM ranked_transactions
)
SELECT
  customer_id,
  transaction_date,
  cumulative_distinct_products
FROM cumulative_distinct
ORDER BY customer_id, transaction_date;

-- Result (verified in SQLite):
-- customer_id | transaction_date | cumulative_distinct_products
-- 101 | 2024-01-05 | 1
-- 101 | 2024-01-15 | 2
-- 101 | 2024-01-20 | 2
-- 101 | 2024-02-05 | 3
-- 101 | 2024-02-20 | 4
-- 102 | 2024-01-10 | 1
-- 102 | 2024-01-25 | 2
-- 102 | 2024-02-10 | 3
-- 102 | 2024-02-25 | 4
-- 103 | 2024-02-01 | 1
-- 103 | 2024-02-15 | 2
-- 103 | 2024-03-01 | 3
