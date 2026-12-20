USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT:
Top 20 Customers by Total Customer Value
===========================================================*/

SELECT TOP 20

    customer_id,

    customer_unique_id,

    customer_city,

    customer_state,

    total_orders,

    total_items,

    total_customer_value,

    average_review_score

FROM gold.vw_customer_summary

WHERE total_orders > 0

ORDER BY

    total_customer_value DESC,

    total_orders DESC;

GO