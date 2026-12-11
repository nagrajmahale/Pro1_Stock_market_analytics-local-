# =====================================================
# File: src/quality_checks.py
# Purpose: Run basic data quality checks
# =====================================================

from sqlalchemy import text

from db import get_engine


DATA_QUALITY_CHECKS = [
    (
        "Duplicate raw stock prices",
        """
        SELECT symbol, trade_date, COUNT(*) AS duplicate_count
        FROM raw_stock_prices
        GROUP BY symbol, trade_date
        HAVING COUNT(*) > 1
        """
    ),
    (
        "Missing required stock price columns",
        """
        SELECT *
        FROM raw_stock_prices
        WHERE symbol IS NULL
           OR trade_date IS NULL
           OR close_price IS NULL
        """
    ),
    (
        "Negative stock price values",
        """
        SELECT *
        FROM raw_stock_prices
        WHERE open_price < 0
           OR high_price < 0
           OR low_price < 0
           OR close_price < 0
           OR adj_close < 0
           OR volume < 0
        """
    ),
    (
        "Invalid high/low price relation",
        """
        SELECT *
        FROM raw_stock_prices
        WHERE low_price > high_price
        """
    ),
    (
        "Stock price dates missing from dim_date",
        """
        SELECT DISTINCT r.trade_date
        FROM raw_stock_prices r
        LEFT JOIN dim_date d
            ON d.full_date = r.trade_date
        WHERE d.date_key IS NULL
        """
    ),
    (
        "Duplicate raw financial records",
        """
        SELECT symbol, period_end_date, COUNT(*) AS duplicate_count
        FROM raw_financials
        GROUP BY symbol, period_end_date
        HAVING COUNT(*) > 1
        """
    ),
    (
        "Missing required financial columns",
        """
        SELECT *
        FROM raw_financials
        WHERE symbol IS NULL
           OR period_end_date IS NULL
           OR revenue IS NULL
           OR net_income IS NULL
        """
    ),
    (
        "Negative revenue values",
        """
        SELECT *
        FROM raw_financials
        WHERE revenue < 0
        """
    ),
]


def run_data_quality_checks(engine):
    """
    Run all data quality checks.
    Each query should return zero rows if data is clean.
    """
    failed = False

    with engine.connect() as conn:
        for check_name, query in DATA_QUALITY_CHECKS:
            rows = conn.execute(text(query)).fetchall()

            if rows:
                failed = True
                print(f"Failed check: {check_name}")
                print(f"Issue rows: {len(rows)}")

    return failed


def check_fact_tables_not_empty(engine):
    """
    Fact tables should contain rows after transformation.
    """
    failed = False

    tables = [
        "fact_stock_price_daily",
        "fact_financials",
    ]

    with engine.connect() as conn:
        for table_name in tables:
            row_count = conn.execute(
                text(f"SELECT COUNT(*) FROM {table_name}")
            ).scalar()

            if row_count == 0:
                failed = True
                print(f"Failed check: {table_name} is empty")
            else:
                print(f"{table_name} row count: {row_count}")

    return failed


def main():
    engine = get_engine()

    dq_failed = run_data_quality_checks(engine)
    fact_failed = check_fact_tables_not_empty(engine)

    if dq_failed or fact_failed:
        raise ValueError("Data quality checks failed.")

    print("All data quality checks passed.")


if __name__ == "__main__":
    main()