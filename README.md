## Pro1_Stock_market_analytics-local

# pipeline steps

1. Extract / Pull data
   - company CSV
   - stock price CSV
   - financial CSV

2. Load raw data
   - CSV -> MySQL raw_stock_prices
   - CSV -> MySQL raw_financials

3. Build dimensions
   - dim_company
   - dim_date

4. Transform facts in SQL
   - fact_stock_price_daily
   - fact_financials
   - calculate returns

5. Data quality checks
   - duplicates
   - nulls
   - negative price/volume
   - missing FK keys

6. KPI queries
   - daily returns
   - top performers
   - financial ratios
