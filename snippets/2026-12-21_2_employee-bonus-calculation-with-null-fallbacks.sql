-- Title: Employee Bonus Calculation with NULL Fallbacks

-- Business Question: Calculate year-end bonuses for employees, using department default bonus
-- when individual bonus is NULL, and replacing zero bonuses with a minimum threshold.
-- Technique: COALESCE to provide fallback values and NULLIF to convert zero to NULL before fallback.

CREATE TABLE employees (
  employee_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  department TEXT NOT NULL,
  base_salary DECIMAL(10,2) NOT NULL,
  individual_bonus DECIMAL(10,2)
);

CREATE TABLE department_defaults (
  department TEXT PRIMARY KEY,
  default_bonus_pct DECIMAL(5,2) NOT NULL
);

INSERT INTO employees VALUES
  (1, 'Alice Johnson', 'Sales', 50000.00, 5000.00),
  (2, 'Bob Smith', 'Sales', 55000.00, NULL),
  (3, 'Carol White', 'Engineering', 75000.00, 0.00),
  (4, 'David Lee', 'Engineering', 72000.00, 7200.00),
  (5, 'Eva Martinez', 'HR', 48000.00, NULL),
  (6, 'Frank Wilson', 'Sales', 52000.00, 0.00),
  (7, 'Grace Chen', 'Engineering', 80000.00, NULL),
  (8, 'Henry Brown', 'HR', 46000.00, 2300.00);

INSERT INTO department_defaults VALUES
  ('Sales', 8.0),
  ('Engineering', 10.0),
  ('HR', 5.0);

SELECT
  e.employee_id,
  e.name,
  e.department,
  e.base_salary,
  COALESCE(
    NULLIF(e.individual_bonus, 0),
    e.base_salary * d.default_bonus_pct / 100,
    1000.00
  ) AS final_bonus
FROM employees e
JOIN department_defaults d ON e.department = d.department
ORDER BY e.employee_id;

-- Result (verified in SQLite):
-- employee_id | name | department | base_salary | final_bonus
-- 1 | Alice Johnson | Sales | 50000 | 5000
-- 2 | Bob Smith | Sales | 55000 | 4400
-- 3 | Carol White | Engineering | 75000 | 7500
-- 4 | David Lee | Engineering | 72000 | 7200
-- 5 | Eva Martinez | HR | 48000 | 2400
-- 6 | Frank Wilson | Sales | 52000 | 4160
-- 7 | Grace Chen | Engineering | 80000 | 8000
-- 8 | Henry Brown | HR | 46000 | 2300
