USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT:
Sales Performance by Customer State
===========================================================*/

SELECT

    customer_state,

    COUNT(DISTINCT order_id) AS total_orders,

    COUNT(*) AS total_items,

    CAST(

        SUM(price)

        AS DECIMAL(18,2)

    ) AS product_sales,

    CAST(

        SUM(freight_value)

        AS DECIMAL(18,2)

    ) AS freight_revenue,

    CAST(

        SUM(total_value)

        AS DECIMAL(18,2)

    ) AS total_sales_value,

    CAST(

        AVG(
            CAST(
                review_score
                AS DECIMAL(10,2)
            )
        )

        AS DECIMAL(10,2)

    ) AS average_review_score

FROM gold.vw_sales_summary

GROUP BY

    customer_state

ORDER BY

    total_sales_value DESC;

GO