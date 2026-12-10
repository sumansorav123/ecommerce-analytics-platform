
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine, inspect, text
from sqlalchemy.types import Text
from dotenv import load_dotenv
import os


# 1. Project paths
PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"

# 2. Load Neon connection
load_dotenv(PROJECT_ROOT / ".env")

DATABASE_URL = os.getenv("DATABASE_URL")

if not DATABASE_URL:
    raise ValueError("DATABASE_URL not found in .env")

if DATABASE_URL.startswith("postgresql://"):
    DATABASE_URL = DATABASE_URL.replace(
        "postgresql://",
        "postgresql+psycopg://",
        1
    )

engine = create_engine(DATABASE_URL, pool_pre_ping=True)


# 3. Source CSV files and Bronze table names
DATASETS = {
    "olist_customers_dataset.csv": "customers",
    "olist_geolocation_dataset.csv": "geolocation",
    "olist_orders_dataset.csv": "orders",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_products_dataset.csv": "products",
    "olist_sellers_dataset.csv": "sellers",
    "product_category_name_translation.csv": "category_translation",
}

CHUNK_SIZE = 25000
INSERT_BATCH_SIZE = 2000


def ingest_dataset(csv_file, table_name):

    file_path = RAW_DATA_DIR / csv_file

    if not file_path.exists():
        raise FileNotFoundError(f"File not found: {file_path}")

    # Avoid accidentally loading the same dataset twice
    if inspect(engine).has_table(table_name, schema="bronze"):
        print(f"SKIPPED: bronze.{table_name} already exists")
        return

    print(f"\nLoading: {csv_file}")
    total_rows = 0
    first_chunk = True

    # One transaction per dataset
    with engine.begin() as connection:

        connection.execute(
            text("CREATE SCHEMA IF NOT EXISTS bronze")
        )

        for chunk in pd.read_csv(
            file_path,
            dtype=str,
            keep_default_na=False,
            na_filter=False,
            chunksize=CHUNK_SIZE
        ):

            # Store every original CSV column as TEXT
            column_types = {
                column: Text()
                for column in chunk.columns
            }

            chunk.to_sql(
                name=table_name,
                con=connection,
                schema="bronze",
                if_exists="fail" if first_chunk else "append",
                index=False,
                dtype=column_types if first_chunk else None,
                chunksize=INSERT_BATCH_SIZE
            )

            total_rows += len(chunk)
            first_chunk = False

            print(f"Inserted rows: {total_rows:,}")

    print(f"SUCCESS: bronze.{table_name}")
    print(f"Total rows loaded: {total_rows:,}")


def main():

    print("=" * 60)
    print("BRONZE DATA INGESTION STARTED")
    print("=" * 60)

    for csv_file, table_name in DATASETS.items():
        ingest_dataset(csv_file, table_name)

    print("\n" + "=" * 60)
    print("BRONZE INGESTION FINISHED")
    print("=" * 60)


if __name__ == "__main__":
    main()
