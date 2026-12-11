-- =====================================================
-- File: sql/procedures/sp_build_fact_stock_price_daily.sql
-- Purpose: Build fact_stock_price_daily from raw_stock_prices
-- Calculates daily, 7-day, and 30-day returns
-- =====================================================

USE stock_market;

DROP PROCEDURE IF EXISTS sp_build_fact_stock_price_daily;

DELIMITER //

CREATE PROCEDURE sp_build_fact_stock_price_daily()
BEGIN

    -- Clear existing fact rows
    DELETE FROM fact_stock_price_daily;

    INSERT INTO fact_stock_price_daily (
        symbol,
        date_key,
        open_price,
        high_price,
        low_price,
        close_price,
        adj_close,
        volume,
        daily_return_pct,
        return_7d_pct,
        return_30d_pct,
        created_at
    )
    SELECT
        p.symbol,
        d.date_key,
        p.open_price,
        p.high_price,
        p.low_price,
        p.close_price,
        p.adj_close,
        p.volume,

        -- Daily return percentage
        CASE
            WHEN p.prev_adj_close IS NULL OR p.prev_adj_close = 0 THEN NULL
            ELSE ROUND((p.adj_close - p.prev_adj_close) / p.prev_adj_close * 100, 4)
        END AS daily_return_pct,

        -- 7-day return percentage
        CASE
            WHEN p.prev_adj_close_7d IS NULL OR p.prev_adj_close_7d = 0 THEN NULL
            ELSE ROUND((p.adj_close - p.prev_adj_close_7d) / p.prev_adj_close_7d * 100, 4)
        END AS return_7d_pct,

        -- 30-day return percentage
        CASE
            WHEN p.prev_adj_close_30d IS NULL OR p.prev_adj_close_30d = 0 THEN NULL
            ELSE ROUND((p.adj_close - p.prev_adj_close_30d) / p.prev_adj_close_30d * 100, 4)
        END AS return_30d_pct,

        NOW()

    FROM (
        SELECT
            symbol,
            trade_date,
            open_price,
            high_price,
            low_price,
            close_price,
            COALESCE(adj_close, close_price) AS adj_close,
            volume,

            LAG(COALESCE(adj_close, close_price)) OVER (
                PARTITION BY symbol
                ORDER BY trade_date
            ) AS prev_adj_close,

            LAG(COALESCE(adj_close, close_price), 7) OVER (
                PARTITION BY symbol
                ORDER BY trade_date
            ) AS prev_adj_close_7d,

            LAG(COALESCE(adj_close, close_price), 30) OVER (
                PARTITION BY symbol
                ORDER BY trade_date
            ) AS prev_adj_close_30d

        FROM raw_stock_prices
        WHERE symbol IS NOT NULL
          AND trade_date IS NOT NULL
    ) p

    INNER JOIN dim_date d
        ON d.full_date = p.trade_date;

END //

DELIMITER ;
