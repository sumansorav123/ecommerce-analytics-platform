
-- =====================================================
-- GOLD FACT SALES
-- Grain: One row per order item
-- =====================================================

CREATE TABLE IF NOT EXISTS gold.fact_sales (
    order_id TEXT,
    order_item_id INTEGER,

    customer_id TEXT,
    product_id TEXT,
    seller_id TEXT,

    purchase_date_key INTEGER,

    order_status TEXT,

    price NUMERIC,
    freight_value NUMERIC,
    total_item_value NUMERIC,

    order_purchase_timestamp TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,

    delivery_days NUMERIC,
    is_delivered BOOLEAN,
    is_on_time BOOLEAN,

    PRIMARY KEY (order_id, order_item_id),

    FOREIGN KEY (customer_id)
        REFERENCES gold.dim_customers(customer_id),

    FOREIGN KEY (product_id)
        REFERENCES gold.dim_products(product_id),

    FOREIGN KEY (seller_id)
        REFERENCES gold.dim_sellers(seller_id),

    FOREIGN KEY (purchase_date_key)
        REFERENCES gold.dim_date(date_key)
);


INSERT INTO gold.fact_sales (
    order_id,
    order_item_id,
    customer_id,
    product_id,
    seller_id,
    purchase_date_key,
    order_status,
    price,
    freight_value,
    total_item_value,
    order_purchase_timestamp,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    delivery_days,
    is_delivered,
    is_on_time
)
SELECT
    oi.order_id,
    oi.order_item_id,

    o.customer_id,
    oi.product_id,
    oi.seller_id,

    TO_CHAR(o.order_purchase_timestamp, 'YYYYMMDD')::INTEGER,

    o.order_status,

    oi.price,
    oi.freight_value,
    oi.price + oi.freight_value,

    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
         AND o.order_purchase_timestamp IS NOT NULL
        THEN EXTRACT(
            EPOCH FROM (
                o.order_delivered_customer_date
                - o.order_purchase_timestamp
            )
        ) / 86400.0
        ELSE NULL
    END,

    (o.order_status = 'delivered'),

    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
        THEN o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        ELSE NULL
    END

FROM silver.order_items oi
INNER JOIN silver.orders o
    ON oi.order_id = o.order_id
INNER JOIN gold.dim_customers dc
    ON o.customer_id = dc.customer_id
INNER JOIN gold.dim_products dp
    ON oi.product_id = dp.product_id
INNER JOIN gold.dim_sellers ds
    ON oi.seller_id = ds.seller_id
INNER JOIN gold.dim_date dd
    ON o.order_purchase_timestamp::DATE = dd.full_date

ON CONFLICT (order_id, order_item_id) DO NOTHING;
