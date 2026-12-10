-- 1. Executive Summary KPIs (Delivered Orders)
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(item_price), 2) AS total_product_revenue,
    ROUND(SUM(total_item_value), 2) AS total_gross_revenue,
    ROUND(SUM(total_item_value) / COUNT(DISTINCT order_id), 2) AS average_order_value,
    ROUND(AVG(avg_review_score), 2) AS avg_customer_rating,
    ROUND(AVG(actual_delivery_days), 1) AS avg_delivery_days
FROM gold.fact_sales
WHERE order_status = 'delivered';

-- 2. Monthly Revenue Trend
SELECT
    TRUNC(purchase_date, 'MM') AS sales_month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(total_item_value), 2) AS monthly_revenue
FROM gold.fact_sales
WHERE order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

-- 3. Top 10 Product Categories by Revenue
SELECT
    p.category_name,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.total_item_value), 2) AS total_revenue,
    ROUND(AVG(f.avg_review_score), 2) AS avg_rating
FROM gold.fact_sales f
JOIN gold.dim_products p ON f.product_id = p.product_id
WHERE f.order_status = 'delivered'
GROUP BY p.category_name
ORDER BY total_revenue DESC
FETCH FIRST 10 ROWS ONLY;

-- 4. Delivery Performance vs. Customer Satisfaction
SELECT
    delivery_status,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(AVG(actual_delivery_days), 1) AS avg_days_to_deliver,
    ROUND(AVG(avg_review_score), 2) AS avg_review_score
FROM gold.fact_sales
WHERE order_status = 'delivered'
GROUP BY delivery_status;
