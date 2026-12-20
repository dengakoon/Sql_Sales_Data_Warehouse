USE Olist_Datawarehouse;
GO

/*===========================================================
VIEW      : gold.vw_customer_summary
LAYER     : Gold Analytics
AUTHOR    : Deng Akoon Majok

PURPOSE   :
Provides customer-level sales and purchasing analytics.

GRAIN:
One row represents one customer.
===========================================================*/

CREATE OR ALTER VIEW gold.vw_customer_summary
AS

SELECT

    ---------------------------------------------------------
    -- CUSTOMER INFORMATION
    ---------------------------------------------------------

    dc.customer_key,

    dc.customer_id,

    dc.customer_unique_id,

    dc.customer_city,

    dc.customer_state,

    ---------------------------------------------------------
    -- CUSTOMER SALES METRICS
    ---------------------------------------------------------

    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(fs.sales_key) AS total_items,

    CAST(

        COALESCE(
            SUM(fs.price),
            0
        )

        AS DECIMAL(18,2)

    ) AS total_product_sales,

    CAST(

        COALESCE(
            SUM(fs.freight_value),
            0
        )

        AS DECIMAL(18,2)

    ) AS total_freight_cost,

    CAST(

        COALESCE(
            SUM(fs.total_value),
            0
        )

        AS DECIMAL(18,2)

    ) AS total_customer_value,

    CAST(

        COALESCE(
            AVG(fs.total_value),
            0
        )

        AS DECIMAL(18,2)

    ) AS average_item_value,

    CAST(

        COALESCE(
            AVG(
                CAST(
                    fs.review_score
                    AS DECIMAL(10,2)
                )
            ),
            0
        )

        AS DECIMAL(10,2)

    ) AS average_review_score,

    ---------------------------------------------------------
    -- DELIVERY METRICS
    ---------------------------------------------------------

    CAST(

        COALESCE(
            AVG(
                CAST(
                    fs.delivery_days
                    AS DECIMAL(10,2)
                )
            ),
            0
        )

        AS DECIMAL(10,2)

    ) AS average_delivery_days,

    SUM(

        CASE

            WHEN fs.is_late = 1

            THEN 1

            ELSE 0

        END

    ) AS late_delivery_items

FROM gold.dim_customers AS dc

LEFT JOIN gold.fact_sales AS fs

    ON dc.customer_key = fs.customer_key

GROUP BY

    dc.customer_key,

    dc.customer_id,

    dc.customer_unique_id,

    dc.customer_city,

    dc.customer_state;

GO