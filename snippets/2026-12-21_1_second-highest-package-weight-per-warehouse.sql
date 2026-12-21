-- Title: Second Highest Package Weight Per Warehouse
-- Business Question: Find the second highest package weight handled in each warehouse
-- Technique: ROW_NUMBER() window function to rank weights within each warehouse, filter for rank 2

CREATE TABLE warehouse_packages (
  package_id INTEGER PRIMARY KEY,
  warehouse_id INTEGER NOT NULL,
  weight_kg DECIMAL(10, 2) NOT NULL,
  received_date DATE NOT NULL
);

INSERT INTO warehouse_packages VALUES
(1, 101, 45.5, '2024-01-15'),
(2, 101, 78.3, '2024-01-16'),
(3, 101, 45.5, '2024-01-17'),
(4, 101, 32.1, '2024-01-18'),
(5, 102, 92.4, '2024-01-15'),
(6, 102, 56.7, '2024-01-16'),
(7, 102, 110.2, '2024-01-17'),
(8, 102, 56.7, '2024-01-18'),
(9, 103, 23.8, '2024-01-15'),
(10, 103, 67.9, '2024-01-16'),
(11, 103, 45.2, '2024-01-17');

WITH ranked_weights AS (
  SELECT
    warehouse_id,
    weight_kg,
    ROW_NUMBER() OVER (PARTITION BY warehouse_id ORDER BY weight_kg DESC) AS weight_rank
  FROM warehouse_packages
)
SELECT
  warehouse_id,
  weight_kg AS second_highest_weight_kg
FROM ranked_weights
WHERE weight_rank = 2
ORDER BY warehouse_id;

-- Result (verified in SQLite):
-- warehouse_id | second_highest_weight_kg
-- 101 | 45.5
-- 102 | 92.4
-- 103 | 45.2
