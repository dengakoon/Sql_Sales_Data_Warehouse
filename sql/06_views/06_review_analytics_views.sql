USE Olist_Datawarehouse;
GO

/*===========================================================
VIEW FILE : 06_review_analytics_views.sql
LAYER     : Gold / Reporting
AUTHOR    : Deng Akoon Majok

PURPOSE   : Customer review and experience analytics.

BUSINESS QUESTIONS:
1. How does delivery time affect review score?
2. What percentage of orders have negative reviews?
3. How does late delivery affect customer satisfaction?

SOURCE:
    gold.fact_sales
    gold.dim_date
===========================================================*/


CREATE OR ALTER VIEW gold.vw_review_performance
AS

SELECT

    ---------------------------------------------------------
    -- Review
    ---------------------------------------------------------
    fs.review_score,

    CASE
        WHEN fs.review_score IN (1,2)
            THEN 'Negative'

        WHEN fs.review_score = 3
            THEN 'Neutral'

        WHEN fs.review_score IN (4,5)
            THEN 'Positive'

        ELSE 'Unknown'
    END AS review_category,

    ---------------------------------------------------------
    -- Delivery Classification
    ---------------------------------------------------------
    CASE
        WHEN fs.delivery_days IS NULL
            THEN 'Unknown'

        WHEN fs.delivery_days <= 3
            THEN '0-3 Days'

        WHEN fs.delivery_days <= 7
            THEN '4-7 Days'

        WHEN fs.delivery_days <= 14
            THEN '8-14 Days'

        WHEN fs.delivery_days <= 21
            THEN '15-21 Days'

        ELSE '22+ Days'
    END AS delivery_time_bucket,

    ---------------------------------------------------------
    -- Late Delivery
    ---------------------------------------------------------
    CASE
        WHEN fs.is_late = 1
            THEN 'Late'

        WHEN fs.is_late = 0
            THEN 'On Time'

        ELSE 'Unknown'
    END AS delivery_status,

    ---------------------------------------------------------
    -- Measures
    ---------------------------------------------------------
    COUNT(*) AS total_order_items,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    SUM(
        CASE
            WHEN fs.review_score IN (1,2)
                THEN 1
            ELSE 0
        END
    ) AS negative_review_count,

    SUM(
        CASE
            WHEN fs.review_score IN (4,5)
                THEN 1
            ELSE 0
        END
    ) AS positive_review_count,

    CAST(
        AVG(
            CAST(fs.review_score AS DECIMAL(10,2))
        )
        AS DECIMAL(10,2)
    ) AS average_review_score,

    CAST(
        AVG(
            CAST(fs.delivery_days AS DECIMAL(10,2))
        )
        AS DECIMAL(10,2)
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

GROUP BY

    fs.review_score,

    CASE
        WHEN fs.review_score IN (1,2)
            THEN 'Negative'
        WHEN fs.review_score = 3
            THEN 'Neutral'
        WHEN fs.review_score IN (4,5)
            THEN 'Positive'
        ELSE 'Unknown'
    END,

    CASE
        WHEN fs.delivery_days IS NULL
            THEN 'Unknown'
        WHEN fs.delivery_days <= 3
            THEN '0-3 Days'
        WHEN fs.delivery_days <= 7
            THEN '4-7 Days'
        WHEN fs.delivery_days <= 14
            THEN '8-14 Days'
        WHEN fs.delivery_days <= 21
            THEN '15-21 Days'
        ELSE '22+ Days'
    END,

    CASE
        WHEN fs.is_late = 1
            THEN 'Late'
        WHEN fs.is_late = 0
            THEN 'On Time'
        ELSE 'Unknown'
    END;
GO