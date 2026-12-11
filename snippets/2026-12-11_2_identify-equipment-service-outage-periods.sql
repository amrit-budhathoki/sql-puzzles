-- Title: Identify Equipment Service Outage Periods
-- Business Question: Find continuous periods when equipment was down, grouping consecutive outage dates into islands.
-- Technique: Use ROW_NUMBER() and date arithmetic to identify gaps between consecutive dates, then GROUP BY the island identifier.

CREATE TABLE equipment_outages (
  outage_id INTEGER PRIMARY KEY,
  equipment_name TEXT NOT NULL,
  outage_date DATE NOT NULL
);

INSERT INTO equipment_outages (equipment_name, outage_date) VALUES
('Pump-A', '2024-01-02'),
('Pump-A', '2024-01-03'),
('Pump-A', '2024-01-04'),
('Pump-A', '2024-01-08'),
('Pump-A', '2024-01-09'),
('Motor-B', '2024-01-05'),
('Motor-B', '2024-01-06'),
('Motor-B', '2024-01-07'),
('Motor-B', '2024-01-15'),
('Valve-C', '2024-01-10'),
('Valve-C', '2024-01-11'),
('Valve-C', '2024-01-12');

WITH dated_outages AS (
  SELECT
    equipment_name,
    outage_date,
    ROW_NUMBER() OVER (PARTITION BY equipment_name ORDER BY outage_date) AS rn
  FROM equipment_outages
),
islands AS (
  SELECT
    equipment_name,
    outage_date,
    DATE(outage_date, '-' || rn || ' days') AS island_id
  FROM dated_outages
),
island_groups AS (
  SELECT
    equipment_name,
    island_id,
    MIN(outage_date) AS outage_start,
    MAX(outage_date) AS outage_end,
    COUNT(*) AS consecutive_days
  FROM islands
  GROUP BY equipment_name, island_id
)
SELECT
  equipment_name,
  outage_start,
  outage_end,
  consecutive_days,
  CASE
    WHEN consecutive_days >= 3 THEN 'Critical'
    ELSE 'Standard'
  END AS severity
FROM island_groups
ORDER BY equipment_name, outage_start;

-- Result (verified in SQLite):
-- equipment_name | outage_start | outage_end | consecutive_days | severity
-- Motor-B | 2024-01-05 | 2024-01-07 | 3 | Critical
-- Motor-B | 2024-01-15 | 2024-01-15 | 1 | Standard
-- Pump-A | 2024-01-02 | 2024-01-04 | 3 | Critical
-- Pump-A | 2024-01-08 | 2024-01-09 | 2 | Standard
-- Valve-C | 2024-01-10 | 2024-01-12 | 3 | Critical
