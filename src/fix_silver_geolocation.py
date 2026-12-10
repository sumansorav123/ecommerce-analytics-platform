
from pathlib import Path
import os

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text


# Project configuration
PROJECT_ROOT = Path(__file__).resolve().parents[1]
CSV_FILE = PROJECT_ROOT / "data" / "processed" / "geolocation_clean.csv"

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

CHUNK_SIZE = 25000

total_rows = 0
first_chunk = True

print("Starting Silver geolocation correction...")

# All changes happen in one transaction.
# If loading fails, PostgreSQL rolls back the replacement.
with engine.begin() as connection:

    connection.execute(
        text("CREATE SCHEMA IF NOT EXISTS silver")
    )

    # Replace only the incorrect geolocation table.
    connection.execute(
        text("DROP TABLE IF EXISTS silver.geolocation")
    )

    for chunk in pd.read_csv(
        CSV_FILE,
        chunksize=CHUNK_SIZE,
        dtype={
            "geolocation_zip_code_prefix": "string",
            "geolocation_city": "string",
            "geolocation_state": "string",
        }
    ):

        chunk.to_sql(
            name="geolocation",
            con=connection,
            schema="silver",
            if_exists="fail" if first_chunk else "append",
            index=False,
            chunksize=2000
        )

        total_rows += len(chunk)
        first_chunk = False

        print(f"Inserted: {total_rows:,}")

print("\nGeolocation correction completed!")
print(f"Total rows loaded: {total_rows:,}")

# Verify the committed table
with engine.connect() as connection:

    count = connection.execute(
        text("SELECT COUNT(*) FROM silver.geolocation")
    ).scalar_one()

print(f"Verified database rows: {count:,}")

engine.dispose()