-- Title: Employee Performance Ranking Within Sales Team

-- Business Question: Rank employees by their quarterly sales revenue within each team.
-- Show how ROW_NUMBER, RANK, and DENSE_RANK differ when there are tied sales figures.
-- Technique: Window functions ROW_NUMBER(), RANK(), and DENSE_RANK() partitioned by team and ordered by sales.

CREATE TABLE employee_sales (
  employee_id INTEGER PRIMARY KEY,
  employee_name TEXT NOT NULL,
  team TEXT NOT NULL,
  quarterly_revenue DECIMAL(10, 2) NOT NULL
);

INSERT INTO employee_sales VALUES
(1, 'Alice Johnson', 'North', 125000.00),
(2, 'Bob Smith', 'North', 125000.00),
(3, 'Carol White', 'North', 110000.00),
(4, 'David Brown', 'North', 95000.00),
(5, 'Eve Davis', 'South', 135000.00),
(6, 'Frank Miller', 'South', 135000.00),
(7, 'Grace Lee', 'South', 135000.00),
(8, 'Henry Wilson', 'South', 120000.00),
(9, 'Ivy Taylor', 'West', 105000.00),
(10, 'Jack Anderson', 'West', 100000.00),
(11, 'Karen Thomas', 'West', 100000.00);

WITH ranked_sales AS (
  SELECT
    team,
    employee_name,
    quarterly_revenue,
    ROW_NUMBER() OVER (PARTITION BY team ORDER BY quarterly_revenue DESC) AS row_num,
    RANK() OVER (PARTITION BY team ORDER BY quarterly_revenue DESC) AS rank_num,
    DENSE_RANK() OVER (PARTITION BY team ORDER BY quarterly_revenue DESC) AS dense_rank_num
  FROM employee_sales
)
SELECT
  team,
  employee_name,
  quarterly_revenue,
  row_num,
  rank_num,
  dense_rank_num
FROM ranked_sales
ORDER BY team, quarterly_revenue DESC;

-- Result (verified in SQLite):
-- team | employee_name | quarterly_revenue | row_num | rank_num | dense_rank_num
-- North | Alice Johnson | 125000 | 1 | 1 | 1
-- North | Bob Smith | 125000 | 2 | 1 | 1
-- North | Carol White | 110000 | 3 | 3 | 2
-- North | David Brown | 95000 | 4 | 4 | 3
-- South | Eve Davis | 135000 | 1 | 1 | 1
-- South | Frank Miller | 135000 | 2 | 1 | 1
-- South | Grace Lee | 135000 | 3 | 1 | 1
-- South | Henry Wilson | 120000 | 4 | 4 | 2
-- West | Ivy Taylor | 105000 | 1 | 1 | 1
-- West | Jack Anderson | 100000 | 2 | 2 | 2
-- West | Karen Thomas | 100000 | 3 | 2 | 2
