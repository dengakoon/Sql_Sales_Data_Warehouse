USE Olist_Datawarehouse;
GO

/*===========================================================
SCRIPT    : 01_bronze_validation.sql
LAYER     : Bronze
PURPOSE   : Validates Bronze layer row counts, null values,
            duplicates, and load history.
===========================================================*/

-------------------------------------------------------------
-- 1. BRONZE TABLE ROW COUNTS
-------------------------------------------------------------

SELECT
    'olist_customers' AS table_name,
    COUNT(*) AS row_count
FROM bronze.olist_customers

UNION ALL

SELECT
    'olist_geolocation',
    COUNT(*)
FROM bronze.olist_geolocation

UNION ALL

SELECT
    'olist_orders',
    COUNT(*)
FROM bronze.olist_orders

UNION ALL

SELECT
    'olist_order_items',
    COUNT(*)
FROM bronze.olist_order_items

UNION ALL

SELECT
    'olist_order_payments',
    COUNT(*)
FROM bronze.olist_order_payments

UNION ALL

SELECT
    'olist_order_reviews',
    COUNT(*)
FROM bronze.olist_order_reviews

UNION ALL

SELECT
    'olist_products',
    COUNT(*)
FROM bronze.olist_products

UNION ALL

SELECT
    'olist_sellers',
    COUNT(*)
FROM bronze.olist_sellers

UNION ALL

SELECT
    'olist_product_category',
    COUNT(*)
FROM bronze.olist_product_category;
GO


-------------------------------------------------------------
-- 2. REQUIRED KEY NULL CHECKS
-------------------------------------------------------------

SELECT
    'olist_customers.customer_id' AS validation_name,
    COUNT(*) AS invalid_rows
FROM bronze.olist_customers
WHERE customer_id IS NULL
   OR LTRIM(RTRIM(customer_id)) = ''

UNION ALL

SELECT
    'olist_orders.order_id',
    COUNT(*)
FROM bronze.olist_orders
WHERE order_id IS NULL
   OR LTRIM(RTRIM(order_id)) = ''

UNION ALL

SELECT
    'olist_order_items.order_id',
    COUNT(*)
FROM bronze.olist_order_items
WHERE order_id IS NULL
   OR LTRIM(RTRIM(order_id)) = ''

UNION ALL

SELECT
    'olist_order_items.product_id',
    COUNT(*)
FROM bronze.olist_order_items
WHERE product_id IS NULL
   OR LTRIM(RTRIM(product_id)) = ''

UNION ALL

SELECT
    'olist_order_items.seller_id',
    COUNT(*)
FROM bronze.olist_order_items
WHERE seller_id IS NULL
   OR LTRIM(RTRIM(seller_id)) = '';
GO


-------------------------------------------------------------
-- 3. DUPLICATE ORDER IDs
-------------------------------------------------------------

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM bronze.olist_orders
GROUP BY order_id
HAVING COUNT(*) > 1;
GO


-------------------------------------------------------------
-- 4. DUPLICATE ORDER ITEM KEYS
-------------------------------------------------------------

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM bronze.olist_order_items
GROUP BY
    order_id,
    order_item_id
HAVING COUNT(*) > 1;
GO


-------------------------------------------------------------
-- 5. DUPLICATE PAYMENT KEYS
-------------------------------------------------------------

SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS duplicate_count
FROM bronze.olist_order_payments
GROUP BY
    order_id,
    payment_sequential
HAVING COUNT(*) > 1;
GO


-------------------------------------------------------------
-- 6. BRONZE LOAD HISTORY
-------------------------------------------------------------

SELECT
    BatchID,
    SourceTable,
    TableName,
    StartTime,
    EndTime,
    DurationSeconds,
    RowsInserted,
    Status,
    ErrorMessage
FROM bronze.Load_history
ORDER BY
    BatchID DESC,
    ID DESC;
GO


-------------------------------------------------------------
-- 7. FAILED BRONZE LOADS
-------------------------------------------------------------

SELECT
    *
FROM bronze.Load_history
WHERE Status = 'FAILED'
ORDER BY ID DESC;
GO