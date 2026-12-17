-- Title: Customer Satisfaction KPI Report by Service Tier

-- Business Question: Create a KPI dashboard showing customer satisfaction metrics
-- broken down by service tier, including average satisfaction score, NPS category
-- distribution, and complaint rate percentage.
-- Technique: Conditional aggregation using CASE statements within COUNT and AVG
-- functions to segment customers into KPI categories based on their satisfaction data.

CREATE TABLE customer_feedback (
  feedback_id INTEGER PRIMARY KEY,
  customer_id INTEGER,
  service_tier TEXT,
  satisfaction_score INTEGER,
  has_complaint INTEGER,
  created_date DATE
);

INSERT INTO customer_feedback VALUES
(1, 101, 'Premium', 9, 0, '2024-01-15'),
(2, 102, 'Standard', 7, 0, '2024-01-16'),
(3, 103, 'Premium', 8, 0, '2024-01-17'),
(4, 104, 'Basic', 4, 1, '2024-01-18'),
(5, 105, 'Standard', 6, 1, '2024-01-19'),
(6, 106, 'Premium', 10, 0, '2024-01-20'),
(7, 107, 'Basic', 3, 1, '2024-01-21'),
(8, 108, 'Standard', 8, 0, '2024-01-22'),
(9, 109, 'Premium', 9, 0, '2024-01-23'),
(10, 110, 'Basic', 5, 1, '2024-01-24'),
(11, 111, 'Standard', 7, 1, '2024-01-25'),
(12, 112, 'Premium', 8, 0, '2024-01-26');

SELECT
  service_tier,
  COUNT(*) as total_feedback,
  ROUND(AVG(satisfaction_score), 2) as avg_satisfaction,
  COUNT(CASE WHEN satisfaction_score >= 9 THEN 1 END) as promoter_count,
  COUNT(CASE WHEN satisfaction_score BETWEEN 7 AND 8 THEN 1 END) as passive_count,
  COUNT(CASE WHEN satisfaction_score <= 6 THEN 1 END) as detractor_count,
  ROUND(100.0 * COUNT(CASE WHEN has_complaint = 1 THEN 1 END) / COUNT(*), 1) as complaint_rate_pct,
  ROUND(100.0 * COUNT(CASE WHEN satisfaction_score >= 9 THEN 1 END) / COUNT(*), 1) as nps_promoter_pct
FROM customer_feedback
GROUP BY service_tier
ORDER BY avg_satisfaction DESC;

-- Result (verified in SQLite):
-- service_tier | total_feedback | avg_satisfaction | promoter_count | passive_count | detractor_count | complaint_rate_pct | nps_promoter_pct
-- Premium | 5 | 8.8 | 3 | 2 | 0 | 0.0 | 60.0
-- Standard | 4 | 7.0 | 0 | 3 | 1 | 50.0 | 0.0
-- Basic | 3 | 4.0 | 0 | 0 | 3 | 100.0 | 0.0
