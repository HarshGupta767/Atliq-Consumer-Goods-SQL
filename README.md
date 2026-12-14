# AtliQ Hardware: Consumer Goods Ad-Hoc Insights (SQL)

10 business requests from AtliQ Hardware's management, answered with MySQL and presented to stakeholders.
Built for the [Codebasics Resume Project Challenge](https://codebasics.io/challenges/codebasics-resume-project-challenge/7).

**Links:** [Atliq Hardware Executive Review Presentation](Atliq%20Hardware%20Executive%20Review%20Presentation.pdf) · Video: _add link_

## Key findings
- Unique products sold grew 36.33% (245 in FY20 to 334 in FY21)
- Accessories added the most products (+34)
- Retailers drove 73.23% of FY21 gross sales
- Atliq Exclusive's monthly gross sales peaked at $20.46M (Nov 2020)
- FY20 Q1 (Sep to Nov) had the highest sold quantity: 7.01M units

## Queries
| # | Business question | SQL used |
|---|---|---|
| [1](sql/01_apac_markets.sql) | APAC markets of Atliq Exclusive | DISTINCT, WHERE |
| [2](sql/02_unique_product_growth.sql) | Unique product growth, FY21 vs FY20 | CTE, COUNT(DISTINCT CASE) |
| [3](sql/03_products_per_segment.sql) | Products per segment | GROUP BY, ORDER BY |
| [4](sql/04_segment_growth.sql) | Segment with the biggest increase | CTE, JOIN, conditional aggregation |
| [5](sql/05_manufacturing_cost_extremes.sql) | Highest and lowest manufacturing cost | JOIN, subqueries |
| [6](sql/06_top5_india_discounts.sql) | Top 5 Indian customers by discount, FY21 | JOIN, AVG, LIMIT |
| [7](sql/07_monthly_gross_sales.sql) | Monthly gross sales of Atliq Exclusive | Multiple JOINs, date functions |
| [8](sql/08_quarterly_sold_quantity.sql) | Best FY20 quarter by quantity | CTE, CASE |
| [9](sql/09_channel_contribution.sql) | Channel contribution to FY21 gross sales | CTE, SUM() OVER () |
| [10](sql/10_top3_products_per_division.sql) | Top 3 products per division, FY21 | CTEs, DENSE_RANK, PARTITION BY |

## Data
Database `gdb023` (dimension tables for customers and products; fact tables for sales, price, cost and discounts), provided by Codebasics. AtliQ's fiscal year starts in September.

## Tools
MySQL, MS Excel, PowerPoint
