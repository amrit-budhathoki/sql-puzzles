-- Title: Consecutive Day Login Streaks
-- Business Question: Find the longest consecutive login streak for each user
-- Technique: Date differencing, window functions, and grouping by streak identifier

CREATE TABLE user_logins (
  user_id INTEGER,
  login_date DATE
);

INSERT INTO user_logins VALUES
(1, '2024-01-01'),
(1, '2024-01-02'),
(1, '2024-01-03'),
(1, '2024-01-05'),
(1, '2024-01-06'),
(2, '2024-01-01'),
(2, '2024-01-02'),
(2, '2024-01-04'),
(2, '2024-01-05'),
(2, '2024-01-06'),
(2, '2024-01-07'),
(3, '2024-01-10');

WITH ranked_logins AS (
  SELECT
    user_id,
    login_date,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn,
    julianday(login_date) - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS streak_id
  FROM user_logins
),
streak_lengths AS (
  SELECT
    user_id,
    streak_id,
    COUNT(*) AS streak_length,
    MIN(login_date) AS streak_start,
    MAX(login_date) AS streak_end
  FROM ranked_logins
  GROUP BY user_id, streak_id
)
SELECT
  user_id,
  streak_length,
  streak_start,
  streak_end
FROM streak_lengths
WHERE streak_length = (
  SELECT MAX(streak_length)
  FROM streak_lengths sl2
  WHERE sl2.user_id = streak_lengths.user_id
)
ORDER BY user_id;

-- Result (verified in SQLite):
-- user_id | streak_length | streak_start | streak_end
-- 1 | 3 | 2024-01-01 | 2024-01-03
-- 2 | 4 | 2024-01-04 | 2024-01-07
-- 3 | 1 | 2024-01-10 | 2024-01-10
