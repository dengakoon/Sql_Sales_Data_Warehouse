aUSE Olist_Datawarehouse;
GO

/*===========================================================
VIEW      : gold.vw_product_summary
LAYER     : Gold Analytics
AUTHOR    : Deng Akoon Majok

PURPOSE   :
Provides product-level performance analytics.

GRAIN:
One row represents one product.
===========================================================*/

CREATE OR ALTER VIEW gold.vw_product_summary
AS

SELECT

    ---------------------------------------------------------
    -- PRODUCT INFORMATION
    ---------------------------------------------------------

    dp.product_key,

    dp.product_id,

    dp.product_category_name,

    dp.product_category_english,

    ---------------------------------------------------------
    -- PRODUCT ATTRIBUTES
    ---------------------------------------------------------

    dp.product_name_length,

    dp.product_description_length,

    dp.product_photos_qty,

    dp.product_weight_g,

    dp.product_length_cm,

    dp.product_height_cm,

    dp.product_width_cm,

    ---------------------------------------------------------
    -- PRODUCT SALES METRICS
    ---------------------------------------------------------

    COUNT(DISTINCT fs.order_id) AS total_orders,

    COUNT(fs.sales_key) AS total_items_sold,

    CAST(

        COALESCE(
            SUM(fs.price),
            0
        )

        AS DECIMAL(18,2)

    ) AS total_product_revenue,

    CAST(

        COALESCE(
            SUM(fs.freight_value),
            0
        )

        AS DECIMAL(18,2)

    ) AS total_freight_revenue,

    CAST(

        COALESCE(
            SUM(fs.total_value),
            0
        )

        AS DECIMAL(18,2)

    ) AS total_sales_value,

    CAST(

        COALESCE(
            AVG(fs.price),
            0
        )

        AS DECIMAL(18,2)

    ) AS average_product_price,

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

    ) AS average_review_score

FROM gold.dim_products AS dp

LEFT JOIN gold.fact_sales AS fs

    ON dp.product_key = fs.product_key

GROUP BY

    dp.product_key,

    dp.product_id,

    dp.product_category_name,

    dp.product_category_english,

    dp.product_name_length,

    dp.product_description_length,

    dp.product_photos_qty,

    dp.product_weight_g,

    dp.product_length_cm,

    dp.product_height_cm,

    dp.product_width_cm;

GO