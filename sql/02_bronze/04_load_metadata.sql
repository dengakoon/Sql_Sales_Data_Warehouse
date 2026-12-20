/*
===============================================================================
Script:      04_load_metadata.sql
Purpose:     Configure Bronze source-to-table loading metadata.

Description:
             Defines source files, raw tables, Bronze tables, and load
             configuration used by the metadata-driven ingestion process.

Project:     Olist SQL Data Warehouse
===============================================================================
*/

USE Olist_Datawarehouse;
GO

TRUNCATE TABLE bronze.load_metadata;

INSERT INTO bronze.load_metadata
(
    file_name,
    table_schema,
    table_name
)
VALUES
('olist_customers_dataset.csv','bronze','olist_customers_raw'),
('olist_geolocation_dataset.csv','bronze','olist_geolocation_raw'),
('olist_orders_dataset.csv','bronze','olist_orders_raw'),
('olist_order_items_dataset.csv','bronze','olist_order_items_raw'),
('olist_order_payments_dataset.csv','bronze','olist_order_payments_raw'),
('olist_order_reviews_dataset.csv','bronze','olist_order_reviews_raw'),
('olist_products_dataset.csv','bronze','olist_products_raw'),
('olist_sellers_dataset.csv','bronze','olist_sellers_raw'),
('product_category_name_translation.csv','bronze','olist_product_category_raw');
GO

TRUNCATE TABLE bronze.Bronze_Load_Config;
GO

INSERT INTO bronze.Bronze_Load_Config
(Raw_Table, Bronze_Table)
VALUES
('bronze.olist_customers_raw','bronze.olist_customers'),
('bronze.olist_geolocation_raw','bronze.olist_geolocation'),
('bronze.olist_orders_raw','bronze.olist_orders'),
('bronze.olist_order_items_raw','bronze.olist_order_items'),
('bronze.olist_order_payments_raw','bronze.olist_order_payments'),
('bronze.olist_order_reviews_raw','bronze.olist_order_reviews'),
('bronze.olist_products_raw','bronze.olist_products'),
('bronze.olist_sellers_raw','bronze.olist_sellers'),
('bronze.olist_product_category_raw','bronze.olist_product_category');
GO

