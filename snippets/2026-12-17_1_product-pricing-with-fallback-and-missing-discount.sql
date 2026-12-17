-- Title: Product Pricing with Fallback and Missing Discount Handling

-- Business Question: Generate a sales report showing product names, base prices, and effective prices.
-- Some products have NULL discount rates (no discount available), and some have NULL alternative prices.
-- Use COALESCE to provide fallback values and NULLIF to handle edge cases where discounts equal zero.
-- Technique: COALESCE for multi-level fallback, NULLIF to convert zero to NULL, conditional pricing logic.

CREATE TABLE products (
  product_id INTEGER PRIMARY KEY,
  product_name TEXT NOT NULL,
  base_price REAL NOT NULL,
  discount_rate REAL,
  alt_price REAL
);

CREATE TABLE sales (
  sale_id INTEGER PRIMARY KEY,
  product_id INTEGER,
  quantity INTEGER,
  discount_applied REAL,
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO products VALUES (1, 'Laptop', 1200.00, 0.15, NULL);
INSERT INTO products VALUES (2, 'Mouse', 25.00, NULL, 22.00);
INSERT INTO products VALUES (3, 'Keyboard', 75.00, 0.10, 68.00);
INSERT INTO products VALUES (4, 'Monitor', 350.00, 0, NULL);
INSERT INTO products VALUES (5, 'Headphones', 120.00, NULL, NULL);
INSERT INTO products VALUES (6, 'USB Cable', 5.00, 0.05, 4.75);

INSERT INTO sales VALUES (101, 1, 2, 0.15);
INSERT INTO sales VALUES (102, 2, 1, NULL);
INSERT INTO sales VALUES (103, 3, 3, 0.10);
INSERT INTO sales VALUES (104, 4, 1, 0);
INSERT INTO sales VALUES (105, 5, 1, NULL);
INSERT INTO sales VALUES (106, 6, 10, 0.05);

WITH pricing AS (
  SELECT
    product_id,
    product_name,
    base_price,
    NULLIF(discount_rate, 0) AS discount_rate,
    COALESCE(alt_price, base_price) AS fallback_price
  FROM products
)
SELECT
  p.product_name,
  p.base_price,
  COALESCE(NULLIF(p.discount_rate, 0), 0) AS final_discount_rate,
  ROUND(
    CASE
      WHEN COALESCE(NULLIF(p.discount_rate, 0), 0) > 0
        THEN p.base_price * (1 - COALESCE(NULLIF(p.discount_rate, 0), 0))
      ELSE p.fallback_price
    END,
    2
  ) AS effective_price,
  COUNT(s.sale_id) AS total_sales
FROM pricing p
LEFT JOIN sales s ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name, p.base_price, p.discount_rate, p.fallback_price
ORDER BY p.product_id;

-- Result (verified in SQLite):
-- product_name | base_price | final_discount_rate | effective_price | total_sales
-- Laptop | 1200.0 | 0.15 | 1020.0 | 1
-- Mouse | 25.0 | 0 | 22.0 | 1
-- Keyboard | 75.0 | 0.1 | 67.5 | 1
-- Monitor | 350.0 | 0 | 350.0 | 1
-- Headphones | 120.0 | 0 | 120.0 | 1
-- USB Cable | 5.0 | 0.05 | 4.75 | 1
