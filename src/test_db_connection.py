  
import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

# Load environment variables
load_dotenv()

DATABASE_URL = os.getenv("DATABASE_URL")

if not DATABASE_URL:
    raise ValueError("DATABASE_URL not found in .env file")

# Configure PostgreSQL connection
if DATABASE_URL.startswith("postgresql://"):
    DATABASE_URL = DATABASE_URL.replace(
        "postgresql://",
        "postgresql+psycopg://",
        1
    )

engine = create_engine(
    DATABASE_URL,
    pool_pre_ping=True
)

# Test connection
with engine.connect() as connection:

    result = connection.execute(
        text("SELECT current_database(), version()")
    )

    database_name, database_version = result.fetchone()

    print("Neon PostgreSQL connection successful!")
    print("Database:", database_name)
    print("Version:", database_version)
