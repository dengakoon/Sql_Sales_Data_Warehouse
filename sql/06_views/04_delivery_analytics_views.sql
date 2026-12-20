USE Olist_Datawarehouse;
GO

/*===========================================================
VIEW      : gold.vw_delivery_summary
LAYER     : Gold Analytics
AUTHOR    : Deng Akoon Majok

PURPOSE   :
Provides delivery performance and customer review analytics.

GRAIN:
One row represents one sales order item.
===========================================================*/

CREATE OR ALTER VIEW gold.vw_delivery_summary
AS

SELECT

    ---------------------------------------------------------
    -- ORDER INFORMATION
    ---------------------------------------------------------

    fs.order_id,

    fs.order_item_id,

    ---------------------------------------------------------
    -- DATE INFORMATION
    ---------------------------------------------------------

    dd.full_date AS order_date,

    dd.year,

    dd.quarter,

    dd.month_number,

    dd.month_name,

    ---------------------------------------------------------
    -- CUSTOMER LOCATION
    ---------------------------------------------------------

    dc.customer_city,

    dc.customer_state,

    ---------------------------------------------------------
    -- SELLER LOCATION
    ---------------------------------------------------------

    ds.seller_city,

    ds.seller_state,

    ---------------------------------------------------------
    -- PRODUCT INFORMATION
    ---------------------------------------------------------

    dp.product_category_name,

    dp.product_category_english,

    ---------------------------------------------------------
    -- DELIVERY MEASURES
    ---------------------------------------------------------

    fs.delivery_days,

    fs.delivery_delay_days,

    fs.is_late,

    ---------------------------------------------------------
    -- CUSTOMER REVIEW
    ---------------------------------------------------------

    fs.review_score,

    ---------------------------------------------------------
    -- SALES VALUE
    ---------------------------------------------------------

    fs.total_value

FROM gold.fact_sales AS fs

INNER JOIN gold.dim_customers AS dc

    ON fs.customer_key = dc.customer_key

INNER JOIN gold.dim_products AS dp

    ON fs.product_key = dp.product_key

INNER JOIN gold.dim_sellers AS ds

    ON fs.seller_key = ds.seller_key

INNER JOIN gold.dim_date AS dd

    ON fs.date_key = dd.date_key;

GO