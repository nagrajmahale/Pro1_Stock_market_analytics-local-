# =====================================================
# File: src/transform_facts.py
# Purpose: Call MySQL stored procedures to build fact tables
# =====================================================

from sqlalchemy import text

from db import get_engine


def build_fact_stock_price_daily(engine):
    """
    Build fact_stock_price_daily using stored procedure.
    """
    with engine.begin() as conn:
        conn.execute(text("CALL sp_build_fact_stock_price_daily()"))

    print("Built fact_stock_price_daily.")


def build_fact_financials(engine):
    """
    Build fact_financials using stored procedure.
    """
    with engine.begin() as conn:
        conn.execute(text("CALL sp_build_fact_financials()"))

    print("Built fact_financials.")


def main():
    engine = get_engine()

    build_fact_stock_price_daily(engine)
    build_fact_financials(engine)

    print("Fact transformation completed.")


if __name__ == "__main__":
    main()