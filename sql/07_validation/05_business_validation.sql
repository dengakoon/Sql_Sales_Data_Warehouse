USE Olist_Datawarehouse;
GO

/*===========================================================
SCRIPT    : 05_business_validation.sql
LAYER     : Gold
PURPOSE   : Validates business measures and calculated
            values in the Gold warehouse.
===========================================================*/

-------------------------------------------------------------
-- 1. SALES REVENUE SUMMARY
-------------------------------------------------------------

SELECT
    COUNT(*) AS sales_line_count,

    COUNT(DISTINCT order_id) AS distinct_order_count,

    SUM(price) AS product_revenue,

    SUM(freight_value) AS total_freight,

    SUM(total_value) AS gross_sales_value

FROM gold.fact_sales;
GO


-------------------------------------------------------------
-- 2. PAYMENT SUMMARY
-------------------------------------------------------------

SELECT
    COUNT(*) AS payment_record_count,

    COUNT(DISTINCT order_id) AS paid_order_count,

    SUM(payment_value) AS total_payment_value,

    AVG(payment_value) AS average_payment_value

FROM gold.fact_payments;
GO


-------------------------------------------------------------
-- 3. SALES TOTAL CALCULATION CHECK
-------------------------------------------------------------

SELECT
    COUNT(*) AS incorrect_total_rows
FROM gold.fact_sales
WHERE total_value <>
      ISNULL(price,0) + ISNULL(freight_value,0);
GO


-------------------------------------------------------------
-- 4. DELIVERY KPI SUMMARY
-------------------------------------------------------------

SELECT

    AVG
    (
        CAST(delivery_days AS DECIMAL(10,2))
    ) AS average_delivery_days,

    AVG
    (
        CAST(delivery_delay_days AS DECIMAL(10,2))
    ) AS average_delivery_delay_days,

    SUM
    (
        CASE
            WHEN is_late = 1
            THEN 1
            ELSE 0
        END
    ) AS late_sales_records,

    CAST
    (
        100.0 *
        SUM
        (
            CASE
                WHEN is_late = 1
                THEN 1
                ELSE 0
            END
        )
        /
        NULLIF(COUNT(*),0)

        AS DECIMAL(10,2)

    ) AS late_delivery_percentage

FROM gold.fact_sales;
GO


-------------------------------------------------------------
-- 5. REVIEW SCORE SUMMARY
-------------------------------------------------------------

SELECT

    review_score,

    COUNT(*) AS sales_records,

    CAST
    (
        100.0 * COUNT(*)
        /
        NULLIF
        (
            SUM(COUNT(*)) OVER(),
            0
        )

        AS DECIMAL(10,2)

    ) AS percentage_of_records

FROM gold.fact_sales

WHERE review_score IS NOT NULL

GROUP BY review_score

ORDER BY review_score;
GO


-------------------------------------------------------------
-- 6. MONTHLY SALES SUMMARY
-------------------------------------------------------------

SELECT

    dd.year,

    dd.month_number,

    dd.month_name,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    SUM(fs.price) AS product_revenue,

    SUM(fs.freight_value) AS freight_revenue,

    SUM(fs.total_value) AS gross_sales_value

FROM gold.fact_sales AS fs

INNER JOIN gold.dim_date AS dd

    ON fs.date_key = dd.date_key

GROUP BY

    dd.year,

    dd.month_number,

    dd.month_name

ORDER BY

    dd.year,

    dd.month_number;
GO


-------------------------------------------------------------
-- 7. SALES BY PRODUCT CATEGORY
-------------------------------------------------------------

SELECT

    dp.product_category_english,

    COUNT(DISTINCT fs.order_id) AS total_orders,

    SUM(fs.total_value) AS total_sales_value

FROM gold.fact_sales AS fs

INNER JOIN gold.dim_products AS dp

    ON fs.product_key = dp.product_key

GROUP BY

    dp.product_category_english

ORDER BY

    total_sales_value DESC;
GO