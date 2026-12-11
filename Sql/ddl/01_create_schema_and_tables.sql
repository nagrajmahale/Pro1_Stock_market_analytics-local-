-- =====================================================
-- File: sql/ddl/01_create_schema_and_tables.sql
-- Purpose: Create stock market local pipeline database
-- =====================================================

CREATE DATABASE IF NOT EXISTS stock_market

USE stock_market;

-- =====================================================
-- Drop tables in safe order
-- =====================================================

DROP TABLE IF EXISTS fact_stock_price_daily;
DROP TABLE IF EXISTS fact_financials;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_company;
DROP TABLE IF EXISTS raw_stock_prices;
DROP TABLE IF EXISTS raw_financials;

-- =====================================================
-- Raw stock prices
-- This table stores data exactly as loaded from CSV
-- =====================================================

CREATE TABLE raw_stock_prices (
    raw_price_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    symbol VARCHAR(10) NOT NULL,
    trade_date DATE NOT NULL,
    open_price DECIMAL(18, 4),
    high_price DECIMAL(18, 4),
    low_price DECIMAL(18, 4),
    close_price DECIMAL(18, 4),
    adj_close DECIMAL(18, 4),
    volume BIGINT,
    source_file VARCHAR(255),
    loaded_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (raw_price_id),
    INDEX idx_raw_stock_prices_symbol_date (symbol, trade_date)
);

-- =====================================================
-- Raw financials
-- This table stores financial data exactly as loaded
-- =====================================================

CREATE TABLE raw_financials (
    raw_financial_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    symbol VARCHAR(10) NOT NULL,
    period_end_date DATE NOT NULL,
    fiscal_period VARCHAR(20),
    revenue DECIMAL(18, 2),
    net_income DECIMAL(18, 2),
    eps DECIMAL(18, 4),
    total_assets DECIMAL(18, 2),
    total_liabilities DECIMAL(18, 2),
    source_file VARCHAR(255),
    loaded_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (raw_financial_id),
    INDEX idx_raw_financials_symbol_period (symbol, period_end_date)
);

-- =====================================================
-- Company dimension
-- Symbol is the primary key.
-- No separate symbol table is needed.
-- =====================================================

CREATE TABLE dim_company (
    symbol VARCHAR(10) NOT NULL,
    company_name VARCHAR(255),
    sector VARCHAR(100),
    industry VARCHAR(255),
    country VARCHAR(100),
    is_active TINYINT(1) DEFAULT 1,
    loaded_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (symbol)
);

-- =====================================================
-- Date dimension
-- date_key format: YYYYMMDD
-- =====================================================

CREATE TABLE dim_date (
    date_key INT NOT NULL,
    full_date DATE NOT NULL,
    year SMALLINT,
    quarter TINYINT,
    month_number TINYINT,
    month_name VARCHAR(20),
    week_number TINYINT,
    day_name VARCHAR(20),
    is_weekend TINYINT(1),
    PRIMARY KEY (date_key),
    UNIQUE KEY uq_dim_date_full_date (full_date)
);

-- =====================================================
-- Fact stock price daily
-- Cleaned stock prices with calculated returns
-- =====================================================

CREATE TABLE fact_stock_price_daily (
    stock_price_key BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    symbol VARCHAR(10) NOT NULL,
    date_key INT NOT NULL,
    open_price DECIMAL(18, 4),
    high_price DECIMAL(18, 4),
    low_price DECIMAL(18, 4),
    close_price DECIMAL(18, 4),
    adj_close DECIMAL(18, 4),
    volume BIGINT,
    daily_return_pct DECIMAL(10, 4),
    return_7d_pct DECIMAL(10, 4),
    return_30d_pct DECIMAL(10, 4),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (stock_price_key),
    UNIQUE KEY uq_fact_stock_symbol_date (symbol, date_key),
    CONSTRAINT fk_fact_stock_symbol
        FOREIGN KEY (symbol)
        REFERENCES dim_company (symbol),
    CONSTRAINT fk_fact_stock_date
        FOREIGN KEY (date_key)
        REFERENCES dim_date (date_key)
) ;

-- =====================================================
-- Fact financials
-- Cleaned financial metrics with calculated ratios
-- =====================================================

CREATE TABLE fact_financials (
    financial_key BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    symbol VARCHAR(10) NOT NULL,
    period_end_date DATE NOT NULL,
    fiscal_period VARCHAR(20),
    revenue DECIMAL(18, 2),
    net_income DECIMAL(18, 2),
    eps DECIMAL(18, 4),
    profit_margin_pct DECIMAL(10, 2),
    debt_to_equity DECIMAL(10, 2),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (financial_key),
    UNIQUE KEY uq_fact_financials_symbol_period (symbol, period_end_date),
    CONSTRAINT fk_fact_financials_symbol
        FOREIGN KEY (symbol)
        REFERENCES dim_company (symbol)
);