USE Olist_Datawarehouse;
GO

/*===========================================================
SCRIPT    : 02_silver_validation.sql
LAYER     : Silver
PURPOSE   : Validates Silver row counts, duplicate business
            keys, required values, and pipeline history.
===========================================================*/

-------------------------------------------------------------
-- 1. SILVER TABLE ROW COUNTS
-------------------------------------------------------------

SELECT
    'olist_customers' AS table_name,
    COUNT(*) AS row_count
FROM silver.olist_customers

UNION ALL

SELECT
    'olist_geolocation',
    COUNT(*)
FROM silver.olist_geolocation

UNION ALL

SELECT
    'olist_orders',
    COUNT(*)
FROM silver.olist_orders

UNION ALL

SELECT
    'olist_order_items',
    COUNT(*)
FROM silver.olist_order_items

UNION ALL

SELECT
    'olist_order_payments',
    COUNT(*)
FROM silver.olist_order_payments

UNION ALL

SELECT
    'olist_order_reviews',
    COUNT(*)
FROM silver.olist_order_reviews

UNION ALL

SELECT
    'olist_products',
    COUNT(*)
FROM silver.olist_products

UNION ALL

SELECT
    'olist_sellers',
    COUNT(*)
FROM silver.olist_sellers

UNION ALL

SELECT
    'olist_product_category',
    COUNT(*)
FROM silver.olist_product_category;
GO


-------------------------------------------------------------
-- 2. DUPLICATE CUSTOMER IDS
-------------------------------------------------------------

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM silver.olist_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;
GO


-------------------------------------------------------------
-- 3. DUPLICATE ORDER IDS
-------------------------------------------------------------

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM silver.olist_orders
GROUP BY order_id
HAVING COUNT(*) > 1;
GO


-------------------------------------------------------------
-- 4. DUPLICATE ORDER ITEM BUSINESS KEYS
-------------------------------------------------------------

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM silver.olist_order_items
GROUP BY
    order_id,
    order_item_id
HAVING COUNT(*) > 1;
GO


-------------------------------------------------------------
-- 5. DUPLICATE PAYMENT BUSINESS KEYS
-------------------------------------------------------------

SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS duplicate_count
FROM silver.olist_order_payments
GROUP BY
    order_id,
    payment_sequential
HAVING COUNT(*) > 1;
GO


-------------------------------------------------------------
-- 6. INVALID REVIEW SCORES
-------------------------------------------------------------

SELECT
    COUNT(*) AS invalid_review_rows
FROM silver.olist_order_reviews
WHERE review_score NOT BETWEEN 1 AND 5
   OR review_score IS NULL;
GO


-------------------------------------------------------------
-- 7. INVALID SALES VALUES
-------------------------------------------------------------

SELECT
    COUNT(*) AS invalid_sales_rows
FROM silver.olist_order_items
WHERE price < 0
   OR freight_value < 0;
GO


-------------------------------------------------------------
-- 8. INVALID PAYMENT VALUES
-------------------------------------------------------------

SELECT
    COUNT(*) AS invalid_payment_rows
FROM silver.olist_order_payments
WHERE payment_value < 0
   OR payment_installments < 1;
GO


-------------------------------------------------------------
-- 9. SILVER PIPELINE HISTORY
-------------------------------------------------------------

SELECT
    *
FROM silver.Load_history
ORDER BY BatchID DESC;
GO


-------------------------------------------------------------
-- 10. SILVER PIPELINE DETAILS
-------------------------------------------------------------

SELECT
    *
FROM silver.Load_history_details
ORDER BY
    BatchID DESC,
    DetailID DESC;
GO


-------------------------------------------------------------
-- 11. FAILED SILVER PIPELINES
-------------------------------------------------------------

SELECT
    *
FROM silver.Load_history
WHERE Status = 'FAILED'
ORDER BY BatchID DESC;
GO


-------------------------------------------------------------
-- 12. FAILED SILVER TABLE LOADS
-------------------------------------------------------------

SELECT
    *
FROM silver.Load_history_details
WHERE Status = 'FAILED'
ORDER BY
    BatchID DESC,
    DetailID DESC;
GO