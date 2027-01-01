-- 02_profiling.sql  (PostgreSQL)
-- profile the raw data. Run 01_load.sql first.

-- ---------------------------------------------------------------------
-- How many rows aren't data?
-- ---------------------------------------------------------------------

-- See the non-data rows in one file (filter for them; row order
-- isn't guaranteed without ORDER BY). Parentheses: AND runs before OR.
SELECT year, month, utility_number, utility_name
FROM stg_utility_raw
WHERE source_file = 'sales_ult_cust_2021.csv'
  AND (year IS NULL OR year !~ '^\d{4}$');

-- Result: 4 rows: 'UTILITY CHARATERISTICS', NULL, 'Year', and the footnote

-- Count them in the whole utility table.
SELECT COUNT(*) AS non_data_rows
FROM stg_utility_raw
WHERE year IS NULL OR year !~ '^\d{4}$';
-- Result: 28

-- Confirm 4 per file.
SELECT source_file, COUNT(*) AS non_data_rows
FROM stg_utility_raw
WHERE year IS NULL OR year !~ '^\d{4}$'
GROUP BY source_file
ORDER BY source_file;
-- Result: 7 files x 4 (3 header rows + 1 footnote)

-- State table.
SELECT COUNT(*) AS non_data_rows
FROM stg_state_raw
WHERE year IS NULL OR year !~ '^\d{4}$';
-- Result: 4

-- 28 non-data rows in stg_utility_raw (4 per file x 7 files)
-- and 4 in stg_state_raw.

-- ---------------------------------------------------------------------
-- Rows that aren't utilities (utility number 0 and 88888).
-- ---------------------------------------------------------------------

-- Names by year (utility_number is text, so the numbers are in quotes;
-- "year ~ '^\d{4}$'" skips header/footnote rows).
SELECT year,
       utility_number,
       utility_name,
       COUNT(*) AS row_count
FROM stg_utility_raw
WHERE utility_number IN ('0', '88888')
  AND year ~ '^\d{4}$'
GROUP BY year, utility_number, utility_name
ORDER BY utility_number, utility_name, year;
-- Result: 21 rows
--   0      'Adjustment 2020/2021'  ->  'State Adjustment 2022' ... '2026'
--   88888  'Total EPM' (2020-21)   ->  'State Total' (2022-26)
--   88888  'US Total EPM' (2020-21) -> 'US Total' (2022-26)
--   612 rows = 51 states x 12 months; 510 in 2026 (10 months); US: 12 (10)

-- Which 88888 rows are state totals vs. the national total?
SELECT utility_name,
       string_agg(DISTINCT state, ', ' ORDER BY state) AS states
FROM stg_utility_raw
WHERE utility_number = '88888'
GROUP BY utility_name;
-- Result: 'State Total' / 'Total EPM' for all 51 states; 'US Total' /
--         'US Total EPM' only for 'US'.

-- 0 = EIA's adjustment row per state; 88888 = state and U.S.
--     totals. The names change in 2022, so filter
--     on utility_number and not utility_name. Keeping 88888 rows would
--     double every total.

SELECT utility_number,
       COUNT(DISTINCT utility_name)             AS n_names,
       string_agg(DISTINCT utility_name, ' | ') AS names
FROM stg_utility_raw
WHERE state = 'AZ' AND year ~ '^\d{4}$'
GROUP BY utility_number
HAVING COUNT(DISTINCT utility_name) > 1;

-- 3 AZ utilitilies have more than one name.
-- Therefore, it is better to join on utility_number and not utility_name

-- ---------------------------------------------------------------------
-- Which values are not numbers?
-- ---------------------------------------------------------------------

SELECT res_revenue, COUNT(*) AS row_count
FROM stg_utility_raw
WHERE state = 'AZ'
  AND year ~ '^\d{4}$'
  AND res_revenue !~ '^-?(\d+(\.\d*)?|\.\d+)(E-?\d+)?$'
GROUP BY res_revenue;
-- Rows with (.) — 6

SELECT year, month, utility_name, ownership,
       res_revenue, res_sales, res_customers
FROM stg_utility_raw
WHERE state = 'AZ'
  AND year ~ '^\d{4}$'
  AND res_revenue = '.'
ORDER BY year, month::int;
-- Which rows contain (.)

-- ---------------------------------------------------------------------
-- Ownerships
-- ---------------------------------------------------------------------

SELECT ownership, COUNT(DISTINCT utility_number) AS utilities, COUNT(*) AS row_count
FROM stg_utility_raw
WHERE state = 'AZ'
	AND year ~ '^\d{4}$'
GROUP BY ownership
ORDER BY utilities DESC;

SELECT ownership, string_agg(DISTINCT utility_name, ' | ' ORDER BY utility_name) AS companies
FROM stg_utility_raw
WHERE state = 'AZ'
  AND year ~ '^\d{4}$'
  AND ownership <> 'Behind the Meter'
GROUP by ownership; 

-- ---------------------------------------------------------------------
-- Which rows have negative values?
-- ---------------------------------------------------------------------

SELECT 	COUNT(*) FILTER (WHERE res_revenue LIKE '-%') AS res_revenue,
		COUNT(*) FILTER (WHERE res_sales LIKE '-%') AS res_sales,
		COUNT(*) FILTER (WHERE com_sales LIKE '-%') AS com_sales,
		COUNT(*) FILTER (WHERE ind_revenue LIKE '-%') AS ind_revenue,
		COUNT(*) FILTER (WHERE trans_revenue LIKE '-%') AS trans_revenue,
		COUNT(*) FILTER (WHERE trans_sales LIKE '-%') AS trans_sales,
		COUNT(*) FILTER (WHERE total_revenue LIKE '-%') AS total_revenue,
		COUNT(*) FILTER (WHERE total_sales LIKE '-%') AS total_sales
FROM stg_utility_raw
WHERE state = 'AZ' AND year ~ '^\d{4}$';
-- Expected value: 24 (trans_revenue) & 48 (trans_sales)

-- Rows with negative values
SELECT utility_number, utility_name, COUNT(*) AS rows_with_negative
FROM stg_utility_raw
WHERE state = 'AZ' AND year ~ '^\d{4}$'
	AND (trans_revenue LIKE '-%' OR trans_sales LIKE '-%')
GROUP BY utility_number, utility_name
ORDER BY utility_number, utility_name;
-- Adjustments have negative values

