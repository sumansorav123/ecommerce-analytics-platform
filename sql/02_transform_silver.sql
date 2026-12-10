-- 1. Silver Customers
DROP TABLE IF EXISTS silver.customers;
CREATE TABLE silver.customers AS
SELECT DISTINCT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_unique_id) AS customer_unique_id,
    TRIM(customer_zip_code_prefix) AS customer_zip_code_prefix,
    INITCAP(TRIM(customer_city)) AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state
FROM bronze.olist_customers_dataset
WHERE customer_id IS NOT NULL;

-- 2. Silver Geolocation (Deduplicated to 1 average coordinate per zip prefix)
DROP TABLE IF EXISTS silver.geolocation;
CREATE TABLE silver.geolocation AS
SELECT
    TRIM(geolocation_zip_code_prefix) AS geolocation_zip_code_prefix,
    AVG(CAST(NULLIF(geolocation_lat, '') AS NUMERIC)) AS geolocation_lat,
    AVG(CAST(NULLIF(geolocation_lng, '') AS NUMERIC)) AS geolocation_lng,
    MAX(INITCAP(TRIM(geolocation_city))) AS geolocation_city,
    MAX(UPPER(TRIM(geolocation_state))) AS geolocation_state
FROM bronze.olist_geolocation_dataset
WHERE geolocation_zip_code_prefix IS NOT NULL
GROUP BY TRIM(geolocation_zip_code_prefix);

-- 3. Silver Orders
DROP TABLE IF EXISTS silver.orders;
CREATE TABLE silver.orders AS
SELECT DISTINCT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    LOWER(TRIM(order_status)) AS order_status,
    CAST(NULLIF(TRIM(order_purchase_timestamp), '') AS TIMESTAMP) AS order_purchase_timestamp,
    CAST(NULLIF(TRIM(order_approved_at), '') AS TIMESTAMP) AS order_approved_at,
    CAST(NULLIF(TRIM(order_delivered_carrier_date), '') AS TIMESTAMP) AS order_delivered_carrier_date,
    CAST(NULLIF(TRIM(order_delivered_customer_date), '') AS TIMESTAMP) AS order_delivered_customer_date,
    CAST(NULLIF(TRIM(order_estimated_delivery_date), '') AS TIMESTAMP) AS order_estimated_delivery_date
FROM bronze.olist_orders_dataset
WHERE order_id IS NOT NULL;

-- 4. Silver Order Items
DROP TABLE IF EXISTS silver.order_items;
CREATE TABLE silver.order_items AS
SELECT DISTINCT
    TRIM(order_id) AS order_id,
    CAST(NULLIF(TRIM(order_item_id), '') AS INTEGER) AS order_item_id,
    TRIM(product_id) AS product_id,
    TRIM(seller_id) AS seller_id,
    CAST(NULLIF(TRIM(shipping_limit_date), '') AS TIMESTAMP) AS shipping_limit_date,
    COALESCE(CAST(NULLIF(TRIM(price), '') AS NUMERIC(10, 2)), 0) AS price,
    COALESCE(CAST(NULLIF(TRIM(freight_value), '') AS NUMERIC(10, 2)), 0) AS freight_value
FROM bronze.olist_order_items_dataset
WHERE order_id IS NOT NULL;

-- 5. Silver Order Payments
DROP TABLE IF EXISTS silver.order_payments;
CREATE TABLE silver.order_payments AS
SELECT DISTINCT
    TRIM(order_id) AS order_id,
    CAST(NULLIF(TRIM(payment_sequential), '') AS INTEGER) AS payment_sequential,
    LOWER(TRIM(payment_type)) AS payment_type,
    COALESCE(CAST(NULLIF(TRIM(payment_installments), '') AS INTEGER), 1) AS payment_installments,
    COALESCE(CAST(NULLIF(TRIM(payment_value), '') AS NUMERIC(10, 2)), 0) AS payment_value
FROM bronze.olist_order_payments_dataset
WHERE order_id IS NOT NULL;

-- 6. Silver Order Reviews
DROP TABLE IF EXISTS silver.order_reviews;
CREATE TABLE silver.order_reviews AS
SELECT DISTINCT
    TRIM(review_id) AS review_id,
    TRIM(order_id) AS order_id,
    CAST(NULLIF(TRIM(review_score), '') AS INTEGER) AS review_score,
    NULLIF(TRIM(review_comment_title), '') AS review_comment_title,
    NULLIF(TRIM(review_comment_message), '') AS review_comment_message,
    CAST(NULLIF(TRIM(review_creation_date), '') AS TIMESTAMP) AS review_creation_date,
    CAST(NULLIF(TRIM(review_answer_timestamp), '') AS TIMESTAMP) AS review_answer_timestamp
FROM bronze.olist_order_reviews_dataset
WHERE review_id IS NOT NULL;

-- 7. Silver Products (Joined with English category translations)
DROP TABLE IF EXISTS silver.products;
CREATE TABLE silver.products AS
SELECT DISTINCT
    TRIM(p.product_id) AS product_id,
    COALESCE(LOWER(TRIM(p.product_category_name)), 'uncategorized') AS product_category_name,
    COALESCE(INITCAP(REPLACE(TRIM(t.product_category_name_english), '_', ' ')), 'Uncategorized') AS product_category_english,
    CAST(NULLIF(TRIM(p.product_name_lenght), '') AS INTEGER) AS product_name_length,
    CAST(NULLIF(TRIM(p.product_description_lenght), '') AS INTEGER) AS product_description_length,
    CAST(NULLIF(TRIM(p.product_photos_qty), '') AS INTEGER) AS product_photos_qty,
    CAST(NULLIF(TRIM(p.product_weight_g), '') AS INTEGER) AS product_weight_g,
    CAST(NULLIF(TRIM(p.product_length_cm), '') AS INTEGER) AS product_length_cm,
    CAST(NULLIF(TRIM(p.product_height_cm), '') AS INTEGER) AS product_height_cm,
    CAST(NULLIF(TRIM(p.product_width_cm), '') AS INTEGER) AS product_width_cm
FROM bronze.olist_products_dataset p
LEFT JOIN bronze.product_category_name_translation t
    ON TRIM(p.product_category_name) = TRIM(t.product_category_name)
WHERE p.product_id IS NOT NULL;

-- 8. Silver Sellers
DROP TABLE IF EXISTS silver.sellers;
CREATE TABLE silver.sellers AS
SELECT DISTINCT
    TRIM(seller_id) AS seller_id,
    TRIM(seller_zip_code_prefix) AS seller_zip_code_prefix,
    INITCAP(TRIM(seller_city)) AS seller_city,
    UPPER(TRIM(seller_state)) AS seller_state
FROM bronze.olist_sellers_dataset
WHERE seller_id IS NOT NULL;
