import argparse
import os
import pandas as pd
from sqlalchemy import create_engine, text

BASE_URL = "https://github.com/DataTalksClub/nyc-tlc-data/releases/download"

DEFAULT_DB_URL = os.getenv(
    "DB_URL",
    "postgresql://admin:admin@localhost:5432/admin",
)


def ingest_month(
    taxi_type: str,
    year: int,
    month: int,
    limit: int,
    db_url: str,
):
    csv_gz_filename = f"{taxi_type}_tripdata_{year}-{month:02d}.csv.gz"
    remote_url = f"{BASE_URL}/{taxi_type}/{csv_gz_filename}"

    print(f"Fetching {remote_url} (limit={limit})...")

    df = pd.read_csv(
        remote_url,
        compression="gzip",
        nrows=limit,
        low_memory=False,
    )

    df["batch_month"] = f"{year}-{month:02d}"

    engine = create_engine(db_url)

    with engine.begin() as conn:
        conn.execute(text("CREATE SCHEMA IF NOT EXISTS raw;"))

    table_name = f"{taxi_type}_trips"

    print(f"Loading {len(df)} rows into raw.{table_name}...")

    df.to_sql(
        name=table_name,
        con=engine,
        schema="raw",
        if_exists="append",
        index=False,
        chunksize=10_000,
    )

    engine.dispose()

    print(
        f"✓ Successfully loaded {len(df)} rows "
        f"into raw.{table_name} for batch {year}-{month:02d}"
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Lightweight NYC Taxi Data Ingestion Script"
    )

    parser.add_argument(
        "--taxi",
        default="yellow",
        help="Taxi type (yellow, green, fhv, etc.)",
    )

    parser.add_argument(
        "--year",
        type=int,
        default=2020,
        help="Trip year",
    )

    parser.add_argument(
        "--month",
        type=int,
        default=1,
        help="Trip month (1-12)",
    )

    parser.add_argument(
        "--limit",
        type=int,
        default=100,
        help="Maximum rows to ingest",
    )

    parser.add_argument(
        "--db-url",
        default=DEFAULT_DB_URL,
        help="PostgreSQL connection URL",
    )

    args = parser.parse_args()

    ingest_month(
        taxi_type=args.taxi,
        year=args.year,
        month=args.month,
        limit=args.limit,
        db_url=args.db_url,
    )