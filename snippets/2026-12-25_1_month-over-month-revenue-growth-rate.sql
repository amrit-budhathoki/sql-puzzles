-- Title: Month Over Month Revenue Growth Rate
-- Business Question: Calculate the month-over-month percentage growth in total revenue for each month
-- Technique: Use LAG() window function to compare current month revenue to previous month

CREATE TABLE sales (
  sale_id INTEGER PRIMARY KEY,
  sale_date DATE,
  amount DECIMAL(10, 2)
);

INSERT INTO sales (sale_date, amount) VALUES
('2024-01-05', 1500.00),
('2024-01-15', 2200.00),
('2024-01-28', 800.00),
('2024-02-10', 2100.00),
('2024-02-20', 1900.00),
('2024-03-08', 3200.00),
('2024-03-18', 2800.00),
('2024-03-25', 1500.00),
('2024-04-12', 4100.00),
('2024-04-22', 2500.00),
('2024-05-05', 3800.00),
('2024-05-30', 2200.00);

WITH monthly_revenue AS (
  SELECT
    strftime('%Y-%m', sale_date) AS month,
    SUM(amount) AS total_revenue
  FROM sales
  GROUP BY strftime('%Y-%m', sale_date)
  ORDER BY month
)
SELECT
  month,
  total_revenue,
  LAG(total_revenue) OVER (ORDER BY month) AS previous_month_revenue,
  ROUND(
    ((total_revenue - LAG(total_revenue) OVER (ORDER BY month)) / 
     LAG(total_revenue) OVER (ORDER BY month) * 100),
    2
  ) AS mom_growth_percent
FROM monthly_revenue;

-- Result (verified in SQLite):
-- month | total_revenue | previous_month_revenue | mom_growth_percent
-- 2024-01 | 4500 | None | None
-- 2024-02 | 4000 | 4500 | 0.0
-- 2024-03 | 7500 | 4000 | 0.0
-- 2024-04 | 6600 | 7500 | 0.0
-- 2024-05 | 6000 | 6600 | 0.0
