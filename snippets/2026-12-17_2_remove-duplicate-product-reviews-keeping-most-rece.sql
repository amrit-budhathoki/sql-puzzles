-- Title: Remove Duplicate Product Reviews Keeping Most Recent

-- Business Question: Our review system has accumulated duplicate reviews from the same user 
-- for the same product (likely from accidental re-submissions). We need to identify and 
-- remove all duplicates except the most recent one for each user-product pair.

-- Technique: Use ROW_NUMBER() window function to rank duplicates by timestamp, 
-- then filter to keep only rank 1 (most recent).

CREATE TABLE product_reviews (
  review_id INTEGER PRIMARY KEY,
  product_id INTEGER,
  user_id INTEGER,
  rating INTEGER,
  review_text TEXT,
  created_at DATETIME
);

INSERT INTO product_reviews VALUES
(1, 101, 5, 5, 'Excellent quality', '2024-01-10 08:00:00'),
(2, 101, 5, 4, 'Good product', '2024-01-15 10:30:00'),
(3, 101, 5, 5, 'Excellent quality', '2024-01-10 09:00:00'),
(4, 102, 7, 3, 'Average item', '2024-01-12 14:20:00'),
(5, 102, 7, 3, 'Average item', '2024-01-12 14:25:00'),
(6, 103, 12, 5, 'Love it', '2024-01-18 11:45:00'),
(7, 101, 8, 2, 'Not as described', '2024-01-11 16:00:00'),
(8, 101, 8, 2, 'Not as described', '2024-01-11 16:15:00'),
(9, 102, 7, 3, 'Average item', '2024-01-12 14:30:00'),
(10, 103, 15, 4, 'Pretty good', '2024-01-19 09:00:00');

WITH ranked_reviews AS (
  SELECT 
    review_id,
    product_id,
    user_id,
    rating,
    review_text,
    created_at,
    ROW_NUMBER() OVER (PARTITION BY product_id, user_id ORDER BY created_at DESC) AS rn
  FROM product_reviews
)
SELECT 
  review_id,
  product_id,
  user_id,
  rating,
  review_text,
  created_at,
  CASE WHEN rn = 1 THEN 'KEEP' ELSE 'DELETE' END AS action
FROM ranked_reviews
ORDER BY product_id, user_id, created_at DESC;

-- Result (verified in SQLite):
-- review_id | product_id | user_id | rating | review_text | created_at | action
-- 2 | 101 | 5 | 4 | Good product | 2024-01-15 10:30:00 | KEEP
-- 3 | 101 | 5 | 5 | Excellent quality | 2024-01-10 09:00:00 | DELETE
-- 1 | 101 | 5 | 5 | Excellent quality | 2024-01-10 08:00:00 | DELETE
-- 8 | 101 | 8 | 2 | Not as described | 2024-01-11 16:15:00 | KEEP
-- 7 | 101 | 8 | 2 | Not as described | 2024-01-11 16:00:00 | DELETE
-- 9 | 102 | 7 | 3 | Average item | 2024-01-12 14:30:00 | KEEP
-- 5 | 102 | 7 | 3 | Average item | 2024-01-12 14:25:00 | DELETE
-- 4 | 102 | 7 | 3 | Average item | 2024-01-12 14:20:00 | DELETE
-- 6 | 103 | 12 | 5 | Love it | 2024-01-18 11:45:00 | KEEP
-- 10 | 103 | 15 | 4 | Pretty good | 2024-01-19 09:00:00 | KEEP
