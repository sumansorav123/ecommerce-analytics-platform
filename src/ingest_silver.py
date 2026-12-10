
from pathlib import Path
import os

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, inspect, text


# Project paths
PROJECT_ROOT = Path(__file__).resolve().parents[1]
PROCESSED_DIR = PROJECT_ROOT / "data" / "processed"

# Database connection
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


# Cleaned datasets and their date columns
DATASETS = {
    "customers_clean.csv": ("customers", []),
    "geolocation_clean.csv": ("geolocation", []),
    "orders_clean.csv": (
        "orders",
        [
            "order_purchase_timestamp",
            "order_approved_at",
            "order_delivered_carrier_date",
            "order_delivered_customer_date",
            "order_estimated_delivery_date",
        ],
    ),
    "order_items_clean.csv": (
        "order_items",
        ["shipping_limit_date"],
    ),
    "payments_clean.csv": ("order_payments", []),
    "reviews_clean.csv": (
        "order_reviews",
        [
            "review_creation_date",
            "review_answer_timestamp",
        ],
    ),
    "products_clean.csv": ("products", []),
    "sellers_clean.csv": ("sellers", []),
    "category_translation_clean.csv": (
        "category_translation",
        [],
    ),
}


def ingest_dataset(csv_file, table_name, date_columns):

    file_path = PROCESSED_DIR / csv_file

    if not file_path.exists():
        raise FileNotFoundError(f"Missing file: {file_path}")

    if inspect(engine).has_table(table_name, schema="silver"):
        print(f"SKIPPED: silver.{table_name} already exists")
        return

    print(f"\nLoading {csv_file}...")

    # Read one processed dataset at a time.
    df = pd.read_csv(
        file_path,
        parse_dates=date_columns
    )

    # Preserve nullable integer installments.
    if table_name == "order_payments":
        df["payment_installments"] = (
            pd.to_numeric(
                df["payment_installments"],
                errors="coerce"
            ).astype("Int64")
        )

    with engine.begin() as connection:

        connection.execute(
            text("CREATE SCHEMA IF NOT EXISTS silver")
        )

        df.to_sql(
            name=table_name,
            con=connection,
            schema="silver",
            if_exists="fail",
            index=False,
            chunksize=5000,
            method="multi"
        )

    print(f"SUCCESS: silver.{table_name}")
    print(f"Rows loaded: {len(df):,}")
    print(f"Columns: {len(df.columns)}")


def main():

    print("=" * 60)
    print("SILVER DATA INGESTION STARTED")
    print("=" * 60)

    for csv_file, (table_name, date_columns) in DATASETS.items():
        ingest_dataset(csv_file, table_name, date_columns)

    print("\n" + "=" * 60)
    print("SILVER DATA INGESTION FINISHED")
    print("=" * 60)


if __name__ == "__main__":
    main()
