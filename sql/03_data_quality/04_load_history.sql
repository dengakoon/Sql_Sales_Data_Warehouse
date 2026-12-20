USE Olist_Datawarehouse;
GO

/*=========================================================
  POST LOAD VALIDATION
  PURPOSE:
      Verify all RAW tables were loaded successfully
      before starting Data Quality Validation.
=========================================================*/

PRINT '========================================';
PRINT 'RAW TABLE ROW COUNTS';
PRINT '========================================';

SELECT 'olist_customers_raw' AS TableName,
       COUNT(*) AS TotalRows
FROM bronze.olist_customers_raw

UNION ALL

SELECT 'olist_geolocation_raw',
       COUNT(*)
FROM bronze.olist_geolocation_raw

UNION ALL

SELECT 'olist_orders_raw',
       COUNT(*)
FROM bronze.olist_orders_raw

UNION ALL

SELECT 'olist_order_items_raw',
       COUNT(*)
FROM bronze.olist_order_items_raw

UNION ALL

SELECT 'olist_order_payments_raw',
       COUNT(*)
FROM bronze.olist_order_payments_raw

UNION ALL

SELECT 'olist_order_reviews_raw',
       COUNT(*)
FROM bronze.olist_order_reviews_raw

UNION ALL

SELECT 'olist_products_raw',
       COUNT(*)
FROM bronze.olist_products_raw

UNION ALL

SELECT 'olist_sellers_raw',
       COUNT(*)
FROM bronze.olist_sellers_raw

UNION ALL

SELECT 'olist_product_category_raw',
       COUNT(*)
FROM bronze.olist_product_category_raw;

GO

/*=========================================================
LATEST LOAD STATUS
=========================================================*/

SELECT
    BatchID,
    SourceTable,
    TableName,
    RowsInserted,
    Status,
    StartTime,
    EndTime,
    DurationSeconds
FROM bronze.Load_history
WHERE BatchID =
(
    SELECT MAX(BatchID)
    FROM bronze.Load_history
)
ORDER BY TableName;

GO

/*=========================================================
FAILED LOADS
=========================================================*/

SELECT
    BatchID,
    SourceTable,
    TableName,
    ErrorMessage
FROM bronze.Load_history
WHERE Status='FAILED'
ORDER BY StartTime DESC;

GO

/*=========================================================
VERIFY METADATA
=========================================================*/

SELECT
    id,
    file_name,
    table_name,
    load_status
FROM bronze.load_metadata
ORDER BY id;

GO