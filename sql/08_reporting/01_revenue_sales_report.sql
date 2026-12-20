USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT : 01_revenue_sales_report.sql
PURPOSE:
    Revenue and sales performance analysis.

BUSINESS QUESTIONS:
    1. What is the total revenue trend by month and year?
    2. What product categories generate the most revenue?
    3. Which states and cities generate the highest sales?
===========================================================*/


/*===========================================================
1. TOTAL REVENUE TREND BY MONTH AND YEAR
===========================================================*/

SELECT

    dd.year,

    dd.month_number,

    dd.month_name,

    SUM(
        ISNULL(fs.price,0)
        + ISNULL(fs.freight_value,0)
    ) AS total_revenue,

    SUM(ISNULL(fs.price,0)) AS product_revenue,

    SUM(ISNULL(fs.freight_value,0)) AS freight_revenue,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(fs.sales_key) AS total_items

FROM gold.fact_sales fs

INNER JOIN gold.dim_date dd
    ON fs.date_key = dd.date_key

GROUP BY

    dd.year,
    dd.month_number,
    dd.month_name

ORDER BY

    dd.year,
    dd.month_number;


/*===========================================================
2. PRODUCT CATEGORIES GENERATING THE MOST REVENUE
===========================================================*/

SELECT

    dp.product_category_name,

    dp.product_category_english,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(fs.sales_key) AS total_items,

    SUM(ISNULL(fs.price,0)) AS product_revenue,

    SUM(ISNULL(fs.freight_value,0)) AS freight_revenue,

    SUM(
        ISNULL(fs.price,0)
        + ISNULL(fs.freight_value,0)
    ) AS total_revenue

FROM gold.fact_sales fs

INNER JOIN gold.dim_products dp
    ON fs.product_key = dp.product_key

GROUP BY

    dp.product_category_name,
    dp.product_category_english

ORDER BY

    total_revenue DESC;


/*===========================================================
3. STATES AND CITIES GENERATING THE HIGHEST SALES
===========================================================*/

SELECT

    dc.customer_state,

    dc.customer_city,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(fs.sales_key) AS total_items,

    SUM(ISNULL(fs.price,0)) AS product_revenue,

    SUM(ISNULL(fs.freight_value,0)) AS freight_revenue,

    SUM(
        ISNULL(fs.price,0)
        + ISNULL(fs.freight_value,0)
    ) AS total_revenue

FROM gold.fact_sales fs

INNER JOIN gold.dim_customers dc
    ON fs.customer_key = dc.customer_key

GROUP BY

    dc.customer_state,
    dc.customer_city

ORDER BY

    total_revenue DESC;
GO