-- Title: Remove Duplicate User Accounts Based on Email

-- Business Question: Our user database has accumulated duplicate accounts with the same email address.
-- We need to identify and remove duplicates, keeping only the account with the earliest registration date.
-- Technique: Use ROW_NUMBER() to rank duplicates by registration date, then filter to keep rank = 1.

CREATE TABLE user_accounts (
  account_id INTEGER PRIMARY KEY,
  email TEXT NOT NULL,
  username TEXT,
  registration_date DATE,
  account_status TEXT
);

INSERT INTO user_accounts VALUES
(1, 'alice@example.com', 'alice_2020', '2020-01-15', 'active'),
(2, 'alice@example.com', 'alice_new', '2023-06-10', 'active'),
(3, 'bob@example.com', 'bob_smith', '2021-03-20', 'active'),
(4, 'charlie@example.com', 'charlie1', '2022-11-05', 'inactive'),
(5, 'charlie@example.com', 'charlie2', '2023-02-14', 'active'),
(6, 'diana@example.com', 'diana_pro', '2021-07-30', 'active'),
(7, 'eve@example.com', 'eve_first', '2020-09-12', 'active'),
(8, 'eve@example.com', 'eve_backup', '2023-04-18', 'inactive'),
(9, 'frank@example.com', 'frank99', '2022-05-25', 'active'),
(10, 'alice@example.com', 'alice_old', '2019-12-01', 'inactive');

WITH ranked_accounts AS (
  SELECT
    account_id,
    email,
    username,
    registration_date,
    account_status,
    ROW_NUMBER() OVER (PARTITION BY email ORDER BY registration_date ASC) AS rn
  FROM user_accounts
)
SELECT
  account_id,
  email,
  username,
  registration_date,
  account_status
FROM ranked_accounts
WHERE rn = 1
ORDER BY email;

-- Result (verified in SQLite):
-- account_id | email | username | registration_date | account_status
-- 10 | alice@example.com | alice_old | 2019-12-01 | inactive
-- 3 | bob@example.com | bob_smith | 2021-03-20 | active
-- 4 | charlie@example.com | charlie1 | 2022-11-05 | inactive
-- 6 | diana@example.com | diana_pro | 2021-07-30 | active
-- 7 | eve@example.com | eve_first | 2020-09-12 | active
-- 9 | frank@example.com | frank99 | 2022-05-25 | active
