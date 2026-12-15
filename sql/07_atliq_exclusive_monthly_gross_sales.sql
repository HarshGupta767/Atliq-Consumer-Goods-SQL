/*
7. Get the complete report of the Gross sales amount for the customer
   "Atliq Exclusive" for each month. This analysis helps to get an idea of
   low and high-performing months and take strategic decisions.
   The final report contains these columns:
       Month
       Year
       Gross sales Amount
*/

SELECT
    MONTHNAME(s.date) AS Month,
    YEAR(s.date) AS Year,
    ROUND(SUM(g.gross_price * s.sold_quantity) / 1000000, 2) AS `Gross Sales Amount (Millions)`
FROM gdb023.fact_sales_monthly AS s
JOIN gdb023.dim_customer AS c
    USING (customer_code)
JOIN gdb023.fact_gross_price AS g
    USING (product_code, fiscal_year)
WHERE c.customer = 'Atliq Exclusive'
GROUP BY YEAR(s.date), MONTH(s.date), MONTHNAME(s.date)
ORDER BY YEAR(s.date), MONTH(s.date);
