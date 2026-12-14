/*
7. Get the complete report of the Gross sales amount for the customer 
   “Atliq Exclusive” for each month. This analysis helps to get an idea of 
   low and high-performing months and take strategic decisions.
   The final report contains these columns:
		Month
		Year
		Gross sales Amount
*/

SELECT
    MONTHNAME(date) AS Month,
    YEAR(date) AS Year,
    ROUND(SUM(gross_price * sold_quantity) / 1000000, 2) AS `Gross Sales Amount (Millions)`
FROM gdb023.fact_sales_monthly
JOIN gdb023.dim_customer USING (customer_code)
JOIN gdb023.fact_gross_price USING (product_code, fiscal_year)
WHERE customer = 'Atliq Exclusive'
GROUP BY YEAR(date), MONTH(date), MONTHNAME(date)
ORDER BY YEAR(date), MONTH(date);
