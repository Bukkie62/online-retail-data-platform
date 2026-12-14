import os
import logging
from pathlib import Path

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

load_dotenv()

BASE_DIR = Path(__file__).resolve().parents[2]

logging.basicConfig(
    filename=BASE_DIR / "logs" / "loading.log",
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)


def create_warehouse_engine():
    """Connect to the local PostgreSQL warehouse."""
    url = URL.create(
        "postgresql+psycopg2",
        username=os.getenv("WAREHOUSE_DB_USER"),
        password=os.getenv("WAREHOUSE_DB_PASSWORD"),
        host=os.getenv("WAREHOUSE_DB_HOST"),
        port=int(os.getenv("WAREHOUSE_DB_PORT", 5432)),
        database=os.getenv("WAREHOUSE_DB_NAME"),
    )

    return create_engine(url)


def load_table(engine, table_name):
    """Load an extracted CSV into its staging table."""
    input_file = BASE_DIR / "data" / "raw" / f"{table_name}.csv"

    if not input_file.exists():
        raise FileNotFoundError(
            f"Extracted file not found: {input_file}"
        )

    dataframe = pd.read_csv(input_file)

    dataframe.to_sql(
        name=table_name,
        con=engine,
        schema="staging",
        if_exists="append",
        index=False,
        chunksize=1000,
        method="multi"
    )

    logging.info(
        "Loaded %s rows into staging.%s",
        len(dataframe),
        table_name
    )

    print(f"{table_name}: {len(dataframe)} rows loaded")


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

    engine = create_warehouse_engine()

    try:
        for table in tables:
            load_table(engine, table)

    except Exception:
        logging.exception("Loading failed")
        raise

    finally:
        engine.dispose()


if __name__ == "__main__":
    main()