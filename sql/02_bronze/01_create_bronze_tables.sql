/*
===============================================================================
Script:      01_create_bronze_tables.sql
Purpose:     Create the Bronze-layer tables for Olist source data.

Description:
             Defines typed Bronze tables used to store raw source data before
             transformation into the Silver layer.

Project:     Olist SQL Data Warehouse
===============================================================================
*/

USE Olist_Datawarehouse;
GO

----------------------------------------------------------
-- 1. CUSTOMERS
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_customers','U') IS NOT NULL
    DROP TABLE bronze.olist_customers;
GO

CREATE TABLE bronze.olist_customers(
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city NVARCHAR(50),
    customer_state CHAR(2),
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO

----------------------------------------------------------
-- 2. GEOLOCATION
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_geolocation','U') IS NOT NULL
    DROP TABLE bronze.olist_geolocation;
GO

CREATE TABLE bronze.olist_geolocation(
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat DECIMAL(10,8),
    geolocation_lng DECIMAL(12,8),
    geolocation_city NVARCHAR(50),
    geolocation_state VARCHAR(50),
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO

----------------------------------------------------------
-- 3. ORDER ITEMS
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_order_items','U') IS NOT NULL
    DROP TABLE bronze.olist_order_items;
GO

CREATE TABLE bronze.olist_order_items(
    order_id VARCHAR(50),
    order_item_id TINYINT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME2,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO

----------------------------------------------------------
-- 4. ORDER PAYMENTS
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_order_payments','U') IS NOT NULL
    DROP TABLE bronze.olist_order_payments;
GO

CREATE TABLE bronze.olist_order_payments(
    order_id VARCHAR(50),
    payment_sequential TINYINT,
    payment_type VARCHAR(50),
    payment_installments SMALLINT,
    payment_value DECIMAL(10,2),
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO

----------------------------------------------------------
-- 5. ORDER REVIEWS
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_order_reviews','U') IS NOT NULL
    DROP TABLE bronze.olist_order_reviews;
GO

CREATE TABLE bronze.olist_order_reviews(
    review_id NVARCHAR(255),
    order_id NVARCHAR(255),   
    review_score TINYINT,
    review_comment_title NVARCHAR(100),
    review_comment_message NVARCHAR(MAX),
    review_creation_date DATETIME2,
    review_answer_timestamp DATETIME2,
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO

----------------------------------------------------------
-- 6. ORDERS
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_orders','U') IS NOT NULL
    DROP TABLE bronze.olist_orders;
GO

CREATE TABLE bronze.olist_orders(
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status NVARCHAR(50),
    order_purchase_timestamp DATETIME2,
    order_approved_at DATETIME2,
    order_delivered_carrier_date DATETIME2,
    order_delivered_customer_date DATETIME2,
    order_estimated_delivery_date DATETIME2,
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO

----------------------------------------------------------
-- 7. PRODUCTS
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_products','U') IS NOT NULL
    DROP TABLE bronze.olist_products;
GO

CREATE TABLE bronze.olist_products(
    product_id VARCHAR(50),
    product_category_name NVARCHAR(50),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty TINYINT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT,
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO

----------------------------------------------------------
-- 8. SELLERS
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_sellers','U') IS NOT NULL
    DROP TABLE bronze.olist_sellers;
GO

CREATE TABLE bronze.olist_sellers(
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(10),
    seller_city NVARCHAR(100),
    seller_state VARCHAR(50),
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO

----------------------------------------------------------
-- 9. PRODUCT CATEGORY
----------------------------------------------------------
IF OBJECT_ID('bronze.olist_product_category','U') IS NOT NULL
    DROP TABLE bronze.olist_product_category;
GO

CREATE TABLE bronze.olist_product_category(
    product_category_name NVARCHAR(50),
    product_category_name_english NVARCHAR(50),
    load_datetime DATETIME2 DEFAULT GETDATE(),
    source_system NVARCHAR(100),
    batch_id INT
);
GO