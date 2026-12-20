USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT : 06_customer_experience_report.sql

BUSINESS QUESTIONS:
    15. How does delivery time affect review score?
    16. What percentage of orders have negative reviews?
===========================================================*/


/*===========================================================
15. DELIVERY TIME VS REVIEW SCORE
===========================================================*/

SELECT

    CASE
        WHEN fs.delivery_days <= 3
            THEN '0-3 Days'

        WHEN fs.delivery_days <= 7
            THEN '4-7 Days'

        WHEN fs.delivery_days <= 14
            THEN '8-14 Days'

        WHEN fs.delivery_days <= 21
            THEN '15-21 Days'

        WHEN fs.delivery_days > 21
            THEN '22+ Days'

        ELSE 'Unknown'

    END AS delivery_time_bucket,

    COUNT(DISTINCT fs.order_id) AS total_orders,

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
        NULLIF(
            COUNT(fs.review_score),
            0
        )
        AS DECIMAL(10,2)
    ) AS negative_review_percentage

FROM gold.fact_sales fs

GROUP BY

    CASE
        WHEN fs.delivery_days <= 3
            THEN '0-3 Days'

        WHEN fs.delivery_days <= 7
            THEN '4-7 Days'

        WHEN fs.delivery_days <= 14
            THEN '8-14 Days'

        WHEN fs.delivery_days <= 21
            THEN '15-21 Days'

        WHEN fs.delivery_days > 21
            THEN '22+ Days'

        ELSE 'Unknown'

    END

ORDER BY

    CASE
        WHEN
            CASE
                WHEN fs.delivery_days <= 3 THEN '0-3 Days'
                WHEN fs.delivery_days <= 7 THEN '4-7 Days'
                WHEN fs.delivery_days <= 14 THEN '8-14 Days'
                WHEN fs.delivery_days <= 21 THEN '15-21 Days'
                WHEN fs.delivery_days > 21 THEN '22+ Days'
                ELSE 'Unknown'
            END = '0-3 Days'
        THEN 1

        WHEN
            CASE
                WHEN fs.delivery_days <= 3 THEN '0-3 Days'
                WHEN fs.delivery_days <= 7 THEN '4-7 Days'
                WHEN fs.delivery_days <= 14 THEN '8-14 Days'
                WHEN fs.delivery_days <= 21 THEN '15-21 Days'
                WHEN fs.delivery_days > 21 THEN '22+ Days'
                ELSE 'Unknown'
            END = '4-7 Days'
        THEN 2

        WHEN
            CASE
                WHEN fs.delivery_days <= 3 THEN '0-3 Days'
                WHEN fs.delivery_days <= 7 THEN '4-7 Days'
                WHEN fs.delivery_days <= 14 THEN '8-14 Days'
                WHEN fs.delivery_days <= 21 THEN '15-21 Days'
                WHEN fs.delivery_days > 21 THEN '22+ Days'
                ELSE 'Unknown'
            END = '8-14 Days'
        THEN 3

        WHEN
            CASE
                WHEN fs.delivery_days <= 3 THEN '0-3 Days'
                WHEN fs.delivery_days <= 7 THEN '4-7 Days'
                WHEN fs.delivery_days <= 14 THEN '8-14 Days'
                WHEN fs.delivery_days <= 21 THEN '15-21 Days'
                WHEN fs.delivery_days > 21 THEN '22+ Days'
                ELSE 'Unknown'
            END = '15-21 Days'
        THEN 4

        WHEN
            CASE
                WHEN fs.delivery_days <= 3 THEN '0-3 Days'
                WHEN fs.delivery_days <= 7 THEN '4-7 Days'
                WHEN fs.delivery_days <= 14 THEN '8-14 Days'
                WHEN fs.delivery_days <= 21 THEN '15-21 Days'
                WHEN fs.delivery_days > 21 THEN '22+ Days'
                ELSE 'Unknown'
            END = '22+ Days'
        THEN 5

        ELSE 6
    END;


/*===========================================================
16. PERCENTAGE OF ORDERS WITH NEGATIVE REVIEWS
===========================================================*/

SELECT

    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(
        DISTINCT
        CASE
            WHEN fs.review_score IN (1,2)
                THEN fs.order_id
        END
    ) AS negative_review_orders,

    CAST(
        100.0 *
        COUNT(
            DISTINCT
            CASE
                WHEN fs.review_score IN (1,2)
                    THEN fs.order_id
            END
        )
        /
        NULLIF(
            COUNT(DISTINCT fs.order_id),
            0
        )
        AS DECIMAL(10,2)
    ) AS negative_review_percentage

FROM gold.fact_sales fs;
GO