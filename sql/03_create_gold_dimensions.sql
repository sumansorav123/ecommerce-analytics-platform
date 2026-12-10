
-- =====================================================
-- PHASE 3: GOLD DATA WAREHOUSE
-- STEP 1: CREATE DIMENSION TABLES
-- =====================================================

-- 1. CUSTOMER DIMENSION
CREATE TABLE IF NOT EXISTS gold.dim_customers (
    customer_id TEXT PRIMARY KEY,
    customer_unique_id TEXT,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
);

INSERT INTO gold.dim_customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM silver.customers
ON CONFLICT (customer_id) DO NOTHING;


-- 2. PRODUCT DIMENSION
CREATE TABLE IF NOT EXISTS gold.dim_products (
    product_id TEXT PRIMARY KEY,
    product_category TEXT,
    product_category_original TEXT,
    product_name_length INTEGER,
    product_description_length INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER
);

INSERT INTO gold.dim_products (
    product_id,
    product_category,
    product_category_original,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    product_id,
    COALESCE(
        NULLIF(TRIM(product_category_english), ''),
        'Unknown'
    ),
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM silver.products
ON CONFLICT (product_id) DO NOTHING;


-- 3. SELLER DIMENSION
CREATE TABLE IF NOT EXISTS gold.dim_sellers (
    seller_id TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT
);

INSERT INTO gold.dim_sellers (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM silver.sellers
ON CONFLICT (seller_id) DO NOTHING;


-- 4. DATE DIMENSION
CREATE TABLE IF NOT EXISTS gold.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE,
    year INTEGER,
    quarter INTEGER,
    month INTEGER,
    month_name TEXT,
    day INTEGER,
    day_of_week INTEGER,
    day_name TEXT,
    is_weekend BOOLEAN
);

INSERT INTO gold.dim_date (
    date_key,
    full_date,
    year,
    quarter,
    month,
    month_name,
    day,
    day_of_week,
    day_name,
    is_weekend
)
SELECT
    TO_CHAR(calendar_date, 'YYYYMMDD')::INTEGER,
    calendar_date,
    EXTRACT(YEAR FROM calendar_date)::INTEGER,
    EXTRACT(QUARTER FROM calendar_date)::INTEGER,
    EXTRACT(MONTH FROM calendar_date)::INTEGER,
    TO_CHAR(calendar_date, 'FMMonth'),
    EXTRACT(DAY FROM calendar_date)::INTEGER,
    EXTRACT(ISODOW FROM calendar_date)::INTEGER,
    TO_CHAR(calendar_date, 'FMDay'),
    EXTRACT(ISODOW FROM calendar_date) IN (6, 7)
FROM GENERATE_SERIES(
    (SELECT MIN(order_purchase_timestamp)::DATE
     FROM silver.orders),
    (SELECT MAX(order_purchase_timestamp)::DATE
     FROM silver.orders),
    INTERVAL '1 day'
) AS calendar_dates(calendar_date)
ON CONFLICT (date_key) DO NOTHING;


-- =====================================================
-- DIMENSION TABLE CREATION COMPLETED
-- =====================================================
