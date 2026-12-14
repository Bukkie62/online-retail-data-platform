
import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

# Load database credentials from .env
load_dotenv()


def test_connection(prefix):
    """Test connection to either Supabase or local PostgreSQL."""

    # Read connection settings
    username = os.getenv(f"{prefix}_DB_USER")
    password = os.getenv(f"{prefix}_DB_PASSWORD")
    host = os.getenv(f"{prefix}_DB_HOST")
    port = int(os.getenv(f"{prefix}_DB_PORT", "5432"))
    database = os.getenv(f"{prefix}_DB_NAME")

    # Check that required settings exist
    if not all([username, password, host, database]):
        print(f"\n{prefix}: CONNECTION SETTINGS INCOMPLETE")
        print("Check the corresponding values in your .env file.")
        return

    # Build database connection
    url = URL.create(
        drivername="postgresql+psycopg2",
        username=username,
        password=password,
        host=host,
        port=port,
        database=database,
    )

    engine = None

    try:
        # Supabase requires SSL; local PostgreSQL does not.
        connection_options = {"connect_timeout": 15}

        if prefix == "SOURCE":
            connection_options["sslmode"] = "require"

        engine = create_engine(
            url,
            connect_args=connection_options,
        )

        # Test the connection
        with engine.connect() as connection:
            result = connection.execute(
                text("SELECT current_database(), version()")
            )

            database_name, version = result.fetchone()

            print(f"\n{prefix}: CONNECTION SUCCESSFUL")
            print(f"Database: {database_name}")
            print(f"Version: {version.split(',')[0]}")

    except Exception as error:
        print(f"\n{prefix}: CONNECTION FAILED")
        print(f"Error type: {error.__class__.__name__}")
        print("Check the connection settings and database credentials.")

    finally:
        if engine is not None:
            engine.dispose()


if __name__ == "__main__":
    print("TESTING DATABASE CONNECTIONS")
    test_connection("SOURCE")
    test_connection("WAREHOUSE")
