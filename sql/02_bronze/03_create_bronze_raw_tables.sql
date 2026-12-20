/*
===============================================================================
Script:      02_create_bronze_raw_tables.sql
Purpose:     Create raw landing tables for Olist CSV files.

Description:
             Provides flexible raw tables for loading source files before
             type conversion and standardization into Bronze tables.

Project:     Olist SQL Data Warehouse
===============================================================================
*/



USE Olist_Datawarehouse;
GO

/* =========================================================
   1. CUSTOMERS RAW
========================================================= */
IF OBJECT_ID('bronze.olist_customers_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_customers_raw;
GO

CREATE TABLE bronze.olist_customers_raw (
    customer_id NVARCHAR(MAX),
    customer_unique_id NVARCHAR(MAX),
    customer_zip_code_prefix NVARCHAR(MAX),
    customer_city NVARCHAR(MAX),
    customer_state NVARCHAR(MAX)
);
GO


/* =========================================================
   2. GEOLOCATION RAW
========================================================= */
IF OBJECT_ID('bronze.olist_geolocation_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_geolocation_raw;
GO

CREATE TABLE bronze.olist_geolocation_raw (
    geolocation_zip_code_prefix NVARCHAR(MAX),
    geolocation_lat NVARCHAR(MAX),
    geolocation_lng NVARCHAR(MAX),
    geolocation_city NVARCHAR(MAX),
    geolocation_state NVARCHAR(MAX)
);
GO


/* =========================================================
   3. ORDER ITEMS RAW
========================================================= */
IF OBJECT_ID('bronze.olist_order_items_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_order_items_raw;
GO

CREATE TABLE bronze.olist_order_items_raw (
    order_id NVARCHAR(MAX),
    order_item_id NVARCHAR(MAX),
    product_id NVARCHAR(MAX),
    seller_id NVARCHAR(MAX),
    shipping_limit_date NVARCHAR(MAX),
    price NVARCHAR(MAX),
    freight_value NVARCHAR(MAX)
);
GO


/* =========================================================
   4. ORDER PAYMENTS RAW
========================================================= */
IF OBJECT_ID('bronze.olist_order_payments_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_order_payments_raw;
GO

CREATE TABLE bronze.olist_order_payments_raw (
    order_id NVARCHAR(MAX),
    payment_sequential NVARCHAR(MAX),
    payment_type NVARCHAR(MAX),
    payment_installments NVARCHAR(MAX),
    payment_value NVARCHAR(MAX)
);
GO


/* =========================================================
   5. ORDER REVIEWS RAW
========================================================= */
IF OBJECT_ID('bronze.olist_order_reviews_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_order_reviews_raw;
GO

CREATE TABLE bronze.olist_order_reviews_raw (
    review_id NVARCHAR(MAX),
    order_id NVARCHAR(MAX),
    review_score NVARCHAR(MAX),
    review_comment_title NVARCHAR(MAX),
    review_comment_message NVARCHAR(MAX),
    review_creation_date NVARCHAR(MAX),
    review_answer_timestamp NVARCHAR(MAX)
);
GO


/* =========================================================
   6. ORDERS RAW
========================================================= */
IF OBJECT_ID('bronze.olist_orders_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_orders_raw;
GO

CREATE TABLE bronze.olist_orders_raw (
    order_id NVARCHAR(MAX),
    customer_id NVARCHAR(MAX),
    order_status NVARCHAR(MAX),
    order_purchase_timestamp NVARCHAR(MAX),
    order_approved_at NVARCHAR(MAX),
    order_delivered_carrier_date NVARCHAR(MAX),
    order_delivered_customer_date NVARCHAR(MAX),
    order_estimated_delivery_date NVARCHAR(MAX)
);
GO


/* =========================================================
   7. PRODUCT CATEGORY RAW
========================================================= */
IF OBJECT_ID('bronze.olist_product_category_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_product_category_raw;
GO

CREATE TABLE bronze.olist_product_category_raw (
    product_category_name NVARCHAR(MAX),
    product_category_name_english NVARCHAR(MAX)
);
GO


/* =========================================================
   8. PRODUCTS RAW
========================================================= */
IF OBJECT_ID('bronze.olist_products_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_products_raw;
GO

CREATE TABLE bronze.olist_products_raw (
    product_id NVARCHAR(MAX),
    product_category_name NVARCHAR(MAX),
    product_name_lenght NVARCHAR(MAX),
    product_description_lenght NVARCHAR(MAX),
    product_photos_qty NVARCHAR(MAX),
    product_weight_g NVARCHAR(MAX),
    product_length_cm NVARCHAR(MAX),
    product_height_cm NVARCHAR(MAX),
    product_width_cm NVARCHAR(MAX)
);
GO


/* =========================================================
   9. SELLERS RAW
========================================================= */
IF OBJECT_ID('bronze.olist_sellers_raw', 'U') IS NOT NULL
    DROP TABLE bronze.olist_sellers_raw;
GO

CREATE TABLE bronze.olist_sellers_raw (
    seller_id NVARCHAR(MAX),
    seller_zip_code_prefix NVARCHAR(MAX),
    seller_city NVARCHAR(MAX),
    seller_state NVARCHAR(MAX)
);
GO