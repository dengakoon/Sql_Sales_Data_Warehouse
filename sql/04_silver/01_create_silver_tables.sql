USE Olist_Datawarehouse;
GO
/*===========================================================
TABLE      : silver.olist_customers
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores cleansed customer records after validation and standardization.
SOURCE     : bronze.olist_customers
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 1. SILVER CUSTOMERS
------------------------------------------------------------
IF OBJECT_ID('silver.olist_customers','U') IS NOT NULL
    DROP TABLE silver.olist_customers;
GO

CREATE TABLE silver.olist_customers (
    customer_id CHAR(32) NOT NULL,
    customer_unique_id CHAR(32) NOT NULL,
    customer_zip_code_prefix CHAR(5) NULL,
    customer_city NVARCHAR(50) NULL,
    customer_state CHAR(2) NULL,
    load_datetime DATETIME2(0) NULL,
    source_system NVARCHAR(50) NULL,
    batch_id INT NULL,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id)
);
GO
/*===========================================================
TABLE      : silver.olist_geolocation
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores cleansed geolocation data with standardized city, state, and ZIP code information.
SOURCE     : bronze.olist_geolocation
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 2. SILVER GEOLOCATION
------------------------------------------------------------
IF OBJECT_ID('silver.olist_geolocation','U') IS NOT NULL
    DROP TABLE silver.olist_geolocation;
GO

CREATE TABLE silver.olist_geolocation (
    geolocation_zip_code_prefix CHAR(5) NULL,
    geolocation_lat DECIMAL(9,6) NULL,
    geolocation_lng DECIMAL(9,6) NULL,
    geolocation_city NVARCHAR(80) NULL,
    geolocation_state CHAR(2) NULL,
    load_datetime DATETIME2(0) NULL,
    source_system NVARCHAR(50) NULL,
    batch_id INT NULL
);
GO
/*===========================================================
TABLE      : silver.olist_order_items
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores cleansed order item records with validated product, seller, pricing, and shipping information.
SOURCE     : bronze.olist_order_items
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 3. SILVER ORDER ITEMS
------------------------------------------------------------
IF OBJECT_ID('silver.olist_order_items','U') IS NOT NULL
    DROP TABLE silver.olist_order_items;
GO

CREATE TABLE silver.olist_order_items (
    order_id CHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    duplicate_item_flag BIT NULL,
    product_id CHAR(32) NULL,
    seller_id CHAR(32) NULL,
    shipping_limit_date DATETIME NULL,
    price DECIMAL(10,2) NULL,
    freight_value DECIMAL(10,2) NULL,
    freight_exceeds_price_flag BIT NULL,
    load_datetime DATETIME2(0) NULL,
    source_system NVARCHAR(50) NULL,
    batch_id INT NULL,

    CONSTRAINT pk_order_items
    PRIMARY KEY(order_id, order_item_id)

);
GO
/*===========================================================
TABLE      : silver.olist_order_payments
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores validated customer payment transactions with standardized payment information and quality flags.
SOURCE     : bronze.olist_order_payments
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 4. SILVER ORDER PAYMENTS
------------------------------------------------------------
IF OBJECT_ID('silver.olist_order_payments','U') IS NOT NULL
    DROP TABLE silver.olist_order_payments;
GO

CREATE TABLE silver.olist_order_payments (
    order_id CHAR(32) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type NVARCHAR(50) NULL,
    payment_installments INT NULL,
    payment_value DECIMAL(10,2) NULL,
    duplicate_sequential_flag BIT NULL,
    type_not_defined_flag BIT NULL,
    installments_zero_flag BIT NULL,
    value_zero_flag BIT NULL,
    load_datetime DATETIME2(0) NULL,
    source_system NVARCHAR(50) NULL,
    batch_id INT NULL,
    CONSTRAINT pk_order_payments PRIMARY KEY (order_id, payment_sequential)
);
GO
/*===========================================================
TABLE      : silver.olist_orders
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores cleansed order records after validation and business rule checks.
SOURCE     : bronze.olist_orders
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 5. SILVER ORDERS
------------------------------------------------------------
IF OBJECT_ID('silver.olist_orders','U') IS NOT NULL
    DROP TABLE silver.olist_orders;
GO

CREATE TABLE silver.olist_orders (
    order_id CHAR(32) NOT NULL,
    customer_id CHAR(32) NOT NULL,
    order_status NVARCHAR(50) NULL,

    order_purchase_timestamp DATETIME2(0) NULL,
    order_approved_at DATETIME2(0) NULL,
    order_delivered_carrier_date DATETIME NULL,
    order_delivered_customer_date DATETIME NULL,
    order_estimated_delivery_date DATETIME NULL,

    approved_missing_flag BIT NULL,
    carrier_missing_flag BIT NULL,
    delivered_missing_flag BIT NULL,

    purchase_vs_carrier_anomaly BIT NULL,
    approved_vs_carrier_anomaly BIT NULL,
    approved_vs_delivered_anomaly BIT NULL,
    approved_vs_estimated_date BIT NULL,
    carrier_vs_approved BIT NULL,
    carrier_vs_purchase BIT NULL,
    carrier_vs_delivered BIT NULL,
    delivered_vs_carrier BIT NULL,
    delivered_vs_purchase BIT NULL,
    delivered_vs_approved BIT NULL,

    load_datetime DATETIME2(0) NULL,
    source_system NVARCHAR(50) NULL,
    batch_id INT NULL,
    CONSTRAINT pk_orders
    PRIMARY KEY (order_id)
);
GO
/*===========================================================
TABLE      : silver.olist_products
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores cleansed product master data with standardized attributes and data quality indicators.
SOURCE     : bronze.olist_products
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 6. SILVER PRODUCTS
------------------------------------------------------------
IF OBJECT_ID('silver.olist_products','U') IS NOT NULL
    DROP TABLE silver.olist_products;
GO

CREATE TABLE silver.olist_products (
    product_id CHAR(32) NOT NULL,
    product_category_name NVARCHAR(100) NULL,

    product_category_missing_flag BIT NULL,
    name_length_missing_flag BIT NULL,
    description_length_missing_flag BIT NULL,
    photos_missing_flag BIT NULL,
    weight_missing_flag BIT NULL,
    length_missing_flag BIT NULL,
    height_missing_flag BIT NULL,
    width_missing_flag BIT NULL,

    product_name_length INT NULL,
    product_description_length INT NULL,
    product_photos_qty INT NULL,
    product_weight_g INT NULL,
    product_length_cm INT NULL,
    product_height_cm INT NULL,
    product_width_cm INT NULL,

    length_zero_flag BIT NULL,
    height_zero_flag BIT NULL,
    width_zero_flag BIT NULL,
    photos_zero_flag BIT NULL,
    weight_zero_flag BIT NULL,
    name_length_zero_flag BIT NULL,
    description_length_zero_flag BIT NULL,

    load_datetime DATETIME2(0) NULL,
    source_system NVARCHAR(50) NULL,
    batch_id INT NULL,

    CONSTRAINT pk_products PRIMARY KEY (product_id)
);
GO
/*===========================================================
TABLE      : silver.olist_sellers
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores validated seller master records with standardized location information.
SOURCE     : bronze.olist_sellers
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 7. SILVER SELLERS
------------------------------------------------------------
IF OBJECT_ID('silver.olist_sellers','U') IS NOT NULL
    DROP TABLE silver.olist_sellers;
GO

CREATE TABLE silver.olist_sellers (
    seller_id CHAR(32) NOT NULL,
    seller_zip_code_prefix CHAR(5) NULL,
    seller_city NVARCHAR(100) NULL,
    seller_state CHAR(2) NULL,
    load_datetime DATETIME2(0) NULL,
    source_system NVARCHAR(50) NULL,
    batch_id INT NULL,
    CONSTRAINT pk_sellers PRIMARY KEY (seller_id)
);
GO
/*===========================================================
TABLE      : silver.olist_product_category
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores standardized Portuguese-to-English product category mappings used by product dimension records.
SOURCE     : bronze.olist_product_category
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 8. SILVER PRODUCT CATEGORY
------------------------------------------------------------
IF OBJECT_ID('silver.olist_product_category','U') IS NOT NULL
    DROP TABLE silver.olist_product_category;
GO

CREATE TABLE silver.olist_product_category (
    product_category_name NVARCHAR(50) NOT NULL,
    product_category_name_english NVARCHAR(50) NULL,
    load_datetime DATETIME2(0),
    source_system NVARCHAR(50),
    batch_id INT,
    CONSTRAINT pk_product_category PRIMARY KEY (product_category_name)
);
GO
/*===========================================================
TABLE      : silver.olist_order_reviews
LAYER      : Silver
AUTHOR     : Deng Akoon Majok
PURPOSE    : Stores validated customer review records with cleansed review text, ratings, and review timestamps.
SOURCE     : bronze.olist_order_reviews
LOAD TYPE  : Full Refresh
===========================================================*/
------------------------------------------------------------
-- 9. SILVER ORDER REVIEWS
------------------------------------------------------------
IF OBJECT_ID('silver.olist_order_reviews','U') IS NOT NULL
    DROP TABLE silver.olist_order_reviews;
GO

CREATE TABLE silver.olist_order_reviews (
    review_id CHAR(32) NOT NULL,
    order_id  CHAR(32) NOT NULL,
    review_score INT NULL,
    review_comment_title NVARCHAR(100) NULL,
    review_comment_message NVARCHAR(MAX) NULL,
    review_creation_date DATETIME NULL,
    review_answer_timestamp DATETIME2(0) NULL,
    review_title_missing_flag BIT NULL,
    review_message_missing_flag BIT NULL,
    load_datetime DATETIME2(0) NULL,
    source_system NVARCHAR(50) NULL,
    batch_id INT NULL,
    CONSTRAINT pk_reviews PRIMARY KEY (review_id)
);
GO