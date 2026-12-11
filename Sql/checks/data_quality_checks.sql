-- =====================================================
-- File: sql/checks/data_quality_checks.sql
-- Purpose: Data quality checks
-- All queries should return 0 rows if data is clean
-- =====================================================

USE stock_market;

-- =====================================================
-- 1. Duplicate stock price records
-- =====================================================

SELECT
    symbol,
    trade_date,
    COUNT(*) AS duplicate_count
FROM raw_stock_prices
GROUP BY
    symbol,
    trade_date
HAVING COUNT(*) > 1;

-- =====================================================
-- 2. Missing required stock price columns
-- =====================================================

SELECT *
FROM raw_stock_prices
WHERE symbol IS NULL
   OR trade_date IS NULL
   OR close_price IS NULL;

-- =====================================================
-- 3. Invalid stock price values
-- =====================================================

SELECT *
FROM raw_stock_prices
WHERE open_price < 0
   OR high_price < 0
   OR low_price < 0
   OR close_price < 0
   OR adj_close < 0
   OR volume < 0;

-- =====================================================
-- 4. Invalid high/low price relation
-- =====================================================

SELECT *
FROM raw_stock_prices
WHERE low_price > high_price;

-- =====================================================
-- 5. Stock price dates missing from dim_date
-- =====================================================

SELECT DISTINCT
    r.trade_date
FROM raw_stock_prices r
LEFT JOIN dim_date d
    ON d.full_date = r.trade_date
WHERE d.date_key IS NULL;

-- =====================================================
-- 6. Duplicate financial records
-- =====================================================

SELECT
    symbol,
    period_end_date,
    COUNT(*) AS duplicate_count
FROM raw_financials
GROUP BY
    symbol,
    period_end_date
HAVING COUNT(*) > 1;

-- =====================================================
-- 7. Missing required financial columns
-- =====================================================

SELECT *
FROM raw_financials
WHERE symbol IS NULL
   OR period_end_date IS NULL
   OR revenue IS NULL
   OR net_income IS NULL;

-- =====================================================
-- 8. Negative revenue check
-- =====================================================

SELECT *
FROM raw_financials
WHERE revenue < 0;

-- =====================================================
-- 9. Fact stock prices without valid company
-- This should return 0 rows because FK exists
-- =====================================================

SELECT DISTINCT
    f.symbol
FROM fact_stock_price_daily f
LEFT JOIN dim_company c
    ON c.symbol = f.symbol
WHERE c.symbol IS NULL;

-- =====================================================
-- 10. Fact stock prices without valid date
-- This should return 0 rows because FK exists
-- =====================================================

SELECT DISTINCT
    f.date_key
FROM fact_stock_price_daily f
LEFT JOIN dim_date d
    ON d.date_key = f.date_key
WHERE d.date_key IS NULL;
