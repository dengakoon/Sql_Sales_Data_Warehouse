USE Olist_Datawarehouse;
GO

/*===========================================================
VIEW FILE : 04_seller_analytics_views.sql
LAYER     : Gold / Reporting
AUTHOR    : Deng Akoon Majok

PURPOSE   : Seller performance analytics.

BUSINESS QUESTIONS:
1. Which sellers generate the most revenue?
2. Which sellers have the lowest review scores?
3. Which sellers ship late most often?

SOURCE:
    gold.fact_sales
    gold.dim_sellers
===========================================================*/

CREATE OR ALTER VIEW gold.vw_seller_performance
AS

SELECT
    ds.seller_key,
    ds.seller_id,
    ds.seller_city,
    ds.seller_state,

    ---------------------------------------------------------
    -- Sales Metrics
    ---------------------------------------------------------
    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(fs.sales_key) AS total_order_items,

    SUM(ISNULL(fs.price, 0)) AS total_product_revenue,

    SUM(ISNULL(fs.freight_value, 0)) AS total_freight_revenue,

    SUM(
        ISNULL(fs.price, 0)
        + ISNULL(fs.freight_value, 0)
    ) AS total_revenue,

    ---------------------------------------------------------
    -- Average Order Value
    ---------------------------------------------------------
    CAST(
        SUM(
            ISNULL(fs.price, 0)
            + ISNULL(fs.freight_value, 0)
        )
        /
        NULLIF(COUNT(DISTINCT fs.order_id), 0)
        AS DECIMAL(18,2)
    ) AS average_order_value,

    ---------------------------------------------------------
    -- Review Performance
    ---------------------------------------------------------
    COUNT(fs.review_score) AS reviewed_items,

    CAST(
        AVG(
            CAST(fs.review_score AS DECIMAL(10,2))
        )
        AS DECIMAL(10,2)
    ) AS average_review_score,

    ---------------------------------------------------------
    -- Negative Reviews
    ---------------------------------------------------------
    SUM(
        CASE
            WHEN fs.review_score IN (1,2)
            THEN 1
            ELSE 0
        END
    ) AS negative_review_count,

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
    ) AS negative_review_percentage,

    ---------------------------------------------------------
    -- Delivery Performance
    ---------------------------------------------------------
    AVG(
        CAST(fs.delivery_days AS DECIMAL(10,2))
    ) AS average_delivery_days,

    SUM(
        CASE
            WHEN fs.is_late = 1
            THEN 1
            ELSE 0
        END
    ) AS late_delivery_count,

    CAST(
        100.0 *
        SUM(
            CASE
                WHEN fs.is_late = 1
                THEN 1
                ELSE 0
            END
        )
        /
        NULLIF(COUNT(fs.sales_key),0)
        AS DECIMAL(10,2)
    ) AS late_delivery_percentage

FROM gold.fact_sales fs

INNER JOIN gold.dim_sellers ds
    ON fs.seller_key = ds.seller_key

GROUP BY
    ds.seller_key,
    ds.seller_id,
    ds.seller_city,
    ds.seller_state;
GO