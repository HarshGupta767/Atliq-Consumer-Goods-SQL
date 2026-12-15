/*
8. In which quarter of 2020, got the maximum total_sold_quantity?
   The final output contains these fields sorted by the total_sold_quantity:
       Quarter
       total_sold_quantity
   Note: AtliQ's fiscal year starts in September, so Q1 = Sep to Nov.
*/

-- Step 1: label each sale with its fiscal quarter
WITH sales_by_quarter AS (
    SELECT
        fiscal_year,
        sold_quantity,
        CASE
            WHEN MONTH(date) IN (9, 10, 11) THEN 'Q1'
            WHEN MONTH(date) IN (12, 1, 2)  THEN 'Q2'
            WHEN MONTH(date) IN (3, 4, 5)   THEN 'Q3'
            WHEN MONTH(date) IN (6, 7, 8)   THEN 'Q4'
        END AS Quarter
    FROM gdb023.fact_sales_monthly
)

-- Step 2: total quantity per quarter for FY2020
SELECT
    Quarter,
    ROUND(SUM(sold_quantity) / 1000000, 2) AS `total_sold_quantity (Millions)`
FROM sales_by_quarter
WHERE fiscal_year = 2020
GROUP BY Quarter
ORDER BY `total_sold_quantity (Millions)` DESC;
