USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT : 03_logistics_delivery_report.sql

BUSINESS QUESTIONS:
    7. What is the average delivery time by state?
    8. Which sellers deliver faster than estimated time?
    9. What percentage of orders are delivered late?
===========================================================*/


/*===========================================================
7. AVERAGE DELIVERY TIME BY STATE
===========================================================*/

SELECT

    dc.customer_state,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    AVG(
        CAST(fs.delivery_days AS DECIMAL(10,2))
    ) AS average_delivery_days,

    MIN(fs.delivery_days) AS fastest_delivery_days,

    MAX(fs.delivery_days) AS slowest_delivery_days

FROM gold.fact_sales fs

INNER JOIN gold.dim_customers dc
    ON fs.customer_key = dc.customer_key

WHERE fs.delivery_days IS NOT NULL

GROUP BY

    dc.customer_state

ORDER BY

    average_delivery_days;


/*===========================================================
8. SELLERS DELIVERING FASTER THAN ESTIMATED
===========================================================*/

SELECT

    ds.seller_id,

    ds.seller_city,

    ds.seller_state,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    AVG(
        CAST(fs.delivery_days AS DECIMAL(10,2))
    ) AS average_actual_delivery_days,

    AVG(
        CAST(fs.delivery_delay_days AS DECIMAL(10,2))
    ) AS average_delivery_difference,

    SUM(
        CASE
            WHEN fs.is_late = 0
                THEN 1
            ELSE 0
        END
    ) AS orders_delivered_on_time,

    CAST(
        100.0 *
        SUM(
            CASE
                WHEN fs.is_late = 0
                    THEN 1
                ELSE 0
            END
        )
        /
        NULLIF(COUNT(fs.sales_key),0)
        AS DECIMAL(10,2)
    ) AS on_time_percentage

FROM gold.fact_sales fs

INNER JOIN gold.dim_sellers ds
    ON fs.seller_key = ds.seller_key

WHERE fs.delivery_days IS NOT NULL

GROUP BY

    ds.seller_id,
    ds.seller_city,
    ds.seller_state

HAVING

    SUM(
        CASE
            WHEN fs.is_late = 0
                THEN 1
            ELSE 0
        END
    ) > 0

ORDER BY

    on_time_percentage DESC;


/*===========================================================
9. PERCENTAGE OF ORDERS DELIVERED LATE
===========================================================*/

SELECT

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
    ) AS late_order_percentage

FROM gold.fact_sales fs;
GO