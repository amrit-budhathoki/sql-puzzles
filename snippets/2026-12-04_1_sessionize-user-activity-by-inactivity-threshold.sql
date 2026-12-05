-- Title: Sessionize User Activity by Inactivity Threshold
-- Business Question: Group user events into sessions where events separated by >15 minutes belong to different sessions
-- Technique: Window function LAG to detect time gaps, SUM to create session groups based on gap detection

CREATE TABLE user_events (
  event_id INTEGER PRIMARY KEY,
  user_id INTEGER,
  event_time DATETIME,
  event_type TEXT
);

INSERT INTO user_events VALUES
(1, 101, '2024-01-15 10:00:00', 'page_view'),
(2, 101, '2024-01-15 10:05:30', 'click'),
(3, 101, '2024-01-15 10:08:45', 'scroll'),
(4, 101, '2024-01-15 10:28:00', 'page_view'),
(5, 101, '2024-01-15 10:30:15', 'click'),
(6, 102, '2024-01-15 11:00:00', 'page_view'),
(7, 102, '2024-01-15 11:02:30', 'click'),
(8, 102, '2024-01-15 11:35:00', 'page_view'),
(9, 101, '2024-01-15 10:45:20', 'scroll'),
(10, 102, '2024-01-15 11:36:45', 'click');

WITH ordered_events AS (
  SELECT
    event_id,
    user_id,
    event_time,
    event_type,
    LAG(event_time) OVER (PARTITION BY user_id ORDER BY event_time) AS prev_event_time,
    CAST((julianday(event_time) - julianday(LAG(event_time) OVER (PARTITION BY user_id ORDER BY event_time))) * 24 * 60 AS INTEGER) AS minutes_since_last_event
  FROM user_events
),
session_boundaries AS (
  SELECT
    event_id,
    user_id,
    event_time,
    event_type,
    SUM(CASE WHEN minutes_since_last_event IS NULL OR minutes_since_last_event > 15 THEN 1 ELSE 0 END) OVER (PARTITION BY user_id ORDER BY event_time) AS session_id
  FROM ordered_events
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
-- 101 | 1 | 3 | 2024-01-15 10:00:00 | 2024-01-15 10:08:45 | 8
-- 101 | 2 | 3 | 2024-01-15 10:28:00 | 2024-01-15 10:45:20 | 17
-- 102 | 1 | 2 | 2024-01-15 11:00:00 | 2024-01-15 11:02:30 | 2
-- 102 | 2 | 2 | 2024-01-15 11:35:00 | 2024-01-15 11:36:45 | 1
