-- Find products frequently bought together
SELECT 
    a.product_id as product_a,
    b.product_id as product_b,
    COUNT(*) as times_bought_together,
    p1.product_name as product_a_name,
    p2.product_name as product_b_name
FROM order_items a
JOIN order_items b ON a.order_id = b.order_id 
    AND a.product_id < b.product_id
JOIN products p1 ON a.product_id = p1.product_id
JOIN products p2 ON b.product_id = p2.product_id
GROUP BY a.product_id, b.product_id, p1.product_name, p2.product_name
HAVING times_bought_together >= 10
ORDER BY times_bought_together DESC
LIMIT 20;

-- Top 10 products by revenue
SELECT
    p.product_name,
    SUM(oi.quantity * oi.price * (1 - oi.discount)) AS total_revenue
FROM order_items oi
JOIN products p 
    ON oi.product_id = p.product_id
JOIN orders o 
    ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY p.product_name
ORDER BY total_revenue DESC
LIMIT 10;

-- Top 10 products by quantity sold
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_units_sold
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY p.product_name
ORDER BY total_units_sold DESC
LIMIT 10;

-- Profit margin by product
SELECT
    p.product_name,
    SUM(oi.quantity * oi.price) AS revenue,
    SUM(oi.quantity * p.cost_price) AS cost,
    SUM((oi.price - p.cost_price) * oi.quantity) AS profit
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY p.product_name
ORDER BY profit DESC;

-- Products with low sales
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_units_sold
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_units_sold ASC
LIMIT 10;
-- Revenue comparison: discounted vs non-discounted
SELECT
    CASE
        WHEN discount > 0 THEN 'Discounted'
        ELSE 'No Discount'
    END AS discount_type,
    COUNT(order_id) AS total_orders,
    SUM(quantity * price) AS total_revenue
FROM order_items
GROUP BY discount_type;