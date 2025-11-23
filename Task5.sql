USE ecommerce_db;
SHOW TABLES;
DESCRIBE customers;
DESCRIBE orders;
DESCRIBE order_items;
DESCRIBE products;
DESCRIBE categories;
DESCRIBE payments;

USE ecommerce_db;

-- 1) INNER JOIN: customers who have orders (only matching)
SELECT c.customer_id, c.first_name, c.last_name, o.order_id, o.order_date, o.total_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC
LIMIT 20;

-- 2) LEFT JOIN: all customers, with orders if any (customers without orders show NULLs)
SELECT c.customer_id, c.first_name, c.last_name, o.order_id, o.order_date, o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id
LIMIT 50;

-- 3) RIGHT JOIN: all orders with customer info if available (useful if some orders missing customer row)
SELECT o.order_id, o.order_date, o.total_amount, c.customer_id, c.first_name, c.last_name
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC
LIMIT 50;

-- 4) JOIN across three tables: orders -> order_items -> products
SELECT o.order_id, o.customer_id, oi.product_id, p.name AS product_name, oi.quantity, oi.price_each
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
ORDER BY o.order_id
LIMIT 50;

-- 5) FULL OUTER JOIN workaround (MySQL has no FULL OUTER JOIN) 
-- combine LEFT and RIGHT minus the INNER duplicates via UNION
SELECT c.customer_id, c.first_name, o.order_id, o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id

UNION

SELECT c.customer_id, c.first_name, o.order_id, o.total_amount
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY customer_id, order_id
LIMIT 100;

-- 6) Example with aggregation after join: revenue per customer
SELECT c.customer_id, c.first_name, c.last_name, 
       COUNT(o.order_id) AS total_orders,
       COALESCE(SUM(paid_amount),0) AS total_paid
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN payments pay ON o.order_id = pay.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_paid DESC
LIMIT 20;