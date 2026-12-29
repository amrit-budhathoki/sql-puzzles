-- Title: Customers Who Purchased Product A But Not Product B
-- Business Question: Identify all customers who have bought Product A at least once
-- but have never purchased Product B. Useful for targeted marketing campaigns.
-- Technique: Set difference using NOT EXISTS to exclude customers who bought B.

CREATE TABLE customers (
  customer_id INTEGER PRIMARY KEY,
  customer_name TEXT NOT NULL
);

CREATE TABLE orders (
  order_id INTEGER PRIMARY KEY,
  customer_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  order_date DATE NOT NULL,
  quantity INTEGER NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE products (
  product_id INTEGER PRIMARY KEY,
  product_name TEXT NOT NULL
);

INSERT INTO customers VALUES (1, 'Alice Johnson');
INSERT INTO customers VALUES (2, 'Bob Smith');
INSERT INTO customers VALUES (3, 'Carol White');
INSERT INTO customers VALUES (4, 'David Brown');
INSERT INTO customers VALUES (5, 'Eve Davis');
INSERT INTO customers VALUES (6, 'Frank Miller');

INSERT INTO products VALUES (101, 'Product A');
INSERT INTO products VALUES (102, 'Product B');
INSERT INTO products VALUES (103, 'Product C');

INSERT INTO orders VALUES (1001, 1, 101, '2024-01-10', 2);
INSERT INTO orders VALUES (1002, 1, 102, '2024-01-15', 1);
INSERT INTO orders VALUES (1003, 2, 101, '2024-01-20', 1);
INSERT INTO orders VALUES (1004, 3, 102, '2024-02-01', 3);
INSERT INTO orders VALUES (1005, 4, 101, '2024-02-05', 2);
INSERT INTO orders VALUES (1006, 4, 103, '2024-02-10', 1);
INSERT INTO orders VALUES (1007, 5, 101, '2024-02-15', 1);
INSERT INTO orders VALUES (1008, 5, 102, '2024-02-20', 2);
INSERT INTO orders VALUES (1009, 6, 101, '2024-03-01', 1);

SELECT DISTINCT c.customer_id, c.customer_name
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.product_id = 101
  AND NOT EXISTS (
    SELECT 1 FROM orders o2
    WHERE o2.customer_id = c.customer_id
      AND o2.product_id = 102
  )
ORDER BY c.customer_id;

-- Result (verified in SQLite):
-- customer_id | customer_name
-- 2 | Bob Smith
-- 4 | David Brown
-- 6 | Frank Miller
