-- Title: Find Employees Earning More Than Their Manager
-- Business Question: Identify employees whose salary exceeds their direct manager's salary
-- Technique: Self join to compare child and parent row values
CREATE TABLE employees (
  employee_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  salary DECIMAL(10, 2) NOT NULL,
  manager_id INTEGER,
  department TEXT
);

INSERT INTO employees VALUES
(1, 'Alice Johnson', 95000.00, NULL, 'Engineering'),
(2, 'Bob Smith', 75000.00, 1, 'Engineering'),
(3, 'Carol White', 110000.00, 1, 'Engineering'),
(4, 'David Brown', 65000.00, 2, 'Engineering'),
(5, 'Eve Davis', 85000.00, 3, 'Quality'),
(6, 'Frank Miller', 92000.00, 3, 'Quality'),
(7, 'Grace Lee', 78000.00, 6, 'Quality'),
(8, 'Henry Taylor', 88000.00, 1, 'Engineering');

SELECT
  e.employee_id,
  e.name AS employee_name,
  e.salary AS employee_salary,
  e.manager_id,
  m.name AS manager_name,
  m.salary AS manager_salary,
  (e.salary - m.salary) AS salary_difference
FROM employees e
INNER JOIN employees m ON e.manager_id = m.employee_id
WHERE e.salary > m.salary
ORDER BY salary_difference DESC;

-- Result (verified in SQLite):
-- employee_id | employee_name | employee_salary | manager_id | manager_name | manager_salary | salary_difference
-- 3 | Carol White | 110000 | 1 | Alice Johnson | 95000 | 15000
