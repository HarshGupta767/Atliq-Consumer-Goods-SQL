/*
4. Follow-up: Which segment had the most increase in unique products in
   2021 vs 2020? The final output contains these fields,
		segment
		product_count_2020
		product_count_2021
		difference
*/

WITH cte AS (
    SELECT
        p.segment,
        COUNT(DISTINCT CASE WHEN s.fiscal_year = 2020 THEN s.product_code END) AS product_count_2020,
        COUNT(DISTINCT CASE WHEN s.fiscal_year = 2021 THEN s.product_code END) AS product_count_2021
    FROM gdb023.fact_sales_monthly s
    JOIN gdb023.dim_product p USING (product_code)
    WHERE s.fiscal_year IN (2020, 2021)
    GROUP BY p.segment
)
SELECT *,
       product_count_2021 - product_count_2020 AS difference
FROM cte
ORDER BY difference DESC;
