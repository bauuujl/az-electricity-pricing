-- 03_clean_model.sql  (PostgreSQL)
-- build the clean tables. Run 01_load.sql first.

-- ---------------------------------------------------------------------
-- Cleaning the table
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS dim_weather_month;

CREATE TABLE dim_weather_month AS
SELECT 	to_date(cdd.yyyymm, 'YYYYMM') AS month_start,
		cdd.value::numeric 	AS cdd,
		tavg.value::numeric AS avg_temp_f
FROM stg_noaa_cdd cdd
JOIN stg_noaa_tavg tavg
	ON tavg.yyyymm = cdd.yyyymm;
	
ALTER TABLE dim_weather_month ADD PRIMARY KEY (month_start);

--

DROP TABLE IF EXISTS fact_state_month;

CREATE TABLE fact_state_month AS
	SELECT 	make_date(year::int, month::int, 1) AS month_start,
			state,
			data_status,
			'Residential'						AS sector,
			ROUND(res_revenue::numeric, 2)		AS revenue_k,
			ROUND(res_sales::numeric, 2)		AS sales_mwh,
			res_customers::int					AS customers,
			ROUND(res_price::numeric, 2)		AS price_cents
FROM stg_state_raw
WHERE year ~ '^\d{4}$'

UNION ALL
SELECT 	make_date(year::int, month::int, 1), state, data_status, 'Commercial',
		ROUND(com_revenue::numeric, 2), ROUND(com_sales::numeric, 2),
		com_customers::int, ROUND(com_price::numeric, 2)
FROM stg_state_raw
WHERE year ~ '^\d{4}$'

UNION ALL
SELECT make_date(year::int, month::int, 1), state, data_status, 'Industrial',
		ROUND(ind_revenue::numeric, 2), ROUND(ind_sales::numeric, 2),
		ind_customers::int, ROUND(ind_price::numeric, 2)
FROM stg_state_raw
WHERE year ~ '^\d{4}$'

UNION ALL
SELECT make_date(year::int, month::int, 1), state, data_status, 'Transportation',
		ROUND(trans_revenue::numeric, 2), ROUND(trans_sales::numeric, 2),
		trans_customers::int, ROUND(trans_price::numeric, 2)
FROM stg_state_raw
WHERE year ~ '^\d{4}$';

ALTER TABLE fact_state_month ADD PRIMARY KEY(month_start, state, sector);

SELECT COUNT(*), COUNT(DISTINCT state), MIN(month_start), MAX(month_start)
FROM fact_state_month; 
-- Expected values: 41,208, 51, 2010-01-01, 2026-10-01

SELECT * FROM fact_state_month
WHERE state = 'AZ' AND month_start = '2025-07-01'
ORDER BY sector


