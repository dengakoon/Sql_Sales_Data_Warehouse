USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT : 05_seller_performance_report.sql

BUSINESS QUESTIONS:
    12. Which sellers generate the most revenue?
    13. Which sellers have the lowest review scores?
    14. Which sellers ship late most often?
===========================================================*/


/*===========================================================
12. SELLERS GENERATING THE MOST REVENUE
===========================================================*/

SELECT

    ds.seller_id,

    ds.seller_city,

    ds.seller_state,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(fs.sales_key) AS total_items,

    SUM(
        ISNULL(fs.price,0)
        + ISNULL(fs.freight_value,0)
    ) AS total_revenue,

    AVG(
        CAST(fs.review_score AS DECIMAL(10,2))
    ) AS average_review_score

FROM gold.fact_sales fs

INNER JOIN gold.dim_sellers ds
    ON fs.seller_key = ds.seller_key

GROUP BY

    ds.seller_id,
    ds.seller_city,
    ds.seller_state

ORDER BY

    total_revenue DESC;


/*===========================================================
13. SELLERS WITH LOWEST REVIEW SCORES
===========================================================*/

SELECT

    ds.seller_id,

    ds.seller_city,

    ds.seller_state,

    COUNT(fs.review_score) AS total_reviews,

    AVG(
        CAST(fs.review_score AS DECIMAL(10,2))
    ) AS average_review_score,

    SUM(
        CASE
            WHEN fs.review_score IN (1,2)
                THEN 1
            ELSE 0
        END
    ) AS negative_reviews,

    CAST(
        100.0 *
        SUM(
            CASE
                WHEN fs.review_score IN (1,2)
                    THEN 1
                ELSE 0
            END
        )
        /
        NULLIF(COUNT(fs.review_score),0)
        AS DECIMAL(10,2)
    ) AS negative_review_percentage

FROM gold.fact_sales fs

INNER JOIN gold.dim_sellers ds
    ON fs.seller_key = ds.seller_key

WHERE fs.review_score IS NOT NULL

GROUP BY

    ds.seller_id,
    ds.seller_city,
    ds.seller_state

HAVING

    COUNT(fs.review_score) >= 10

ORDER BY

    average_review_score ASC;


/*===========================================================
14. SELLERS WITH THE HIGHEST LATE DELIVERY RATE
===========================================================*/

SELECT

    ds.seller_id,

    ds.seller_city,

    ds.seller_state,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(
        DISTINCT
        CASE
            WHEN fs.is_late = 1
                THEN fs.order_id
        END
    ) AS late_orders,

    CAST(
        100.0 *
        COUNT(
            DISTINCT
            CASE
                WHEN fs.is_late = 1
                    THEN fs.order_id
            END
        )
        /
        NULLIF(
            COUNT(DISTINCT fs.order_id),
            0
        )
        AS DECIMAL(10,2)
    ) AS late_delivery_percentage

FROM gold.fact_sales fs

INNER JOIN gold.dim_sellers ds
    ON fs.seller_key = ds.seller_key

GROUP BY

    ds.seller_id,
    ds.seller_city,
    ds.seller_state

HAVING

    COUNT(DISTINCT fs.order_id) >= 10

ORDER BY

    late_delivery_percentage DESC;
GO