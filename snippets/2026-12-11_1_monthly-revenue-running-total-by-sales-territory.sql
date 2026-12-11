-- Title: Monthly Revenue Running Total by Sales Territory
-- Business Question: Show cumulative revenue for each sales territory ordered by month, 
-- with a running total that resets per territory to track growth trends.
-- Technique: Window function SUM() OVER (PARTITION BY territory ORDER BY month) for running totals.

CREATE TABLE territory_sales (
  sale_id INTEGER PRIMARY KEY,
  territory TEXT NOT NULL,
  sale_month TEXT NOT NULL,
  revenue DECIMAL(10,2) NOT NULL
);

INSERT INTO territory_sales VALUES
(1, 'North', '2024-01', 15000.00),
(2, 'South', '2024-01', 12000.00),
(3, 'North', '2024-02', 18000.00),
(4, 'South', '2024-02', 14000.00),
(5, 'East', '2024-01', 11000.00),
(6, 'North', '2024-03', 22000.00),
(7, 'South', '2024-03', 16000.00),
(8, 'East', '2024-02', 13000.00),
(9, 'East', '2024-03', 15000.00),
(10, 'West', '2024-01', 10000.00),
(11, 'West', '2024-02', 12000.00),
(12, 'West', '2024-03', 14000.00);

WITH monthly_totals AS (
  SELECT
    territory,
    sale_month,
    SUM(revenue) AS monthly_revenue
  FROM territory_sales
  GROUP BY territory, sale_month
)
SELECT
  territory,
  sale_month,
  monthly_revenue,
  SUM(monthly_revenue) OVER (PARTITION BY territory ORDER BY sale_month) AS running_total_revenue
FROM monthly_totals
ORDER BY territory, sale_month;

-- Result (verified in SQLite):
-- territory | sale_month | monthly_revenue | running_total_revenue
-- East | 2024-01 | 11000 | 11000
-- East | 2024-02 | 13000 | 24000
-- East | 2024-03 | 15000 | 39000
-- North | 2024-01 | 15000 | 15000
-- North | 2024-02 | 18000 | 33000
-- North | 2024-03 | 22000 | 55000
-- South | 2024-01 | 12000 | 12000
-- South | 2024-02 | 14000 | 26000
-- South | 2024-03 | 16000 | 42000
-- West | 2024-01 | 10000 | 10000
-- West | 2024-02 | 12000 | 22000
-- West | 2024-03 | 14000 | 36000
