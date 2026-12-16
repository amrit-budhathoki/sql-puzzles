-- Title: Remove Duplicate Customer Email Subscriptions Keeping Most Recent

-- Business Question: 
-- A customer subscription table has accumulated duplicate email entries due to 
-- system errors. We need to identify and remove all duplicates, keeping only 
-- the most recent subscription record for each email address.

-- Technique: 
-- Use window function ROW_NUMBER() to rank records by subscription date within 
-- each email group, then filter to keep only rank 1 (most recent).

CREATE TABLE subscriptions (
  subscription_id INTEGER PRIMARY KEY,
  email TEXT NOT NULL,
  subscription_date DATE NOT NULL,
  plan_type TEXT NOT NULL
);

INSERT INTO subscriptions VALUES
(1, 'alice@example.com', '2024-01-15', 'premium'),
(2, 'alice@example.com', '2024-01-20', 'basic'),
(3, 'alice@example.com', '2024-02-05', 'premium'),
(4, 'bob@example.com', '2024-01-10', 'basic'),
(5, 'bob@example.com', '2024-01-25', 'premium'),
(6, 'carol@example.com', '2024-02-01', 'basic'),
(7, 'carol@example.com', '2024-01-28', 'premium'),
(8, 'david@example.com', '2024-02-10', 'premium'),
(9, 'eve@example.com', '2024-01-05', 'basic'),
(10, 'eve@example.com', '2024-02-15', 'premium'),
(11, 'frank@example.com', '2024-02-08', 'basic');

WITH ranked_subscriptions AS (
  SELECT 
    subscription_id,
    email,
    subscription_date,
    plan_type,
    ROW_NUMBER() OVER (PARTITION BY email ORDER BY subscription_date DESC) AS rn
  FROM subscriptions
)
SELECT 
  subscription_id,
  email,
  subscription_date,
  plan_type
FROM ranked_subscriptions
WHERE rn = 1
ORDER BY email;

-- Result (verified in SQLite):
-- subscription_id | email | subscription_date | plan_type
-- 3 | alice@example.com | 2024-02-05 | premium
-- 5 | bob@example.com | 2024-01-25 | premium
-- 6 | carol@example.com | 2024-02-01 | basic
-- 8 | david@example.com | 2024-02-10 | premium
-- 10 | eve@example.com | 2024-02-15 | premium
-- 11 | frank@example.com | 2024-02-08 | basic
