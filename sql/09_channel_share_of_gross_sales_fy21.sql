/*
9. Which channel helped to bring more gross sales in the fiscal year 2021
   and the percentage of contribution? The final output contains these fields:
       channel
       gross_sales_mln
       percentage
*/

-- Step 1: gross sales of every FY2021 sale, with its channel
WITH channel_sales AS (
    SELECT
        c.channel,
        s.sold_quantity * g.gross_price AS gross_sales
    FROM gdb023.fact_sales_monthly AS s
    JOIN gdb023.dim_customer AS c
        USING (customer_code)
    JOIN gdb023.fact_gross_price AS g
        USING (product_code, fiscal_year)
    WHERE s.fiscal_year = 2021
)

-- Step 2: total per channel and its share of all channels
SELECT
    channel,
    ROUND(SUM(gross_sales) / 1000000, 2) AS gross_sales_mln,
    ROUND(SUM(gross_sales) * 100.0 / SUM(SUM(gross_sales)) OVER (), 2) AS percentage
FROM channel_sales
GROUP BY channel
ORDER BY gross_sales_mln DESC;
