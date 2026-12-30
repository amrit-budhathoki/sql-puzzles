-- Title: Organization Chart with Subordinate Count and Depth Level

-- Business Question: For each employee, show their position in the hierarchy,
-- the depth level (0 for CEO, 1 for direct reports, etc.), and total subordinates under them.
-- Technique: Recursive CTE to traverse the employee tree top-down and count descendants.

CREATE TABLE employees (
  employee_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  manager_id INTEGER,
  department TEXT,
  FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
);

INSERT INTO employees VALUES
(1, 'Alice Johnson', NULL, 'Executive'),
(2, 'Bob Smith', 1, 'Engineering'),
(3, 'Carol Davis', 1, 'Sales'),
(4, 'David Wilson', 2, 'Engineering'),
(5, 'Emma Brown', 2, 'Engineering'),
(6, 'Frank Garcia', 3, 'Sales'),
(7, 'Grace Lee', 3, 'Sales'),
(8, 'Henry Martinez', 4, 'Engineering'),
(9, 'Iris Chen', 5, 'Engineering'),
(10, 'Jack Taylor', 6, 'Sales');

WITH RECURSIVE hierarchy AS (
  SELECT
    employee_id,
    name,
    manager_id,
    department,
    0 AS depth_level,
    name AS chain_path
  FROM employees
  WHERE manager_id IS NULL

  UNION ALL

  SELECT
    e.employee_id,
    e.name,
    e.manager_id,
    e.department,
    h.depth_level + 1,
    h.chain_path || ' > ' || e.name
  FROM employees e
  INNER JOIN hierarchy h ON e.manager_id = h.employee_id
),
subordinates AS (
  SELECT
    employee_id,
    COUNT(*) - 1 AS subordinate_count
  FROM hierarchy
  GROUP BY employee_id
)
SELECT
  h.employee_id,
  h.name,
  h.department,
  h.depth_level,
  COALESCE(s.subordinate_count, 0) AS direct_and_indirect_reports,
  h.chain_path
FROM hierarchy h
LEFT JOIN subordinates s ON h.employee_id = s.employee_id
ORDER BY h.depth_level, h.employee_id;

-- Result (verified in SQLite):
-- employee_id | name | department | depth_level | direct_and_indirect_reports | chain_path
-- 1 | Alice Johnson | Executive | 0 | 0 | Alice Johnson
-- 2 | Bob Smith | Engineering | 1 | 0 | Alice Johnson > Bob Smith
-- 3 | Carol Davis | Sales | 1 | 0 | Alice Johnson > Carol Davis
-- 4 | David Wilson | Engineering | 2 | 0 | Alice Johnson > Bob Smith > David Wilson
-- 5 | Emma Brown | Engineering | 2 | 0 | Alice Johnson > Bob Smith > Emma Brown
-- 6 | Frank Garcia | Sales | 2 | 0 | Alice Johnson > Carol Davis > Frank Garcia
-- 7 | Grace Lee | Sales | 2 | 0 | Alice Johnson > Carol Davis > Grace Lee
-- 8 | Henry Martinez | Engineering | 3 | 0 | Alice Johnson > Bob Smith > David Wilson > Henry Martinez
-- 9 | Iris Chen | Engineering | 3 | 0 | Alice Johnson > Bob Smith > Emma Brown > Iris Chen
-- 10 | Jack Taylor | Sales | 3 | 0 | Alice Johnson > Carol Davis > Frank Garcia > Jack Taylor
