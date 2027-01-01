-- 01_load.sql  (PostgreSQL)
-- load the raw files into staging tables.

DROP TABLE IF EXISTS staging_example;   -- old practice table
DROP TABLE IF EXISTS noaa_cdd;          -- old names from an earlier run
DROP TABLE IF EXISTS noaa_tavg;
DROP TABLE IF EXISTS stg_utility_raw;
DROP TABLE IF EXISTS stg_state_raw;
DROP TABLE IF EXISTS stg_noaa_cdd;
DROP TABLE IF EXISTS stg_noaa_tavg;

-- 3.1 Utility-level monthly files: 7 files, 22 columns each.
CREATE TABLE stg_utility_raw (
    year            TEXT,
    month           TEXT,
    utility_number  TEXT,   -- 0 = state adjustment, 88888 = state / U.S. total
    utility_name    TEXT,
    state           TEXT,
    ownership       TEXT,
    data_status     TEXT,   -- Final 
	-- revenue = thousand dollars, sales = megawatthours, customers = count
    res_revenue     TEXT, res_sales   TEXT, res_customers   TEXT,   -- Residential
    com_revenue     TEXT, com_sales   TEXT, com_customers   TEXT,   -- Commercial
    ind_revenue     TEXT, ind_sales   TEXT, ind_customers   TEXT,   -- Industrial
    trans_revenue   TEXT, trans_sales TEXT, trans_customers TEXT,   -- Transportation
    total_revenue   TEXT, total_sales TEXT, total_customers TEXT,   -- Total
    source_file     TEXT    -- which file the row came from
);

-- For each file: COPY fills the 22 file columns (in the file's order),
-- then UPDATE labels the new rows with the file name.
COPY stg_utility_raw (year, month, utility_number, utility_name, state, ownership, data_status,
                      res_revenue,   res_sales,   res_customers,
                      com_revenue,   com_sales,   com_customers,
                      ind_revenue,   ind_sales,   ind_customers,
                      trans_revenue, trans_sales, trans_customers,
                      total_revenue, total_sales, total_customers)
FROM 'C:/Users/Public/az_electricity/retail_sales_2020.csv'
WITH (FORMAT csv);
UPDATE stg_utility_raw SET source_file = 'retail_sales_2020.csv' WHERE source_file IS NULL;

COPY stg_utility_raw (year, month, utility_number, utility_name, state, ownership, data_status,
                      res_revenue,   res_sales,   res_customers,
                      com_revenue,   com_sales,   com_customers,
                      ind_revenue,   ind_sales,   ind_customers,
                      trans_revenue, trans_sales, trans_customers,
                      total_revenue, total_sales, total_customers)
FROM 'C:/Users/Public/az_electricity/sales_ult_cust_2021.csv'
WITH (FORMAT csv);
UPDATE stg_utility_raw SET source_file = 'sales_ult_cust_2021.csv' WHERE source_file IS NULL;

COPY stg_utility_raw (year, month, utility_number, utility_name, state, ownership, data_status,
                      res_revenue,   res_sales,   res_customers,
                      com_revenue,   com_sales,   com_customers,
                      ind_revenue,   ind_sales,   ind_customers,
                      trans_revenue, trans_sales, trans_customers,
                      total_revenue, total_sales, total_customers)
FROM 'C:/Users/Public/az_electricity/sales_ult_cust_2022.csv'
WITH (FORMAT csv);
UPDATE stg_utility_raw SET source_file = 'sales_ult_cust_2022.csv' WHERE source_file IS NULL;

COPY stg_utility_raw (year, month, utility_number, utility_name, state, ownership, data_status,
                      res_revenue,   res_sales,   res_customers,
                      com_revenue,   com_sales,   com_customers,
                      ind_revenue,   ind_sales,   ind_customers,
                      trans_revenue, trans_sales, trans_customers,
                      total_revenue, total_sales, total_customers)
FROM 'C:/Users/Public/az_electricity/sales_ult_cust_2023.csv'
WITH (FORMAT csv);
UPDATE stg_utility_raw SET source_file = 'sales_ult_cust_2023.csv' WHERE source_file IS NULL;

COPY stg_utility_raw (year, month, utility_number, utility_name, state, ownership, data_status,
                      res_revenue,   res_sales,   res_customers,
                      com_revenue,   com_sales,   com_customers,
                      ind_revenue,   ind_sales,   ind_customers,
                      trans_revenue, trans_sales, trans_customers,
                      total_revenue, total_sales, total_customers)
FROM 'C:/Users/Public/az_electricity/sales_ult_cust_2024.csv'
WITH (FORMAT csv);
UPDATE stg_utility_raw SET source_file = 'sales_ult_cust_2024.csv' WHERE source_file IS NULL;

COPY stg_utility_raw (year, month, utility_number, utility_name, state, ownership, data_status,
                      res_revenue,   res_sales,   res_customers,
                      com_revenue,   com_sales,   com_customers,
                      ind_revenue,   ind_sales,   ind_customers,
                      trans_revenue, trans_sales, trans_customers,
                      total_revenue, total_sales, total_customers)
FROM 'C:/Users/Public/az_electricity/sales_ult_cust_2025.csv'
WITH (FORMAT csv);
UPDATE stg_utility_raw SET source_file = 'sales_ult_cust_2025.csv' WHERE source_file IS NULL;

COPY stg_utility_raw (year, month, utility_number, utility_name, state, ownership, data_status,
                      res_revenue,   res_sales,   res_customers,
                      com_revenue,   com_sales,   com_customers,
                      ind_revenue,   ind_sales,   ind_customers,
                      trans_revenue, trans_sales, trans_customers,
                      total_revenue, total_sales, total_customers)
FROM 'C:/Users/Public/az_electricity/sales_ult_cust_2026.csv'
WITH (FORMAT csv);
UPDATE stg_utility_raw SET source_file = 'sales_ult_cust_2026.csv' WHERE source_file IS NULL;

-- State-level monthly file: 24 columns
-- the file has exactly these 24 columns, in this order)
CREATE TABLE stg_state_raw (
    year            TEXT,
    month           TEXT,
    state           TEXT,
    data_status     TEXT,
    -- revenue = thousand dollars, sales = megawatthours, customers = count,
    -- price = cents per kWh
    res_revenue   TEXT, res_sales   TEXT, res_customers   TEXT, res_price   TEXT,
    com_revenue   TEXT, com_sales   TEXT, com_customers   TEXT, com_price   TEXT,
    ind_revenue   TEXT, ind_sales   TEXT, ind_customers   TEXT, ind_price   TEXT,
    trans_revenue TEXT, trans_sales TEXT, trans_customers TEXT, trans_price TEXT,
    total_revenue TEXT, total_sales TEXT, total_customers TEXT, total_price TEXT
);

