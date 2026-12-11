-- =====================================================
-- File: sql/analytics/kpi_queries.sql
-- Purpose: Sample analytics queries
-- =====================================================

USE stock_market;

-- =====================================================
-- 1. Latest stock price and daily return by symbol
-- =====================================================

WITH latest_prices AS (
    SELECT
        f.symbol,
        d.full_date,
        f.close_price,
        f.adj_close,
        f.volume,
        f.daily_return_pct,
        ROW_NUMBER() OVER (
            PARTITION BY f.symbol
            ORDER BY d.full_date DESC
        ) AS row_num
    FROM fact_stock_price_daily f
    INNER JOIN dim_date d
        ON d.date_key = f.date_key
)

SELECT
    symbol,
    full_date,
    close_price,
    adj_close,
    volume,
    daily_return_pct
FROM latest_prices
WHERE row_num = 1
ORDER BY daily_return_pct DESC;

-- =====================================================
-- 2. Top gainers on latest available date
-- =====================================================

WITH latest_date AS (
    SELECT MAX(full_date) AS max_date
    FROM dim_date
    WHERE full_date IN (
        SELECT trade_date
        FROM raw_stock_prices
    )
)

SELECT
    f.symbol,
    d.full_date,
    f.close_price,
    f.daily_return_pct
FROM fact_stock_price_daily f
INNER JOIN dim_date d
    ON d.date_key = f.date_key
WHERE d.full_date = (SELECT max_date FROM latest_date)
ORDER BY f.daily_return_pct DESC;

-- =====================================================
-- 3. Average daily return by sector
-- =====================================================

SELECT
    c.sector,
    ROUND(AVG(f.daily_return_pct), 4) AS avg_daily_return_pct,
    COUNT(*) AS row_count
FROM fact_stock_price_daily f
INNER JOIN dim_company c
    ON c.symbol = f.symbol
WHERE f.daily_return_pct IS NOT NULL
GROUP BY c.sector
ORDER BY avg_daily_return_pct DESC;

-- =====================================================
-- 4. Latest financial metrics by company
-- =====================================================

WITH latest_financials AS (
    SELECT
        f.symbol,
        f.period_end_date,
        f.fiscal_period,
        f.revenue,
        f.net_income,
        f.eps,
        f.profit_margin_pct,
        f.debt_to_equity,
        ROW_NUMBER() OVER (
            PARTITION BY f.symbol
            ORDER BY f.period_end_date DESC
        ) AS row_num
    FROM fact_financials f
)

SELECT
    c.company_name,
    lf.symbol,
    lf.period_end_date,
    lf.fiscal_period,
    lf.revenue,
    lf.net_income,
    lf.eps,
    lf.profit_margin_pct,
    lf.debt_to_equity
FROM latest_financials lf
INNER JOIN dim_company c
    ON c.symbol = lf.symbol
WHERE lf.row_num = 1
ORDER BY lf.profit_margin_pct DESC;

-- =====================================================
-- 5. Company performance summary
-- Combines latest price return and latest profit margin
-- =====================================================

WITH latest_prices AS (
    SELECT
        f.symbol,
        d.full_date,
        f.close_price,
        f.daily_return_pct,
        ROW_NUMBER() OVER (
            PARTITION BY f.symbol
            ORDER BY d.full_date DESC
        ) AS row_num
    FROM fact_stock_price_daily f
    INNER JOIN dim_date d
        ON d.date_key = f.date_key
),

latest_financials AS (
    SELECT
        f.symbol,
        f.profit_margin_pct,
        f.debt_to_equity,
        ROW_NUMBER() OVER (
            PARTITION BY f.symbol
            ORDER BY f.period_end_date DESC
        ) AS row_num
    FROM fact_financials f
)

SELECT
    c.symbol,
    c.company_name,
    c.sector,
    lp.full_date AS latest_price_date,
    lp.close_price,
    lp.daily_return_pct,
    lf.profit_margin_pct,
    lf.debt_to_equity
FROM dim_company c
LEFT JOIN latest_prices lp
    ON lp.symbol = c.symbol
   AND lp.row_num = 1
LEFT JOIN latest_financials lf
    ON lf.symbol = c.symbol
   AND lf.row_num = 1
ORDER BY lp.daily_return_pct DESC;