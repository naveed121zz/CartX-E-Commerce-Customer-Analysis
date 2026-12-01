-- ============================================================
-- E-COMMERCE CUSTOMER ANALYSIS - SQL PROJECT SCRIPT
-- Database: naveed_data_analytics
-- Table: ecommerce_customer_analysis_cleaned
--
-- IMPORTANT:
-- Each row is a product line, not necessarily one complete order.
-- Use COUNT(DISTINCT order_id) to count unique orders.
-- ============================================================

USE naveed_data_analytics;

-- 1. Check total records
SELECT COUNT(*) AS total_records
FROM ecommerce_customer_analysis_cleaned;

-- 2. Total delivered revenue
SELECT ROUND(SUM(revenue), 2) AS total_revenue
FROM ecommerce_customer_analysis_cleaned;

-- 3. Product-wise revenue
SELECT product_name, ROUND(SUM(revenue), 2) AS total_revenue
FROM ecommerce_customer_analysis_cleaned
GROUP BY product_name
ORDER BY total_revenue DESC;

-- 4. Category-wise revenue
SELECT category, ROUND(SUM(revenue), 2) AS total_revenue
FROM ecommerce_customer_analysis_cleaned
GROUP BY category
ORDER BY total_revenue DESC;

-- 5. City-wise revenue
SELECT city, ROUND(SUM(revenue), 2) AS total_revenue
FROM ecommerce_customer_analysis_cleaned
GROUP BY city
ORDER BY total_revenue DESC;

-- 6. Payment method analysis (counts delivered product rows)
SELECT payment_method, COUNT(*) AS total_product_rows
FROM ecommerce_customer_analysis_cleaned
WHERE order_status = 'Delivered'
GROUP BY payment_method
ORDER BY total_product_rows DESC;

-- 7. Order status analysis (counts unique orders)
SELECT order_status, COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_customer_analysis_cleaned
GROUP BY order_status
ORDER BY total_orders DESC;

-- 8. Top 5 customers by delivered revenue
SELECT customer_id, ROUND(SUM(revenue), 2) AS total_revenue
FROM ecommerce_customer_analysis_cleaned
GROUP BY customer_id
ORDER BY total_revenue DESC
LIMIT 5;

-- 9. Number of repeat customers
-- Repeat customer = more than one distinct delivered order.
SELECT COUNT(*) AS repeat_customers
FROM (
    SELECT customer_id
    FROM ecommerce_customer_analysis_cleaned
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
    HAVING COUNT(DISTINCT order_id) > 1
) AS customer_summary;

-- 10. Repeat purchase rate among active customers
SELECT
    ROUND(
        SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS repeat_purchase_rate_pct
FROM (
    SELECT customer_id, COUNT(DISTINCT order_id) AS order_count
    FROM ecommerce_customer_analysis_cleaned
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
) AS customer_summary;

-- 11. Average Order Value (AOV)
-- Delivered revenue divided by unique delivered orders.
SELECT
    ROUND(
        SUM(revenue) / COUNT(DISTINCT
            CASE WHEN order_status = 'Delivered' THEN order_id END
        ),
        2
    ) AS average_order_value
FROM ecommerce_customer_analysis_cleaned;

-- 12. Monthly revenue
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    ROUND(SUM(revenue), 2) AS monthly_revenue
FROM ecommerce_customer_analysis_cleaned
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- 13. Discount analysis for delivered product rows
SELECT
    ROUND(SUM(discount_amount), 2) AS total_discount,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(discount_pct) * 100, 2) AS average_discount_percentage
FROM ecommerce_customer_analysis_cleaned
WHERE order_status = 'Delivered';

-- ============================================================
-- END OF PROJECT SQL SCRIPT
-- ============================================================
