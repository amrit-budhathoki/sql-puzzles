-- Title: Longest Login Streak by User
-- Business Question: Find each user's longest consecutive day login streak and when it occurred
-- Technique: Window functions with LAG to detect gaps, GROUP BY to aggregate streaks
CREATE TABLE user_logins (
  user_id INT,
  login_date DATE,
  PRIMARY KEY (user_id, login_date)
);

INSERT INTO user_logins VALUES
(1, '2024-01-01'),
(1, '2024-01-02'),
(1, '2024-01-03'),
(1, '2024-01-05'),
(1, '2024-01-06'),
(1, '2024-01-07'),
(1, '2024-01-08'),
(2, '2024-01-01'),
(2, '2024-01-02'),
(2, '2024-01-04'),
(2, '2024-01-05'),
(2, '2024-01-06'),
(3, '2024-01-10'),
(3, '2024-01-11');

WITH dated_logins AS (
  SELECT
    user_id,
    login_date,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn,
    DATE(login_date, '-' || ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) || ' days') AS streak_group
  FROM user_logins
),
streaks AS (
  SELECT
    user_id,
    streak_group,
    COUNT(*) AS streak_length,
    MIN(login_date) AS streak_start,
    MAX(login_date) AS streak_end
  FROM dated_logins
  GROUP BY user_id, streak_group
),
ranked_streaks AS (
  SELECT
    user_id,
    streak_length,
    streak_start,
    streak_end,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY streak_length DESC) AS rank
  FROM streaks
)
SELECT
  user_id,
  streak_length,
  streak_start,
  streak_end
FROM ranked_streaks
WHERE rank = 1
ORDER BY user_id;

-- Result (verified in SQLite):
-- user_id | streak_length | streak_start | streak_end
-- 1 | 4 | 2024-01-05 | 2024-01-08
-- 2 | 3 | 2024-01-04 | 2024-01-06
-- 3 | 2 | 2024-01-10 | 2024-01-11
