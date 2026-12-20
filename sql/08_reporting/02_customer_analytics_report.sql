USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT : 02_customer_analytics_report.sql

BUSINESS QUESTIONS:
    4. Who are the top 10% customers by revenue?
    5. What is the customer repeat purchase rate?
    6. How long does it take customers to place their second order?
===========================================================*/


/*===========================================================
4. TOP 10% CUSTOMERS BY REVENUE
===========================================================*/

WITH CustomerRevenue AS
(
    SELECT

        dc.customer_id,

        dc.customer_unique_id,

        dc.customer_city,

        dc.customer_state,

        COUNT(DISTINCT fs.order_id) AS total_orders,

        SUM(
            ISNULL(fs.price,0)
            + ISNULL(fs.freight_value,0)
        ) AS total_revenue

    FROM gold.fact_sales fs

    INNER JOIN gold.dim_customers dc
        ON fs.customer_key = dc.customer_key

    GROUP BY

        dc.customer_id,
        dc.customer_unique_id,
        dc.customer_city,
        dc.customer_state
),

RankedCustomers AS
(
    SELECT

        *,

        NTILE(10) OVER
        (
            ORDER BY total_revenue DESC
        ) AS revenue_decile

    FROM CustomerRevenue
)

SELECT

    customer_id,

    customer_unique_id,

    customer_city,

    customer_state,

    total_orders,

    total_revenue,

    revenue_decile

FROM RankedCustomers

WHERE revenue_decile = 1

ORDER BY total_revenue DESC;


/*===========================================================
5. CUSTOMER REPEAT PURCHASE RATE
===========================================================*/

WITH CustomerOrders AS
(
    SELECT

        dc.customer_unique_id,

        COUNT(DISTINCT fs.order_id) AS total_orders

    FROM gold.fact_sales fs

    INNER JOIN gold.dim_customers dc
        ON fs.customer_key = dc.customer_key

    GROUP BY

        dc.customer_unique_id
)

SELECT

    COUNT(*) AS total_customers,

    SUM(
        CASE
            WHEN total_orders >= 2
                THEN 1
            ELSE 0
        END
    ) AS repeat_customers,

    CAST(
        100.0 *
        SUM(
            CASE
                WHEN total_orders >= 2
                    THEN 1
                ELSE 0
            END
        )
        /
        NULLIF(COUNT(*),0)
        AS DECIMAL(10,2)
    ) AS repeat_purchase_rate

FROM CustomerOrders;


/*===========================================================
6. TIME UNTIL CUSTOMER'S SECOND ORDER
===========================================================*/

WITH CustomerOrders AS
(
    SELECT DISTINCT

        dc.customer_unique_id,

        fs.order_id,

        dd.full_date AS order_date,

        ROW_NUMBER() OVER
        (
            PARTITION BY dc.customer_unique_id
            ORDER BY dd.full_date, fs.order_id
        ) AS order_sequence

    FROM gold.fact_sales fs

    INNER JOIN gold.dim_customers dc
        ON fs.customer_key = dc.customer_key

    INNER JOIN gold.dim_date dd
        ON fs.date_key = dd.date_key
),

FirstSecondOrders AS
(
    SELECT

        customer_unique_id,

        MAX(
            CASE
                WHEN order_sequence = 1
                    THEN order_date
            END
        ) AS first_order_date,

        MAX(
            CASE
                WHEN order_sequence = 2
                    THEN order_date
            END
        ) AS second_order_date

    FROM CustomerOrders

    GROUP BY customer_unique_id
)

SELECT

    COUNT(*) AS repeat_customers,

    AVG(
        CAST(
            DATEDIFF(
                DAY,
                first_order_date,
                second_order_date
            )
            AS DECIMAL(10,2)
        )
    ) AS average_days_to_second_order,

    MIN(
        DATEDIFF(
            DAY,
            first_order_date,
            second_order_date
        )
    ) AS minimum_days,

    MAX(
        DATEDIFF(
            DAY,
            first_order_date,
            second_order_date
        )
    ) AS maximum_days

FROM FirstSecondOrders

WHERE second_order_date IS NOT NULL;
GO