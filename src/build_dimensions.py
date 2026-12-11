# =====================================================
# File: src/build_dimensions.py
# Purpose: Load dimension tables from sample CSV files
# =====================================================

import pandas as pd
from sqlalchemy import text

from config import SAMPLE_DATA_DIR
from db import get_engine

COMPANY_FILE = SAMPLE_DATA_DIR / "dim_company.csv"
DATE_FILE = SAMPLE_DATA_DIR / "dim_date.csv"


def clear_dimensions_and_facts(engine):
    """
    Clear dimension and fact tables before rebuilding.

    Foreign key checks are disabled temporarily because
    fact tables reference dimension tables.
    """
    with engine.begin() as conn:
        conn.execute(text("SET FOREIGN_KEY_CHECKS = 0"))

        conn.execute(text("DELETE FROM fact_stock_price_daily"))
        conn.execute(text("DELETE FROM fact_financials"))
        conn.execute(text("DELETE FROM dim_company"))
        conn.execute(text("DELETE FROM dim_date"))

        conn.execute(text("SET FOREIGN_KEY_CHECKS = 1"))

    print("Cleared dimension and fact tables.")


def load_dim_company(engine):
    """
    Load company dimension CSV into dim_company.
    """
    if not COMPANY_FILE.exists():
        raise FileNotFoundError(f"File not found: {COMPANY_FILE}")

    df = pd.read_csv(
        COMPANY_FILE,
        parse_dates=["loaded_at", "updated_at"]
    )

    df.to_sql(
        name="dim_company",
        con=engine,
        if_exists="append",
        index=False
    )

    print(f"Loaded dim_company rows: {len(df)}")


def load_dim_date(engine):
    """
    Load date dimension CSV into dim_date.
    """
    if not DATE_FILE.exists():
        raise FileNotFoundError(f"File not found: {DATE_FILE}")

    df = pd.read_csv(
        DATE_FILE,
        parse_dates=["full_date"]
    )

    df.to_sql(
        name="dim_date",
        con=engine,
        if_exists="append",
        index=False
    )

    print(f"Loaded dim_date rows: {len(df)}")


def main():
    engine = get_engine()

    clear_dimensions_and_facts(engine)
    load_dim_company(engine)
    load_dim_date(engine)

    print("Dimension build completed.")


if __name__ == "__main__":
    main()