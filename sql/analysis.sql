-- Total records per table
SELECT COUNT(*) AS brands_count FROM brands;
SELECT COUNT(*) AS categories_count FROM categories;
SELECT COUNT(*) AS products_count FROM products;
SELECT COUNT(*) AS customers_count FROM customers;
SELECT COUNT(*) AS orders_count FROM orders;
SELECT COUNT(*) AS order_items_count FROM order_items;
SELECT COUNT(*) AS stores_count FROM stores;
SELECT COUNT(*) AS staffs_count FROM staffs;
SELECT COUNT(*) AS stocks_count FROM stocks;

-- Verify relationships
SELECT COUNT(*) FROM orders WHERE customer_id NOT IN (SELECT customer_id FROM customers);
SELECT COUNT(*) FROM order_items WHERE order_id NOT IN (SELECT order_id FROM orders);
SELECT COUNT(*) FROM order_items WHERE product_id NOT IN (SELECT product_id FROM products);

-- ==============
-- Sales Overview
-- ==============

-- Total revenue
SELECT SUM(quantity * list_price * (1 - discount)) AS total_revenue
FROM order_items;

-- Total orders and customers
SELECT COUNT(DISTINCT order_id) AS total_orders, COUNT(DISTINCT customer_id) AS total_customers
FROM orders;

-- ================
-- Revenue Metrices
-- ================

SELECT 
  ROUND(SUM(quantity * list_price * (1 - discount)),2) AS total_revenue,
  COUNT(DISTINCT order_id) AS total_orders,
  ROUND(SUM(quantity * list_price * (1 - discount)) / COUNT(DISTINCT order_id),2) AS avg_order_value,
  ROUND(AVG(discount)*100,2) AS avg_discount_percent
FROM order_items;

-- ==============================
-- Product & Category Performance
-- ==============================

-- Category-level performance
SELECT 
  c.category_name,
  ROUND(SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2) AS revenue,
  SUM(oi.quantity) AS total_units,
  ROUND(AVG(oi.list_price),2) AS avg_price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY revenue DESC;

-- =======================
-- Store & Staff Efficiency
-- =======================

-- Store revenue & average order value
SELECT 
  s.store_name,
  COUNT(DISTINCT o.order_id) AS total_orders,
  ROUND(SUM(oi.quantity * oi.list_price * (1 - oi.discount)),2) AS total_revenue,
  ROUND(AVG(oi.list_price),2) AS avg_sale_price
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN stores s ON o.store_id = s.store_id
GROUP BY s.store_name
ORDER BY total_revenue DESC;

-- Staff contribution
SELECT 
  CONCAT(st.first_name, ' ', st.last_name) AS staff_name,
  ROUND(SUM(oi.quantity * oi.list_price * (1 - oi.discount)),2) AS staff_revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN staffs st ON o.staff_id = st.staff_id
GROUP BY staff_name
ORDER BY staff_revenue DESC;

-- ====================================
-- RFM Analysis — Customer Segmentation
-- ====================================

-- RFM Analysis: Recency, Frequency, Monetary Value
WITH order_summary AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        MAX(o.order_date) AS last_order_date,
        COUNT(o.order_id) AS frequency,
        SUM(oi.list_price * oi.quantity * (1 - oi.discount)) AS monetary
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY c.customer_id, customer_name
),
rfm_scores AS (
    SELECT
        customer_id,
        customer_name,
        EXTRACT(DAY FROM AGE(CURRENT_DATE, last_order_date)) AS recency,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY EXTRACT(DAY FROM AGE(CURRENT_DATE, last_order_date)) ASC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency DESC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary DESC) AS m_score
    FROM order_summary
)
SELECT
    customer_id,
    customer_name,
    recency,
    frequency,
    ROUND(monetary, 2) AS total_spent,
    (r_score + f_score + m_score) AS rfm_total,
    CASE
        WHEN (r_score + f_score + m_score) >= 13 THEN 'Top Customer'
        WHEN (r_score + f_score + m_score) BETWEEN 8 AND 12 THEN 'Loyal Customer'
        ELSE 'At-Risk Customer'
    END AS segment
