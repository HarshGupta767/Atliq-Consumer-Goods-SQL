/*
9. Which channel helped to bring more gross sales in the fiscal year 2021
   and the percentage of contribution? The final output contains these fields,
		channel
		gross_sales_mln
		percentage
*/

WITH cte AS (
    SELECT
        *,
        sold_quantity * gross_price AS gross_sales
    FROM gdb023.fact_sales_monthly
    JOIN gdb023.dim_customer USING (customer_code)
    JOIN gdb023.fact_gross_price USING (fiscal_year, product_code)
    WHERE fiscal_year = 2021
)
SELECT
    channel,
    ROUND(SUM(gross_sales) / 1000000, 2) AS gross_sales_mln,
    ROUND(SUM(gross_sales) * 100.0 / SUM(SUM(gross_sales)) OVER (),2) AS percentage
FROM cte
GROUP BY channel
ORDER BY gross_sales_mln DESC;
