# AtliQ Hardware: Consumer Goods Ad-Hoc Insights (SQL)

10 business requests from AtliQ Hardware's management, answered with MySQL and presented to stakeholders.
Built for the [Codebasics Resume Project Challenge](https://codebasics.io/challenges/codebasics-resume-project-challenge/7).

**Links:** [Atliq Hardware Executive Review Presentation](Atliq%20Hardware%20Executive%20Review%20Presentation.pdf) · Video: [Video Presentation](https://youtu.be/ktWR0_e054E) · LinkedIn Post: [Click Here](https://lnkd.in/p/dzpFrwdT) · My Portfolio: [Click Here](https://codebasics.io/portfolio/Harshkumar-Gupta)

## Key findings
- Unique products sold grew 36.33% (245 in FY20 to 334 in FY21)
- Accessories added the most products (+34)
- Retailers drove 73.23% of FY21 gross sales
- Atliq Exclusive's monthly gross sales peaked at $20.46M (Nov 2020)
- FY20 Q1 (Sep to Nov) had the highest sold quantity: 7.01M units

## Queries
Click a number to jump to that request's query and result.

| # | Business question | SQL used |
|---|---|---|
| [1](#request-1) | APAC markets of Atliq Exclusive | DISTINCT, WHERE |
| [2](#request-2) | Unique product growth, FY21 vs FY20 | CTE, COUNT(DISTINCT CASE) |
| [3](#request-3) | Products per segment | GROUP BY, ORDER BY |
| [4](#request-4) | Segment with the biggest increase | CTE, JOIN, conditional aggregation |
| [5](#request-5) | Highest and lowest manufacturing cost | JOIN, subqueries |
| [6](#request-6) | Top 5 Indian customers by discount, FY21 | JOIN, AVG, LIMIT |
| [7](#request-7) | Monthly gross sales of Atliq Exclusive | Multiple JOINs, date functions |
| [8](#request-8) | Best FY20 quarter by quantity | CTE, CASE |
| [9](#request-9) | Channel contribution to FY21 gross sales | CTE, SUM() OVER () |
| [10](#request-10) | Top 3 products per division, FY21 | CTEs, DENSE_RANK, PARTITION BY |

## Queries and results

### Request 1
**APAC markets of Atliq Exclusive**

> Provide the list of markets in which customer "Atliq Exclusive" operates its business in the APAC region.

**SQL used:** DISTINCT, WHERE · [Query file](sql/01_atliq_exclusive_apac_markets.sql)
```sql
SELECT DISTINCT
    market
FROM gdb023.dim_customer
WHERE customer = 'Atliq Exclusive'
  AND region = 'APAC';
```
**Result:**

| market |
|---|
| India |
| Indonesia |
| Japan |
| Philippines |
| South Korea |
| Australia |
| New Zealand |
| Bangladesh |

**Insight:** Atliq Exclusive operates in 8 APAC markets.

### Request 2
**Unique product growth, FY21 vs FY20**

> What is the percentage of unique product increase in 2021 vs. 2020?

**SQL used:** CTE, COUNT(DISTINCT CASE) · [Query file](sql/02_unique_product_growth_fy21_vs_fy20.sql)
```sql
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
```
**Result:**

| unique_products_2020 | unique_products_2021 | percentage_chg |
|---|---|---|
| 245 | 334 | 36.33 |

**Insight:** Unique products sold grew 36.33%, from 245 in FY20 to 334 in FY21.

### Request 3
**Products per segment**

> Provide a report with all the unique product counts for each segment and sort them in descending order of product counts.

**SQL used:** GROUP BY, ORDER BY · [Query file](sql/03_unique_products_per_segment.sql)
```sql
SELECT
    segment,
    COUNT(DISTINCT product_code) AS product_count
FROM gdb023.dim_product
GROUP BY segment
ORDER BY product_count DESC;
```
**Result:**

| segment | product_count |
|---|---|
| Notebook | 129 |
| Accessories | 116 |
| Peripherals | 84 |
| Desktop | 32 |
| Storage | 27 |
| Networking | 9 |

**Insight:** 397 products in total. Notebook, Accessories and Peripherals make up 82.9% of them.

### Request 4
**Segment with the biggest increase**

> Follow-up: Which segment had the most increase in unique products in 2021 vs 2020?

**SQL used:** CTE, JOIN, conditional aggregation · [Query file](sql/04_segment_with_most_product_increase.sql)
```sql
-- Step 1: count unique products sold per segment in each fiscal year
WITH segment_products AS (
    SELECT
        p.segment,
        COUNT(DISTINCT CASE WHEN s.fiscal_year = 2020 THEN s.product_code END) AS product_count_2020,
        COUNT(DISTINCT CASE WHEN s.fiscal_year = 2021 THEN s.product_code END) AS product_count_2021
    FROM gdb023.fact_sales_monthly AS s
    JOIN gdb023.dim_product AS p
        USING (product_code)
    WHERE s.fiscal_year IN (2020, 2021)
    GROUP BY p.segment
)

-- Step 2: find the increase and sort by it
SELECT
    segment,
    product_count_2020,
    product_count_2021,
    product_count_2021 - product_count_2020 AS difference
FROM segment_products
ORDER BY difference DESC;
```
**Result:**

| segment | product_count_2020 | product_count_2021 | difference |
|---|---|---|---|
| Accessories | 69 | 103 | 34 |
| Notebook | 92 | 108 | 16 |
| Peripherals | 59 | 75 | 16 |
| Desktop | 7 | 22 | 15 |
| Storage | 12 | 17 | 5 |
| Networking | 6 | 9 | 3 |

**Insight:** Accessories added the most products (+34). Desktop grew from 7 to 22.

### Request 5
**Highest and lowest manufacturing cost**

> Get the products that have the highest and lowest manufacturing costs.

**SQL used:** JOIN, subqueries · [Query file](sql/05_highest_lowest_manufacturing_cost.sql)
```sql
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
```
**Result:**

| product_code | product | manufacturing_cost |
|---|---|---|
| A2118150101 | AQ Master wired x1 Ms | 0.8920 |
| A6120110206 | AQ HOME Allin1 Gen 2 | 240.5364 |

**Insight:** The highest manufacturing cost is about 270 times the lowest.

### Request 6
**Top 5 Indian customers by discount, FY21**

> Generate a report which contains the top 5 customers who received an average high pre_invoice_discount_pct for the fiscal year 2021 and in the Indian market.

**SQL used:** JOIN, AVG, LIMIT · [Query file](sql/06_top5_india_customers_by_discount_fy21.sql)
```sql
SELECT
    d.customer_code,
    c.customer,
    ROUND(AVG(d.pre_invoice_discount_pct) * 100, 2) AS average_discount_percentage
FROM gdb023.fact_pre_invoice_deductions AS d
JOIN gdb023.dim_customer AS c
    USING (customer_code)
WHERE d.fiscal_year = 2021
  AND c.market = 'India'
GROUP BY d.customer_code, c.customer
ORDER BY average_discount_percentage DESC
LIMIT 5;
```
**Result:**

| customer_code | customer | average_discount_percentage |
|---|---|---|
| 90002009 | Flipkart | 30.83 |
| 90002006 | Viveks | 30.38 |
| 90002003 | Ezone | 30.28 |
| 90002002 | Croma | 30.25 |
| 90002016 | Amazon  | 29.33 |

**Insight:** Flipkart received the highest average discount (30.83%). All top 5 are close to 30%.

### Request 7
**Monthly gross sales of Atliq Exclusive**

> Get the complete report of the Gross sales amount for the customer "Atliq Exclusive" for each month.

**SQL used:** Multiple JOINs, date functions · [Query file](sql/07_atliq_exclusive_monthly_gross_sales.sql)
```sql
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
```
**Result:**

| Month | Year | Gross Sales Amount (Millions) |
|---|---|---|
| September | 2019 | 4.50 |
| October | 2019 | 5.14 |
| November | 2019 | 7.52 |
| December | 2019 | 4.83 |
| January | 2020 | 4.74 |
| February | 2020 | 4.00 |
| March | 2020 | 0.38 |
| April | 2020 | 0.40 |
| May | 2020 | 0.78 |
| June | 2020 | 1.70 |
| July | 2020 | 2.55 |
| August | 2020 | 2.79 |
| September | 2020 | 12.35 |
| October | 2020 | 13.22 |
| November | 2020 | 20.46 |
| December | 2020 | 12.94 |
| January | 2021 | 12.40 |
| February | 2021 | 10.13 |
| March | 2021 | 12.14 |
| April | 2021 | 7.31 |
| May | 2021 | 12.15 |
| June | 2021 | 9.82 |
| July | 2021 | 12.09 |
| August | 2021 | 7.18 |

**Insight:** Sales were lowest in March 2020 ($0.38M) and peaked at $20.46M in November 2020.

### Request 8
**Best FY20 quarter by quantity**

> In which quarter of 2020, got the maximum total_sold_quantity?

**SQL used:** CTE, CASE · [Query file](sql/08_fy20_quarter_with_most_units_sold.sql)
```sql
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
```
**Result:**

| Quarter | total_sold_quantity (Millions) |
|---|---|
| Q1 | 7.01 |
| Q2 | 6.65 |
| Q4 | 5.04 |
| Q3 | 2.08 |

**Insight:** FY20 Q1 (Sep to Nov) had the highest sold quantity: 7.01M units.

### Request 9
**Channel contribution to FY21 gross sales**

> Which channel helped to bring more gross sales in the fiscal year 2021 and the percentage of contribution?

**SQL used:** CTE, SUM() OVER () · [Query file](sql/09_channel_share_of_gross_sales_fy21.sql)
```sql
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
```
**Result:**

| channel | gross_sales_mln | percentage |
|---|---|---|
| Retailer | 1219.08 | 73.23 |
| Direct | 257.53 | 15.47 |
| Distributor | 188.03 | 11.30 |

**Insight:** Retailers drove 73.23% of FY21 gross sales.

### Request 10
**Top 3 products per division, FY21**

> Get the Top 3 products in each division that have a high total_sold_quantity in the fiscal_year 2021?

**SQL used:** CTEs, DENSE_RANK, PARTITION BY · [Query file](sql/10_top3_products_per_division_fy21.sql)
```sql
-- Step 1: total FY2021 quantity sold for each product
WITH product_sales AS (
    SELECT
        p.division,
        p.product_code,
        p.product,
        SUM(s.sold_quantity) AS total_sold_quantity
    FROM gdb023.fact_sales_monthly AS s
    JOIN gdb023.dim_product AS p
        USING (product_code)
    WHERE s.fiscal_year = 2021
    GROUP BY p.division, p.product_code, p.product
),

-- Step 2: rank products within each division
ranked_products AS (
    SELECT
        division,
        product_code,
        product,
        total_sold_quantity,
        DENSE_RANK() OVER (
            PARTITION BY division
            ORDER BY total_sold_quantity DESC
        ) AS rank_order
    FROM product_sales
)

-- Step 3: keep the top 3 in each division
SELECT
    division,
    product_code,
    product,
    total_sold_quantity,
    rank_order
FROM ranked_products
WHERE rank_order <= 3
ORDER BY division, rank_order;
```
**Result:**

| division | product_code | product | total_sold_quantity | rank_order |
|---|---|---|---|---|
| N & S | A6720160103 | AQ Pen Drive 2 IN 1 | 701373 | 1 |
| N & S | A6818160202 | AQ Pen Drive DRC | 688003 | 2 |
| N & S | A6819160203 | AQ Pen Drive DRC | 676245 | 3 |
| P & A | A2319150302 | AQ Gamers Ms | 428498 | 1 |
| P & A | A2520150501 | AQ Maxima Ms | 419865 | 2 |
| P & A | A2520150504 | AQ Maxima Ms | 419471 | 3 |
| PC | A4218110202 | AQ Digit | 17434 | 1 |
| PC | A4319110306 | AQ Velocity | 17280 | 2 |
| PC | A4218110208 | AQ Digit | 17275 | 3 |

**Insight:** N & S (pen drives) sold the most units; the top PC products sold about 17K units each.

**Note on requests 2, 3 and 4:** Request 3 counts all 397 products in the product list. Requests 2 and 4 count only products that were sold in each year (245 in FY20, 334 in FY21). 50 listed products had no sales in either year.

## Data
Database `gdb023` (dimension tables for customers and products; fact tables for sales, price, cost and discounts), provided by Codebasics. AtliQ's fiscal year starts in September.

## Tools
MySQL, MS Excel, PowerPoint
