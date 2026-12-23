CREATE OR REPLACE VIEW vw_completed_sales AS
SELECT o.order_id, o.order_date, c.customer_name, c.region, c.segment,
       p.product_name, p.category, o.quantity, o.total_amount, o.sales_channel
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = o.product_id
WHERE o.order_status = 'Completed';

SELECT product_name, SUM(total_amount) AS total_sales
FROM vw_completed_sales
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 5;
--filtering and aggregation
SELECT SUM(o.total_amount) AS total_sales,
       COUNT(*)            AS order_count
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'Completed'
  AND o.order_date BETWEEN '2026-01-01' AND '2026-06-30'
  AND c.region IN ('Lagos', 'Abuja')
  AND o.sales_channel IN ('Web', 'Mobile');

  --Customer value tier
  WITH cust AS (
    SELECT c.customer_id, c.customer_name,
           COUNT(*)            AS completed_orders,
           SUM(o.total_amount) AS total_spent
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.order_status = 'Completed'
    GROUP BY c.customer_id, c.customer_name
)
SELECT *,
       CASE WHEN total_spent > 1500000 THEN 'High Value'
            WHEN total_spent >= 500000 THEN 'Medium Value'
            ELSE 'Low Value' END AS value_tier
FROM cust;

-- A, B, C
SELECT customer_name, total_spent,
       COUNT(*) OVER () AS customers_meeting_both
FROM (
    SELECT c.customer_id, c.customer_name, SUM(o.total_amount) AS total_spent
    FROM customers c JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.order_status = 'Completed'
    GROUP BY c.customer_id, c.customer_name
    HAVING COUNT(*) >= 5 AND SUM(o.total_amount) > 1500000
) t
ORDER BY total_spent DESC
LIMIT 1;

-- highest average Value
WITH cat AS (
    SELECT p.category, AVG(o.total_amount) AS avg_order_value
    FROM orders o
    JOIN products p ON p.product_id = o.product_id
    WHERE o.order_status = 'Completed'
    GROUP BY p.category
)
SELECT * FROM cat
WHERE avg_order_value = (SELECT MAX(avg_order_value) FROM cat);

-- Second ranked region
WITH r AS (
    SELECT c.region, SUM(o.total_amount) AS total_sales
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Completed'
    GROUP BY c.region
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (ORDER BY total_sales DESC) AS rnk FROM r
)
SELECT region, total_sales FROM ranked WHERE rnk = 2;

-- View, index, update with rollback, function
CREATE OR REPLACE VIEW vw_completed_sales AS
SELECT o.order_id, o.order_date, c.customer_name, c.region, c.segment,
       p.product_name, p.category, o.quantity, o.total_amount, o.sales_channel
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = o.product_id
WHERE o.order_status = 'Completed';

-- Top product
SELECT product_name, SUM(total_amount) AS total_sales
FROM vw_completed_sales
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 1;

-- Index
CREATE INDEX idx_orders_customer_id ON orders(customer_id);

-- UPDATE demo, reversed
BEGIN;
UPDATE orders SET quantity = quantity + 1 WHERE order_id = (SELECT MIN(order_id) FROM orders);
SELECT order_id, quantity FROM orders WHERE order_id = (SELECT MIN(order_id) FROM orders);
ROLLBACK;

-- Function
CREATE OR REPLACE FUNCTION fn_customer_order_summary(p_customer_id INTEGER)
RETURNS TABLE (customer_name VARCHAR, completed_orders BIGINT, total_spent NUMERIC)
LANGUAGE sql AS $$
    SELECT c.customer_name, COUNT(o.order_id), COALESCE(SUM(o.total_amount), 0)
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
                      AND o.order_status = 'Completed'
    WHERE c.customer_id = p_customer_id
    GROUP BY c.customer_name;
$$;

SELECT * FROM fn_customer_order_summary(1);
