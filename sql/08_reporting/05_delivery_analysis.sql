USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT:
Delivery Performance by Customer State
===========================================================*/

SELECT

    customer_state,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(*) AS total_order_items,

    CAST(

        AVG(
            CAST(
                delivery_days
                AS DECIMAL(10,2)
            )
        )

        AS DECIMAL(10,2)

    ) AS average_delivery_days,

    CAST(

        AVG(
            CAST(
                delivery_delay_days
                AS DECIMAL(10,2)
            )
        )

        AS DECIMAL(10,2)

    ) AS average_delivery_delay_days,

    SUM(

        CASE

            WHEN is_late = 1

            THEN 1

            ELSE 0

        END

    ) AS late_delivery_items,

    CAST(

        100.0

        *

        SUM(

            CASE

                WHEN is_late = 1

                THEN 1

                ELSE 0

            END

        )

        /

        NULLIF(
            COUNT(*),
            0
        )

        AS DECIMAL(10,2)

    ) AS late_delivery_percentage,

    CAST(

        AVG(
            CAST(
                review_score
                AS DECIMAL(10,2)
            )
        )

        AS DECIMAL(10,2)

    ) AS average_review_score

FROM gold.vw_delivery_summary

GROUP BY

    customer_state

ORDER BY

    late_delivery_percentage DESC,

    average_delivery_days DESC;

GO