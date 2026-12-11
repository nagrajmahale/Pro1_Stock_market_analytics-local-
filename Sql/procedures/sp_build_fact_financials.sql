-- =====================================================
-- File: sql/procedures/sp_build_fact_financials.sql
-- Purpose: Build fact_financials from raw_financials
-- Calculates profit margin and debt-to-equity
-- =====================================================

USE stock_market;

DROP PROCEDURE IF EXISTS sp_build_fact_financials;

DELIMITER //

CREATE PROCEDURE sp_build_fact_financials()
BEGIN

    -- Clear existing fact rows
    DELETE FROM fact_financials;

    INSERT INTO fact_financials (
        symbol,
        period_end_date,
        fiscal_period,
        revenue,
        net_income,
        eps,
        profit_margin_pct,
        debt_to_equity,
        created_at
    )
    SELECT
        r.symbol,
        r.period_end_date,
        r.fiscal_period,
        r.revenue,
        r.net_income,
        r.eps,

        -- Profit margin percentage
        CASE
            WHEN r.revenue IS NULL OR r.revenue = 0 THEN NULL
            WHEN r.net_income IS NULL THEN NULL
            ELSE ROUND(r.net_income / r.revenue * 100, 2)
        END AS profit_margin_pct,

        -- Debt to equity ratio
        -- Equity = total_assets - total_liabilities
        CASE
            WHEN r.total_assets IS NULL THEN NULL
            WHEN r.total_liabilities IS NULL THEN NULL
            WHEN (r.total_assets - r.total_liabilities) = 0 THEN NULL
            ELSE ROUND(r.total_liabilities / (r.total_assets - r.total_liabilities), 2)
        END AS debt_to_equity,

        NOW()

    FROM (
        SELECT
            raw_financial_id,
            symbol,
            period_end_date,
            fiscal_period,
            revenue,
            net_income,
            eps,
            total_assets,
            total_liabilities,
            loaded_at,
            ROW_NUMBER() OVER (
                PARTITION BY symbol, period_end_date
                ORDER BY loaded_at DESC, raw_financial_id DESC
            ) AS row_num
        FROM raw_financials
        WHERE symbol IS NOT NULL
          AND period_end_date IS NOT NULL
    ) r

    WHERE r.row_num = 1;

END //

DELIMITER ;
