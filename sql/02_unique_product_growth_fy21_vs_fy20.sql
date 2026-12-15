/*
2. What is the percentage of unique product increase in 2021 vs. 2020?
   The final output contains these fields:
       unique_products_2020
       unique_products_2021
       percentage_chg
*/

-- Step 1: count unique products sold in each fiscal year
WITH yearly_products AS (
    SELECT
        COUNT(DISTINCT CASE WHEN fiscal_year = 2020 THEN product_code END) AS unique_products_2020,
        COUNT(DISTINCT CASE WHEN fiscal_year = 2021 THEN product_code END) AS unique_products_2021
    FROM gdb023.fact_sales_monthly
)

-- Step 2: calculate the percentage change
SELECT
    unique_products_2020,
    unique_products_2021,
    ROUND(
        (unique_products_2021 - unique_products_2020) * 100 / unique_products_2020,
        2
    ) AS percentage_chg
FROM yearly_products;
