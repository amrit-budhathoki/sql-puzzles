-- Title: User Session Identification by Inactivity Gap
-- Business Question: Identify distinct user sessions based on a 30-minute inactivity gap.
-- Technique: Use LAG() to detect time gaps, then SUM() window function to group consecutive events into sessions.

CREATE TABLE user_events (
  event_id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL,
  event_time DATETIME NOT NULL,
  event_type TEXT NOT NULL
);

INSERT INTO user_events VALUES
(1, 101, '2024-01-15 09:00:00', 'page_view'),
(2, 101, '2024-01-15 09:05:00', 'click'),
(3, 101, '2024-01-15 09:12:00', 'page_view'),
(4, 101, '2024-01-15 10:15:00', 'page_view'),
(5, 101, '2024-01-15 10:18:00', 'click'),
(6, 102, '2024-01-15 09:30:00', 'page_view'),
(7, 102, '2024-01-15 09:35:00', 'click'),
(8, 102, '2024-01-15 09:40:00', 'page_view'),
(9, 101, '2024-01-15 11:00:00', 'page_view'),
(10, 102, '2024-01-15 10:45:00', 'click'),
(11, 101, '2024-01-15 11:08:00', 'page_view');

WITH event_gaps AS (
  SELECT
    event_id,
    user_id,
    event_time,
    event_type,
    LAG(event_time) OVER (PARTITION BY user_id ORDER BY event_time) AS prev_event_time,
    CAST((julianday(event_time) - julianday(LAG(event_time) OVER (PARTITION BY user_id ORDER BY event_time))) * 24 * 60 AS INTEGER) AS gap_minutes
  FROM user_events
),
session_boundaries AS (
  SELECT
    event_id,
    user_id,
    event_time,
    event_type,
    SUM(CASE WHEN gap_minutes IS NULL OR gap_minutes > 30 THEN 1 ELSE 0 END) OVER (PARTITION BY user_id ORDER BY event_time) AS session_id
  FROM event_gaps
)
SELECT
  user_id,
  session_id,
  COUNT(*) AS event_count,
  MIN(event_time) AS session_start,
  MAX(event_time) AS session_end,
  CAST((julianday(MAX(event_time)) - julianday(MIN(event_time))) * 24 * 60 AS INTEGER) AS session_duration_minutes
FROM session_boundaries
GROUP BY user_id, session_id
ORDER BY user_id, session_start;

-- Result (verified in SQLite):
-- user_id | session_id | event_count | session_start | session_end | session_duration_minutes
-- 101 | 1 | 3 | 2024-01-15 09:00:00 | 2024-01-15 09:12:00 | 11
-- 101 | 2 | 2 | 2024-01-15 10:15:00 | 2024-01-15 10:18:00 | 2
-- 101 | 3 | 2 | 2024-01-15 11:00:00 | 2024-01-15 11:08:00 | 7
-- 102 | 1 | 3 | 2024-01-15 09:30:00 | 2024-01-15 09:40:00 | 10
-- 102 | 2 | 1 | 2024-01-15 10:45:00 | 2024-01-15 10:45:00 | 0
