## Pro1_Stock_market_analytics-local

Folder Hierarchy
│
├── data/
│   └── sample/
│       ├── raw_stock_prices.csv
│       ├── raw_financials.csv
│       ├── dim_company.csv
│       ├── dim_date.csv
│       ├── fact_stock_price_daily.csv
│       └── fact_financials.csv
│
├
└── sql/
    ├── ddl/
    │   ├── 01_create_schema_and_tables.sql         
    │   ├── 02_create_trigger.sql      
    ├── procedures/
         ├── sp_fact_stock_price_daily.sql                    └── sp_build_fact_financials.sql   
    ├── checks/
    │   └── data_quality_checks.sql
    └── analytics/
        └── kpi_queries.sql             

├── src/
│   ├── config.py
│   ├── db.py
│   ├── load_raw.py
│   ├── build_dimensions.py
│   ├── transform_facts.py
│   ├── quality_checks.py
│   └── run_pipeline.py
│
├── .env
├── .env.example
├── requirements.txt
└── README.md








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
