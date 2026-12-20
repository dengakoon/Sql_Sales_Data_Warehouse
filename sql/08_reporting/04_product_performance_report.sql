USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT : 04_product_performance_report.sql

BUSINESS QUESTIONS:
    10. Which products generate high revenue but low reviews?
    11. Which categories have high freight cost relative to price?
===========================================================*/


/*===========================================================
10. HIGH REVENUE BUT LOW REVIEW PRODUCTS
===========================================================*/

SELECT

    dp.product_id,

    dp.product_category_name,

    dp.product_category_english,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    SUM(
        ISNULL(fs.price,0)
        + ISNULL(fs.freight_value,0)
    ) AS total_revenue,

    AVG(
        CAST(fs.review_score AS DECIMAL(10,2))
    ) AS average_review_score,

    COUNT(fs.review_score) AS total_reviews

FROM gold.fact_sales fs

INNER JOIN gold.dim_products dp
    ON fs.product_key = dp.product_key

GROUP BY

    dp.product_id,
    dp.product_category_name,
    dp.product_category_english

HAVING

    SUM(
        ISNULL(fs.price,0)
        + ISNULL(fs.freight_value,0)
    ) >
    (
        SELECT
            AVG(
                ISNULL(price,0)
                + ISNULL(freight_value,0)
            )
        FROM gold.fact_sales
    )

    AND

    AVG(
        CAST(fs.review_score AS DECIMAL(10,2))
    ) < 3.5

ORDER BY

    total_revenue DESC;


/*===========================================================
11. CATEGORIES WITH HIGH FREIGHT COST RELATIVE TO PRICE
===========================================================*/

SELECT

    dp.product_category_name,

    dp.product_category_english,

    COUNT(fs.sales_key) AS total_items,

    SUM(ISNULL(fs.price,0)) AS total_product_value,

    SUM(ISNULL(fs.freight_value,0)) AS total_freight_value,

    CAST(
        100.0 *
        SUM(ISNULL(fs.freight_value,0))
        /
        NULLIF(
            SUM(ISNULL(fs.price,0)),
            0
        )
        AS DECIMAL(10,2)
    ) AS freight_to_price_percentage

FROM gold.fact_sales fs

INNER JOIN gold.dim_products dp
    ON fs.product_key = dp.product_key

GROUP BY

    dp.product_category_name,
    dp.product_category_english

ORDER BY

    freight_to_price_percentage DESC;
GO