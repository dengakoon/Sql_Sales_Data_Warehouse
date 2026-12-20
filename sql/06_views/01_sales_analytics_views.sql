USE Olist_Datawarehouse;
GO

/*===========================================================
VIEW      : gold.vw_sales_summary
LAYER     : Gold Analytics
AUTHOR    : Deng Akoon Majok

PURPOSE   :
Provides a reusable sales analytics dataset by joining:

    - Fact Sales
    - Customer Dimension
    - Product Dimension
    - Seller Dimension
    - Date Dimension

GRAIN:
One row represents one order item.
===========================================================*/

CREATE OR ALTER VIEW gold.vw_sales_summary
AS

SELECT

    ---------------------------------------------------------
    -- ORDER INFORMATION
    ---------------------------------------------------------

    fs.sales_key,

    fs.order_id,

    fs.order_item_id,

    ---------------------------------------------------------
    -- DATE INFORMATION
    ---------------------------------------------------------

    dd.date_key,

    dd.full_date AS order_date,

    dd.year,

    dd.quarter,

    dd.month_number,

    dd.month_name,

    ---------------------------------------------------------
    -- CUSTOMER INFORMATION
    ---------------------------------------------------------

    dc.customer_key,

    dc.customer_id,

    dc.customer_unique_id,

    dc.customer_city,

    dc.customer_state,

    ---------------------------------------------------------
    -- PRODUCT INFORMATION
    ---------------------------------------------------------

    dp.product_key,

    dp.product_id,

    dp.product_category_name,

    dp.product_category_english,

    ---------------------------------------------------------
    -- SELLER INFORMATION
    ---------------------------------------------------------

    ds.seller_key,

    ds.seller_id,

    ds.seller_city,

    ds.seller_state,

    ---------------------------------------------------------
    -- SALES MEASURES
    ---------------------------------------------------------

    fs.price,

    fs.freight_value,

    fs.total_value,

    fs.order_count,

    ---------------------------------------------------------
    -- CUSTOMER REVIEW
    ---------------------------------------------------------

    fs.review_score,

    ---------------------------------------------------------
    -- DELIVERY MEASURES
    ---------------------------------------------------------

    fs.delivery_days,

    fs.delivery_delay_days,

    fs.is_late,

    ---------------------------------------------------------
    -- ETL INFORMATION
    ---------------------------------------------------------

    fs.load_datetime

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