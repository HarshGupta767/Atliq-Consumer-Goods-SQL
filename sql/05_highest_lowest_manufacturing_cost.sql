/*
5. Get the products that have the highest and lowest manufacturing costs.
   The final output contains these fields:
       product_code
       product
       manufacturing_cost
*/

SELECT
    p.product_code,
    p.product,
    m.manufacturing_cost
FROM gdb023.fact_manufacturing_cost AS m
JOIN gdb023.dim_product AS p
    USING (product_code)
WHERE m.manufacturing_cost IN (
    (SELECT MAX(manufacturing_cost) FROM gdb023.fact_manufacturing_cost),
    (SELECT MIN(manufacturing_cost) FROM gdb023.fact_manufacturing_cost)
);
