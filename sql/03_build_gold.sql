-- 1. Dimension: Customers (Enriched with Geolocation & Lifetime Metrics)
DROP TABLE IF EXISTS gold.dim_customers;
CREATE TABLE gold.dim_customers AS
SELECT
    c.customer_id,
    c.customer_unique_id,
    c.customer_zip_code_prefix AS zip_code,
    c.customer_city AS city,
    c.customer_state AS state,
    g.geolocation_lat AS latitude,
    g.geolocation_lng AS longitude
FROM silver.customers c
LEFT JOIN silver.geolocation g
    ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix;

ALTER TABLE gold.dim_customers ADD PRIMARY KEY (customer_id);

-- 2. Dimension: Products
DROP TABLE IF EXISTS gold.dim_products;
CREATE TABLE gold.dim_products AS
SELECT
    product_id,
    product_category_english AS category_name,
    product_category_name AS category_name_pt,
    product_photos_qty AS photos_qty,
    product_weight_g AS weight_g,
    product_length_cm AS length_cm,
    product_height_cm AS height_cm,
    product_width_cm AS width_cm
FROM silver.products;

ALTER TABLE gold.dim_products ADD PRIMARY KEY (product_id);

-- 3. Dimension: Sellers (Enriched with Geolocation)
DROP TABLE IF EXISTS gold.dim_sellers;
CREATE TABLE gold.dim_sellers AS
SELECT
    s.seller_id,
    s.seller_zip_code_prefix AS zip_code,
    s.seller_city AS city,
    s.seller_state AS state,
    g.geolocation_lat AS latitude,
    g.geolocation_lng AS longitude
FROM silver.sellers s
LEFT JOIN silver.geolocation g
    ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix;

ALTER TABLE gold.dim_sellers ADD PRIMARY KEY (seller_id);

-- 4. Fact Table: Sales (Order Item Grain with Delivery & Review Metrics)
DROP TABLE IF EXISTS gold.fact_sales;
CREATE TABLE gold.fact_sales AS
WITH order_payments_agg AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_order_payment,
        MAX(payment_type) AS primary_payment_type,
        MAX(payment_installments) AS max_installments
    FROM silver.order_payments
    GROUP BY order_id
),
order_reviews_agg AS (
    SELECT
        order_id,
        CAST(AVG(review_score) AS NUMERIC(3, 2)) AS avg_review_score
    FROM silver.order_reviews
    GROUP BY order_id
)
SELECT
    oi.order_id,
    oi.order_item_id,
    o.customer_id,
    oi.product_id,
    oi.seller_id,
    o.order_status,
    o.order_purchase_timestamp AS purchase_timestamp,
    DATE(o.order_purchase_timestamp) AS purchase_date,
    o.order_delivered_customer_date AS delivered_timestamp,
    o.order_estimated_delivery_date AS estimated_delivery_timestamp,
    oi.price AS item_price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_value,
    p.primary_payment_type,
    p.max_installments,
    r.avg_review_score,
    CAST(
        CASE
            WHEN o.order_delivered_customer_date IS NOT NULL
            THEN EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0
            ELSE NULL
        END AS NUMERIC(10, 2)
    ) AS actual_delivery_days,
    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
         AND o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN 'On Time'
        WHEN o.order_delivered_customer_date IS NOT NULL
         AND o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
        ELSE 'Pending / Canceled'
    END AS delivery_status
FROM silver.order_items oi
JOIN silver.orders o
    ON oi.order_id = o.order_id
LEFT JOIN order_payments_agg p
    ON oi.order_id = p.order_id
LEFT JOIN order_reviews_agg r
    ON oi.order_id = r.order_id;

-- Add indexes for fast Power BI filtering and joins
CREATE INDEX idx_fact_sales_customer ON gold.fact_sales(customer_id);
CREATE INDEX idx_fact_sales_product ON gold.fact_sales(product_id);
CREATE INDEX idx_fact_sales_seller ON gold.fact_sales(seller_id);
CREATE INDEX idx_fact_sales_date ON gold.fact_sales(purchase_date);
