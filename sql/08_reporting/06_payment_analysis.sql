USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT:
Payment Method Analysis
===========================================================*/

SELECT

    fp.payment_type,

    COUNT(*) AS payment_transactions,

    COUNT(DISTINCT fp.order_id) AS total_orders,

    SUM(fp.payment_installments) AS total_installments,

    CAST(

        SUM(fp.payment_value)

        AS DECIMAL(18,2)

    ) AS total_payment_value,

    CAST(

        AVG(fp.payment_value)

        AS DECIMAL(18,2)

    ) AS average_payment_value

FROM gold.fact_payments AS fp

GROUP BY

    fp.payment_type

ORDER BY

    total_payment_value DESC;

GO