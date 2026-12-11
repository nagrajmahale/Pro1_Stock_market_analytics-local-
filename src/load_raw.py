# =====================================================
# File: src/load_raw.py
# Purpose: Load sample CSV files into raw MySQL tables
# =====================================================

import pandas as pd
from sqlalchemy import text

from config import SAMPLE_DATA_DIR
from db import get_engine

RAW_STOCK_FILE = SAMPLE_DATA_DIR / "raw_stock_prices.csv"
RAW_FINANCIAL_FILE = SAMPLE_DATA_DIR / "raw_financials.csv"


def clear_raw_tables(engine):
    """
    Remove old raw data before loading new sample data.
    """
    with engine.begin() as conn:
        conn.execute(text("DELETE FROM raw_stock_prices"))
        conn.execute(text("DELETE FROM raw_financials"))

    print("Cleared raw tables.")


def load_raw_stock_prices(engine):
    """
    Load raw stock price CSV into raw_stock_prices table.
    """
    if not RAW_STOCK_FILE.exists():
        raise FileNotFoundError(f"File not found: {RAW_STOCK_FILE}")

    df = pd.read_csv(
        RAW_STOCK_FILE,
        parse_dates=["trade_date", "loaded_at"]
    )

    df.to_sql(
        name="raw_stock_prices",
        con=engine,
        if_exists="append",
        index=False
    )

    print(f"Loaded raw_stock_prices rows: {len(df)}")


def load_raw_financials(engine):
    """
    Load raw financial CSV into raw_financials table.
    """
    if not RAW_FINANCIAL_FILE.exists():
        raise FileNotFoundError(f"File not found: {RAW_FINANCIAL_FILE}")

    df = pd.read_csv(
        RAW_FINANCIAL_FILE,
        parse_dates=["period_end_date", "loaded_at"]
    )

    df.to_sql(
        name="raw_financials",
        con=engine,
        if_exists="append",
        index=False
    )

    print(f"Loaded raw_financials rows: {len(df)}")


def main():
    engine = get_engine()

    clear_raw_tables(engine)
    load_raw_stock_prices(engine)
    load_raw_financials(engine)

    print("Raw data load completed.")


if __name__ == "__main__":
    main()