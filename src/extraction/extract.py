import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL
from dotenv import load_dotenv
import os
from pathlib import Path
import logging

load_dotenv()

# Project root directory
BASE_DIR = Path(__file__).resolve().parents[2]

# Configure logging
logging.basicConfig(
    filename=BASE_DIR / "logs" / "extraction.log",
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

def create_source_engine():
    """Connect to the read-only source database."""
    url = URL.create(
        "postgresql+psycopg2",
        username=os.getenv("SOURCE_DB_USER"),
        password=os.getenv("SOURCE_DB_PASSWORD"),
        host=os.getenv("SOURCE_DB_HOST"),
        port=int(os.getenv("SOURCE_DB_PORT", 5432)),
        database=os.getenv("SOURCE_DB_NAME"),
    )

    return create_engine(
        url,
        connect_args={"sslmode": "require", "connect_timeout": 15}
    )


def extract_table(connection, table_name):
    """Extract one table from the source shop schema."""
    query = text(f'SELECT * FROM shop."{table_name}"')

    dataframe = pd.read_sql(query, connection)

    logging.info(
        "Extracted %s rows from shop.%s",
        len(dataframe),
        table_name
    )

    return dataframe


def main():
    tables = [
        "categories",
        "customers",
        "addresses",
        "products",
        "orders",
        "order_items",
        "payments"
    ]

    engine = create_source_engine()

    try:
        with engine.connect() as connection:
            for table in tables:
                dataframe = extract_table(connection, table)

                output_file = (
                    BASE_DIR / "data" / "raw" / f"{table}.csv"
                )

                dataframe.to_csv(output_file, index=False)

                print(f"{table}: {len(dataframe)} rows extracted")

    except Exception:
        logging.exception("Extraction failed")
        raise

    finally:
        engine.dispose()


if __name__ == "__main__":
    main()