-- Title: Sales Performance by Quarter and Region

-- Business Question: Create a summary showing total sales amount for each region
-- broken down by quarter (Q1, Q2, Q3, Q4) in separate columns using CASE statements.
-- This pivot technique transforms quarter data from rows into distinct column values.

-- Technique: CASE expressions to conditionally aggregate values into pivot columns.

CREATE TABLE regional_sales (
  sale_id INTEGER PRIMARY KEY,
  region TEXT NOT NULL,
  quarter INTEGER NOT NULL,
  sales_amount DECIMAL(10, 2) NOT NULL
);

INSERT INTO regional_sales VALUES
(1, 'North', 1, 45000),
(2, 'North', 2, 52000),
(3, 'North', 3, 48500),
(4, 'North', 4, 61000),
(5, 'South', 1, 38000),
(6, 'South', 2, 41500),
(7, 'South', 3, 39000),
(8, 'South', 4, 44000),
(9, 'East', 1, 55000),
(10, 'East', 2, 58500),
(11, 'East', 3, 62000),
(12, 'West', 1, 32000),
(13, 'West', 2, 35500);

SELECT
  region,
  ROUND(SUM(CASE WHEN quarter = 1 THEN sales_amount ELSE 0 END), 2) AS Q1,
  ROUND(SUM(CASE WHEN quarter = 2 THEN sales_amount ELSE 0 END), 2) AS Q2,
  ROUND(SUM(CASE WHEN quarter = 3 THEN sales_amount ELSE 0 END), 2) AS Q3,
  ROUND(SUM(CASE WHEN quarter = 4 THEN sales_amount ELSE 0 END), 2) AS Q4,
  ROUND(SUM(sales_amount), 2) AS total_annual
FROM regional_sales
GROUP BY region
ORDER BY region;

-- Result (verified in SQLite):
-- region | Q1 | Q2 | Q3 | Q4 | total_annual
-- East | 55000.0 | 58500.0 | 62000.0 | 0.0 | 175500.0
-- North | 45000.0 | 52000.0 | 48500.0 | 61000.0 | 206500.0
-- South | 38000.0 | 41500.0 | 39000.0 | 44000.0 | 162500.0
-- West | 32000.0 | 35500.0 | 0.0 | 0.0 | 67500.0
