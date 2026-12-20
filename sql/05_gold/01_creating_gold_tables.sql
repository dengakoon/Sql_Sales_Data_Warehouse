/*
===============================================================================
Script:      01_create_gold_tables.sql
Purpose:     Create the Gold-layer dimensional model and fact tables.

Description:
             Creates the Gold star schema used for analytical reporting.
             Defines customer, product, seller, and date dimensions together
             with sales and payment fact tables.

             The script also creates supporting indexes, primary and foreign
             key relationships, and uniqueness constraints to enforce
             dimensional integrity and improve analytical query performance.

Project:     Olist SQL Data Warehouse
Layer:       Gold
Model:       Star Schema
Load Type:   Full Refresh
===============================================================================
*/

USE Olist_Datawarehouse;
GO
IF OBJECT_ID('gold.fact_sales','U') IS NOT NULL
    DROP TABLE gold.fact_sales;

IF OBJECT_ID('gold.fact_payments','U') IS NOT NULL
    DROP TABLE gold.fact_payments;

IF OBJECT_ID('gold.dim_customers','U') IS NOT NULL
    DROP TABLE gold.dim_customers;

IF OBJECT_ID('gold.dim_products','U') IS NOT NULL
    DROP TABLE gold.dim_products;

IF OBJECT_ID('gold.dim_sellers','U') IS NOT NULL
    DROP TABLE gold.dim_sellers;

IF OBJECT_ID('gold.dim_date','U') IS NOT NULL
    DROP TABLE gold.dim_date;

GO
CREATE TABLE gold.dim_customers (
    customer_key INT IDENTITY(1,1) PRIMARY KEY,
    customer_id CHAR(32) NOT NULL,
    customer_unique_id CHAR(32) NOT NULL,
    customer_zip_code_prefix CHAR(5),
    customer_city NVARCHAR(100) NOT NULL,
    customer_state CHAR(2) NOT NULL
);
GO

CREATE TABLE gold.dim_products
(
    product_key INT IDENTITY(1,1) PRIMARY KEY,

    product_id CHAR(32) NOT NULL,

    product_category_name NVARCHAR(100),

    product_category_english NVARCHAR(100),

    product_name_length INT,

    product_description_length INT,

    product_photos_qty INT,

    product_weight_g INT,

    product_length_cm INT,

    product_height_cm INT,

    product_width_cm INT
);
GO

CREATE TABLE gold.dim_sellers (
    seller_key INT IDENTITY(1,1) PRIMARY KEY,
    seller_id CHAR(32) NOT NULL,
    seller_city NVARCHAR(100) NOT NULL,
    seller_state CHAR(2) NOT NULL
);
GO

CREATE TABLE gold.dim_date
(
    date_key INT PRIMARY KEY,

    full_date DATE NOT NULL,

    day_number INT,

    day_name NVARCHAR(20),

    day_of_week INT,

    week_of_year INT,

    month_number INT,

    month_name NVARCHAR(20),

    quarter INT,

    year INT,

    is_weekend BIT,

    month_start_date DATE,

    month_end_date DATE
);
GO
CREATE TABLE gold.fact_sales (
    sales_key INT IDENTITY(1,1) PRIMARY KEY,

    customer_key INT NOT NULL,
    product_key INT NOT NULL,
    seller_key INT NOT NULL,
    date_key INT NOT NULL,

    order_id NVARCHAR(50),
    order_item_id INT,

    price DECIMAL(10,2) NOT NULL,
    freight_value DECIMAL(10,2) NOT NULL,
    total_value AS (ISNULL(price,0)+ISNULL(freight_value,0)),
    order_count TINYINT NOT NULL DEFAULT 1,
    review_score INT,
    delivery_days INT,
    delivery_delay_days INT,
    is_late BIT NOT NULL DEFAULT 0,

    load_datetime DATETIME2(0) DEFAULT SYSDATETIME()
);
GO
CREATE TABLE gold.fact_payments (
    payment_key INT IDENTITY(1,1) PRIMARY KEY,

    customer_key INT NOT NULL,
    date_key INT NOT NULL,

    order_id CHAR(32) NOT NULL,
    payment_sequential INT NOT NULL,

    payment_type NVARCHAR(50) NOT NULL,
    payment_installments INT NOT NULL,
    payment_value DECIMAL(10,2) NOT NULL,

    load_datetime DATETIME2(0) DEFAULT SYSDATETIME()
);
----------------------------------------------------
-- ADD INDEXES FOR FACT TABLE
-- improves query performance
----------------------------------------------------
CREATE INDEX idx_fact_customer ON gold.fact_sales(customer_key);
CREATE INDEX idx_fact_product ON gold.fact_sales(product_key);
CREATE INDEX idx_fact_seller ON gold.fact_sales(seller_key);
CREATE INDEX idx_fact_date ON gold.fact_sales(date_key);

CREATE INDEX idx_payment_customer
ON gold.fact_payments(customer_key);

CREATE INDEX idx_payment_date
ON gold.fact_payments(date_key);
GO

----------------------------------------------------
-- ADD FOREIGN KEY CONSTRAINTS
----------------------------------------------------
ALTER TABLE gold.fact_sales
ADD CONSTRAINT FK_FactSales_DimCustomer
FOREIGN KEY (customer_key)
REFERENCES gold.dim_customers(customer_key);
GO

ALTER TABLE gold.fact_sales
ADD CONSTRAINT FK_FactSales_DimProduct
FOREIGN KEY (product_key)
REFERENCES gold.dim_products(product_key);
GO

ALTER TABLE gold.fact_sales
ADD CONSTRAINT FK_FactSales_DimSeller
FOREIGN KEY (seller_key)
REFERENCES gold.dim_sellers(seller_key);
GO

ALTER TABLE gold.fact_sales
ADD CONSTRAINT FK_FactSales_DimDate
FOREIGN KEY (date_key)
REFERENCES gold.dim_date(date_key);
GO
----------------------------------------------------
-- ADD FOREIGN KEY CONSTRAINTS TO FACT PAYMENTS
----------------------------------------------------

ALTER TABLE gold.fact_payments
ADD CONSTRAINT FK_FactPayments_DimCustomer
FOREIGN KEY (customer_key)
REFERENCES gold.dim_customers(customer_key);
GO

ALTER TABLE gold.fact_payments
ADD CONSTRAINT FK_FactPayments_DimDate
FOREIGN KEY (date_key)
REFERENCES gold.dim_date(date_key);
GO

----------------------------------------------------
-- OPTIONAL: ADD UNIQUE CONSTRAINTS ON DIMENSIONS
-- ensures data quality
----------------------------------------------------
ALTER TABLE gold.fact_sales
ADD CONSTRAINT UQ_FactSales_OrderItem
UNIQUE (order_id, order_item_id);

ALTER TABLE gold.fact_payments
ADD CONSTRAINT UQ_FactPayments_OrderPayment
UNIQUE (order_id, payment_sequential);


ALTER TABLE gold.dim_customers
ADD CONSTRAINT UQ_DimCustomers_CustomerID UNIQUE(customer_id);

ALTER TABLE gold.dim_products
ADD CONSTRAINT UQ_DimProducts_ProductID UNIQUE(product_id);

ALTER TABLE gold.dim_sellers
ADD CONSTRAINT UQ_DimSellers_SellerID UNIQUE(seller_id);
GO