COPY stg_state_raw
FROM 'C:/Users/Public/az_electricity/sales_revenue_monthly_states.csv'
WITH (FORMAT csv);

-- NOAA weather files: 2 columns (YYYYMM, value)
-- HEADER n skips n lines: 2 in the CDD file, 3 in the temperature file.
CREATE TABLE stg_noaa_cdd  (yyyymm TEXT, value TEXT);
CREATE TABLE stg_noaa_tavg (yyyymm TEXT, value TEXT);

COPY stg_noaa_cdd
FROM 'C:/Users/Public/az_electricity/noaa_cdd.csv'
WITH (FORMAT csv, HEADER 2);

COPY stg_noaa_tavg
FROM 'C:/Users/Public/az_electricity/noaa_tavg.csv'
WITH (FORMAT csv, HEADER 3);

-- Rows per utility file. Expected values: 8,476 / 8,224 / 8,289 / 8,380 / 8,819 / 8,912 / 7,158
SELECT source_file, COUNT(*) AS row_count
FROM stg_utility_raw
GROUP BY source_file
ORDER BY source_file;

-- Rows per table. Expected values: 58,258 / 10,306 / 203 / 203
SELECT 'stg_utility_raw' AS table_name, COUNT(*) AS row_count FROM stg_utility_raw
UNION ALL
SELECT 'stg_state_raw',  COUNT(*) FROM stg_state_raw
UNION ALL
SELECT 'stg_noaa_cdd',   COUNT(*) FROM stg_noaa_cdd
UNION ALL
SELECT 'stg_noaa_tavg',  COUNT(*) FROM stg_noaa_tavg;

-- NOAA months. Expected values: 201001 to 202611 in both tables.
SELECT 'stg_noaa_cdd' AS table_name, MIN(yyyymm) AS first_month, MAX(yyyymm) AS last_month FROM stg_noaa_cdd
UNION ALL
SELECT 'stg_noaa_tavg', MIN(yyyymm), MAX(yyyymm) FROM stg_noaa_tavg;

