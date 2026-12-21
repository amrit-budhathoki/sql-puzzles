-- Title: Top 3 Projects by Budget per Department
-- Business Question: For each department, identify the 3 highest-budget projects.
-- Technique: Row numbering within groups using ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...).

CREATE TABLE departments (
  dept_id INTEGER PRIMARY KEY,
  dept_name TEXT NOT NULL
);

CREATE TABLE projects (
  project_id INTEGER PRIMARY KEY,
  dept_id INTEGER NOT NULL,
  project_name TEXT NOT NULL,
  budget DECIMAL(10, 2) NOT NULL,
  FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

INSERT INTO departments (dept_id, dept_name) VALUES
(1, 'Engineering'),
(2, 'Marketing'),
(3, 'Operations');

INSERT INTO projects (project_id, dept_id, project_name, budget) VALUES
(101, 1, 'Platform Upgrade', 250000.00),
(102, 1, 'Mobile App', 180000.00),
(103, 1, 'API Refactor', 95000.00),
(104, 1, 'Database Migration', 120000.00),
(105, 1, 'Security Audit', 60000.00),
(201, 2, 'Brand Refresh', 75000.00),
(202, 2, 'Social Campaign', 45000.00),
(203, 2, 'Email Marketing', 32000.00),
(204, 2, 'Content Strategy', 55000.00),
(301, 3, 'Supply Chain Optimization', 310000.00),
(302, 3, 'Facility Upgrade', 190000.00),
(303, 3, 'Process Automation', 140000.00),
(304, 3, 'Quality Control System', 85000.00);

WITH ranked_projects AS (
  SELECT
    d.dept_name,
    p.project_name,
    p.budget,
    ROW_NUMBER() OVER (PARTITION BY p.dept_id ORDER BY p.budget DESC) AS rank_in_dept
  FROM projects p
  JOIN departments d ON p.dept_id = d.dept_id
)
SELECT
  dept_name,
  project_name,
  budget,
  rank_in_dept
FROM ranked_projects
WHERE rank_in_dept <= 3
ORDER BY dept_name, rank_in_dept;

-- Result (verified in SQLite):
-- dept_name | project_name | budget | rank_in_dept
-- Engineering | Platform Upgrade | 250000 | 1
-- Engineering | Mobile App | 180000 | 2
-- Engineering | Database Migration | 120000 | 3
-- Marketing | Brand Refresh | 75000 | 1
-- Marketing | Content Strategy | 55000 | 2
-- Marketing | Social Campaign | 45000 | 3
-- Operations | Supply Chain Optimization | 310000 | 1
-- Operations | Facility Upgrade | 190000 | 2
-- Operations | Process Automation | 140000 | 3