FROM rfm_scores
ORDER BY rfm_total DESC;

-- ==================
-- Time-Series Trends
-- ==================

-- Monthly trend
SELECT 
  DATE_TRUNC('month', o.order_date) AS month,
  ROUND(SUM(oi.quantity * oi.list_price * (1 - oi.discount)),2) AS monthly_revenue,
  COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY month
ORDER BY month;

-- ==========================
-- Inventory & Stock Turnover
-- ==========================

SELECT 
  s.store_name,
  p.product_name,
  st.quantity AS stock_qty,
  ROUND(SUM(oi.quantity),2) AS total_sold,
  ROUND(SUM(oi.quantity)/NULLIF(st.quantity,0),2) AS stock_turnover_ratio
FROM stocks st
JOIN stores s ON st.store_id = s.store_id
JOIN products p ON st.product_id = p.product_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY s.store_name, p.product_name, st.quantity
ORDER BY stock_turnover_ratio DESC;

-- ===================================================
-- Cohort Analysis — Retention by First Purchase Month
-- ===================================================

-- Customer Cohort Analysis by Month
WITH first_purchase AS (
    SELECT
        customer_id,
        MIN(DATE_TRUNC('month', order_date)) AS cohort_month
    FROM orders
    GROUP BY customer_id
),
customer_orders AS (
    SELECT
        o.customer_id,
        DATE_TRUNC('month', o.order_date) AS order_month,
        fp.cohort_month,
        EXTRACT(MONTH FROM AGE(DATE_TRUNC('month', o.order_date), fp.cohort_month)) AS months_since_first
    FROM orders o
    JOIN first_purchase fp ON o.customer_id = fp.customer_id
)
SELECT
    cohort_month,
    months_since_first,
    COUNT(DISTINCT customer_id) AS active_customers
FROM customer_orders
GROUP BY cohort_month, months_since_first
ORDER BY cohort_month, months_since_first;

-- ============================================
-- Product Affinity — Frequently Bought Together
-- ============================================

-- Product Affinity Analysis (Simple Pair Frequency)
WITH product_pairs AS (
    SELECT
        oi1.product_id AS product_a,
        oi2.product_id AS product_b,
        COUNT(*) AS pair_count
    FROM order_items oi1
    JOIN order_items oi2 ON oi1.order_id = oi2.order_id
    WHERE oi1.product_id < oi2.product_id
    GROUP BY product_a, product_b
)
SELECT
    p1.product_name AS product_a,
    p2.product_name AS product_b,
    pair_count
FROM product_pairs
JOIN products p1 ON p1.product_id = product_a
JOIN products p2 ON p2.product_id = product_b
ORDER BY pair_count DESC
LIMIT 15;

-- =================================================
-- Customer Lifetime Value (CLV) — SQL Approximation
-- =================================================

-- Simple Customer Lifetime Value Estimation
WITH customer_sales AS (
    SELECT
        o.customer_id,
        SUM(oi.list_price * oi.quantity * (1 - oi.discount)) AS total_revenue,
        COUNT(DISTINCT o.order_id) AS num_orders,
        MAX(o.order_date) AS last_order,
        MIN(o.order_date) AS first_order
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id
)
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    total_revenue,
    num_orders,
    ROUND((total_revenue / num_orders)::NUMERIC, 2) AS avg_order_value,
    DATE_PART('day', AGE(last_order, first_order)) AS active_days,
    ROUND((total_revenue / NULLIF(DATE_PART('day', AGE(last_order, first_order)), 0))::NUMERIC, 2) AS revenue_per_day
FROM customer_sales cs
JOIN customers c ON c.customer_id = cs.customer_id
ORDER BY total_revenue DESC
LIMIT 20;

-- ================================
-- Churn Proxy — Inactive Customers
-- ================================

-- Identify customers who have not purchased in the last 90 days
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    MAX(o.order_date) AS last_purchase_date,
    (CURRENT_DATE - MAX(o.order_date)) AS days_since_last_purchase
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, customer_name
HAVING (CURRENT_DATE - MAX(o.order_date)) > 90
ORDER BY days_since_last_purchase DESC;
