USE Olist_Datawarehouse;
GO

/*===========================================================
REPORT:
Top 20 Best-Performing Products by Sales Value
===========================================================*/

SELECT TOP 20

    product_id,

    product_category_name,

    product_category_english,

    total_orders,

    total_items_sold,

    total_product_revenue,

    total_sales_value,

    average_product_price,

    average_review_score

FROM gold.vw_product_summary

WHERE total_items_sold > 0

ORDER BY

    total_sales_value DESC,

    total_items_sold DESC;

GO