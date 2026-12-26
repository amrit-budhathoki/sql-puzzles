-- Title: Funnel Conversion Rate by Device Type and Step

-- Business Question: What is the conversion rate at each step of our mobile app funnel (app_open -> search -> view_product -> add_to_cart -> checkout -> purchase) segmented by device type?
-- Technique: Window functions to calculate step-over-step conversion rates, filtering and grouping by device type to identify bottlenecks.

CREATE TABLE funnel_events (
  event_id INTEGER PRIMARY KEY,
  user_id INTEGER,
  device_type TEXT,
  event_step TEXT,
  event_date DATE
);

INSERT INTO funnel_events VALUES
(1, 101, 'iOS', 'app_open', '2024-01-15'),
(2, 101, 'iOS', 'search', '2024-01-15'),
(3, 101, 'iOS', 'view_product', '2024-01-15'),
(4, 102, 'Android', 'app_open', '2024-01-15'),
(5, 102, 'Android', 'search', '2024-01-15'),
(6, 103, 'iOS', 'app_open', '2024-01-16'),
(7, 103, 'iOS', 'search', '2024-01-16'),
(8, 103, 'iOS', 'view_product', '2024-01-16'),
(9, 103, 'iOS', 'add_to_cart', '2024-01-16'),
(10, 104, 'Android', 'app_open', '2024-01-16'),
(11, 104, 'Android', 'search', '2024-01-16'),
(12, 104, 'Android', 'view_product', '2024-01-16'),
(13, 104, 'Android', 'add_to_cart', '2024-01-16'),
(14, 104, 'Android', 'checkout', '2024-01-16'),
(15, 104, 'Android', 'purchase', '2024-01-16'),
(16, 105, 'iOS', 'app_open', '2024-01-17'),
(17, 105, 'iOS', 'search', '2024-01-17'),
(18, 105, 'iOS', 'view_product', '2024-01-17'),
(19, 105, 'iOS', 'add_to_cart', '2024-01-17'),
(20, 105, 'iOS', 'checkout', '2024-01-17');

WITH step_sequence AS (
  SELECT device_type, event_step, COUNT(DISTINCT user_id) as user_count,
    ROW_NUMBER() OVER (PARTITION BY device_type ORDER BY 
      CASE event_step 
        WHEN 'app_open' THEN 1 
        WHEN 'search' THEN 2 
        WHEN 'view_product' THEN 3 
        WHEN 'add_to_cart' THEN 4 
        WHEN 'checkout' THEN 5 
        WHEN 'purchase' THEN 6 
      END) as step_order
  FROM funnel_events
  GROUP BY device_type, event_step
)
SELECT device_type, event_step, user_count,
  ROUND(100.0 * user_count / FIRST_VALUE(user_count) OVER (PARTITION BY device_type ORDER BY step_order), 2) as conversion_rate_pct
FROM step_sequence
ORDER BY device_type, step_order;

-- Result (verified in SQLite):
-- device_type | event_step | user_count | conversion_rate_pct
-- Android | app_open | 2 | 100.0
-- Android | search | 2 | 100.0
-- Android | view_product | 1 | 50.0
-- Android | add_to_cart | 1 | 50.0
-- Android | checkout | 1 | 50.0
-- Android | purchase | 1 | 50.0
-- iOS | app_open | 3 | 100.0
-- iOS | search | 3 | 100.0
-- iOS | view_product | 3 | 100.0
-- iOS | add_to_cart | 2 | 66.67
-- iOS | checkout | 1 | 33.33
