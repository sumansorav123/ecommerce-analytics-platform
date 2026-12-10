
import os
from pathlib import Path

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text


# --------------------------------------------------
# 1. PROJECT CONFIGURATION
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent
OUTPUT_DIR = PROJECT_ROOT / "data" / "analytics"

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

load_dotenv(PROJECT_ROOT / ".env")

DATABASE_URL = os.getenv("DATABASE_URL")

if not DATABASE_URL:
    raise ValueError("DATABASE_URL not found in .env file")

# Use psycopg 3 with SQLAlchemy
if DATABASE_URL.startswith("postgresql://"):
    DATABASE_URL = DATABASE_URL.replace(
        "postgresql://",
        "postgresql+psycopg://",
        1
    )

engine = create_engine(DATABASE_URL, pool_pre_ping=True)


# --------------------------------------------------
# 2. ANALYTICS SQL QUERIES
# --------------------------------------------------

queries = {

    "monthly_sales": """
        SELECT
            DATE_TRUNC('month', purchase_date)::date AS sales_month,
            COUNT(DISTINCT order_id) AS total_orders,
            ROUND(SUM(item_price), 2) AS merchandise_revenue,
            ROUND(SUM(freight_value), 2) AS total_freight,
            ROUND(AVG(item_price), 2) AS average_item_price
        FROM gold.fact_sales
        GROUP BY 1
        ORDER BY 1;
    """,

    "product_category": """
        SELECT
            COALESCE(
                NULLIF(TRIM(dp.category_name), ''),
                'Unknown'
            ) AS product_category,

            COUNT(*) AS total_items,
            COUNT(DISTINCT fs.order_id) AS total_orders,
            ROUND(SUM(fs.item_price), 2) AS merchandise_revenue,
            ROUND(SUM(fs.freight_value), 2) AS total_freight,
            ROUND(AVG(fs.item_price), 2) AS average_item_price

        FROM gold.fact_sales fs

        LEFT JOIN gold.dim_products dp
            ON fs.product_id = dp.product_id

        GROUP BY 1
        ORDER BY merchandise_revenue DESC;
    """,

    "customer_segments": """
        WITH order_level AS (
            SELECT
                dc.customer_unique_id,
                fs.order_id,
                SUM(fs.item_price) AS order_revenue

            FROM gold.fact_sales fs

            JOIN gold.dim_customers dc
                ON fs.customer_id = dc.customer_id

            GROUP BY
                dc.customer_unique_id,
                fs.order_id
        ),

        customer_level AS (
            SELECT
                customer_unique_id,
                COUNT(DISTINCT order_id) AS total_orders,
                SUM(order_revenue) AS customer_revenue

            FROM order_level
            GROUP BY customer_unique_id
        )

        SELECT
            CASE
                WHEN total_orders = 1
                    THEN 'One-Time Customer'
                ELSE 'Repeat Customer'
            END AS customer_segment,

            COUNT(*) AS total_customers,
            SUM(total_orders) AS total_orders,
            ROUND(SUM(customer_revenue), 2) AS merchandise_revenue,
            ROUND(AVG(total_orders), 2) AS avg_orders_per_customer,
            ROUND(AVG(customer_revenue), 2) AS avg_revenue_per_customer

        FROM customer_level

        GROUP BY 1
        ORDER BY total_customers DESC;
    """,

    "seller_performance": """
        SELECT
            fs.seller_id,
            ds.city,
            ds.state,
            COUNT(*) AS total_items_sold,
            COUNT(DISTINCT fs.order_id) AS total_orders,
            ROUND(SUM(fs.item_price), 2) AS merchandise_revenue,
            ROUND(SUM(fs.freight_value), 2) AS total_freight,
            ROUND(AVG(fs.item_price), 2) AS average_item_price

        FROM gold.fact_sales fs

        LEFT JOIN gold.dim_sellers ds
            ON fs.seller_id = ds.seller_id

        GROUP BY
            fs.seller_id,
            ds.city,
            ds.state

        ORDER BY merchandise_revenue DESC;
    """,

    "delivery_by_state": """
        WITH order_level AS (
            SELECT
                order_id,
                customer_id,
                MAX(delivery_status) AS delivery_status

            FROM gold.fact_sales
            GROUP BY order_id, customer_id
        )

        SELECT
            dc.state AS customer_state,
            COUNT(*) AS total_orders,

            COUNT(*) FILTER (
                WHERE ol.delivery_status = 'On Time'
            ) AS on_time_orders,

            COUNT(*) FILTER (
                WHERE ol.delivery_status = 'Late'
            ) AS late_orders,

            COUNT(*) FILTER (
                WHERE ol.delivery_status = 'Pending / Canceled'
            ) AS pending_or_canceled_orders,

            ROUND(
                100.0 * COUNT(*) FILTER (
                    WHERE ol.delivery_status = 'On Time'
                ) / NULLIF(COUNT(*), 0),
                2
            ) AS on_time_percentage

        FROM order_level ol

        LEFT JOIN gold.dim_customers dc
            ON ol.customer_id = dc.customer_id

        GROUP BY dc.state
        ORDER BY on_time_percentage DESC;
    """,

    "review_distribution": """
        SELECT
            review_score,
            COUNT(*) AS total_reviews,

            ROUND(
                100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
                2
            ) AS percentage

        FROM silver.order_reviews

        WHERE review_score IS NOT NULL

        GROUP BY review_score
        ORDER BY review_score;
    """
}


# --------------------------------------------------
# 3. EXECUTE QUERIES AND EXPORT CSV FILES
# --------------------------------------------------

def export_analytics():

    print("=" * 55)
    print(" E-COMMERCE ANALYTICS EXPORT PIPELINE")
    print("=" * 55)

    total_exports = 0

    try:
        with engine.connect() as connection:

            print("\nDatabase connection successful!\n")

            for report_name, sql_query in queries.items():

                print(f"Generating: {report_name}")

                dataframe = pd.read_sql_query(
                    text(sql_query),
                    connection
                )

                output_file = OUTPUT_DIR / f"{report_name}.csv"

                dataframe.to_csv(
                    output_file,
                    index=False,
                    encoding="utf-8-sig"
                )

                print(f"Rows exported: {len(dataframe):,}")
                print(f"Saved: {output_file.name}\n")

                total_exports += 1

        print("=" * 55)
        print(f"SUCCESS: {total_exports} reports exported")
        print(f"Output folder: {OUTPUT_DIR}")
        print("=" * 55)

    except Exception as error:
        print("\nPIPELINE FAILED!")
        print(f"Error: {error}")
        raise

    finally:
        engine.dispose()


# --------------------------------------------------
# 4. MAIN ENTRY POINT
# --------------------------------------------------

if __name__ == "__main__":
    export_analytics()
