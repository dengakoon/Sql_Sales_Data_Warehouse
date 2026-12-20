USE Olist_Datawarehouse;
GO

/*===========================================================
SCRIPT    : 03_gold_validation.sql
LAYER     : Gold
PURPOSE   : Validates Gold dimensions, facts, duplicates,
            null keys, and source-to-target counts.
===========================================================*/

-------------------------------------------------------------
-- 1. GOLD TABLE ROW COUNTS
-------------------------------------------------------------

SELECT
    'dim_customers' AS table_name,
    COUNT(*) AS row_count
FROM gold.dim_customers

UNION ALL

SELECT
    'dim_products',
    COUNT(*)
FROM gold.dim_products

UNION ALL

SELECT
    'dim_sellers',
    COUNT(*)
FROM gold.dim_sellers

UNION ALL

SELECT
    'dim_date',
    COUNT(*)
FROM gold.dim_date

UNION ALL

SELECT
    'fact_sales',
    COUNT(*)
FROM gold.fact_sales

UNION ALL

SELECT
    'fact_payments',
    COUNT(*)
FROM gold.fact_payments;
GO


-------------------------------------------------------------
-- 2. DIMENSION DUPLICATE BUSINESS KEYS
-------------------------------------------------------------

SELECT
    'dim_customers.customer_id' AS validation_name,
    COUNT(*) AS duplicate_groups
FROM
(
    SELECT customer_id
    FROM gold.dim_customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS duplicates

UNION ALL

SELECT
    'dim_products.product_id',
    COUNT(*)
FROM
(
    SELECT product_id
    FROM gold.dim_products
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS duplicates

UNION ALL

SELECT
    'dim_sellers.seller_id',
    COUNT(*)
FROM
(
    SELECT seller_id
    FROM gold.dim_sellers
    GROUP BY seller_id
    HAVING COUNT(*) > 1
) AS duplicates;
GO


-------------------------------------------------------------
-- 3. FACT DUPLICATE BUSINESS KEYS
-------------------------------------------------------------

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM gold.fact_sales
GROUP BY
    order_id,
    order_item_id
HAVING COUNT(*) > 1;
GO


SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS duplicate_count
FROM gold.fact_payments
GROUP BY
    order_id,
    payment_sequential
HAVING COUNT(*) > 1;
GO


-------------------------------------------------------------
-- 4. NULL FOREIGN KEYS
-------------------------------------------------------------

SELECT
    'fact_sales.customer_key' AS validation_name,
    COUNT(*) AS invalid_rows
FROM gold.fact_sales
WHERE customer_key IS NULL

UNION ALL

SELECT
    'fact_sales.product_key',
    COUNT(*)
FROM gold.fact_sales
WHERE product_key IS NULL

UNION ALL

SELECT
    'fact_sales.seller_key',
    COUNT(*)
FROM gold.fact_sales
WHERE seller_key IS NULL

UNION ALL

SELECT
    'fact_sales.date_key',
    COUNT(*)
FROM gold.fact_sales
WHERE date_key IS NULL

UNION ALL

SELECT
    'fact_payments.customer_key',
    COUNT(*)
FROM gold.fact_payments
WHERE customer_key IS NULL

UNION ALL

SELECT
    'fact_payments.date_key',
    COUNT(*)
FROM gold.fact_payments
WHERE date_key IS NULL;
GO


-------------------------------------------------------------
-- 5. FACT VALUE VALIDATION
-------------------------------------------------------------

SELECT
    'fact_sales.negative_price' AS validation_name,
    COUNT(*) AS invalid_rows
FROM gold.fact_sales
WHERE price < 0

UNION ALL

SELECT
    'fact_sales.negative_freight',
    COUNT(*)
FROM gold.fact_sales
WHERE freight_value < 0

UNION ALL

SELECT
    'fact_sales.invalid_review_score',
    COUNT(*)
FROM gold.fact_sales
WHERE review_score IS NOT NULL
  AND review_score NOT BETWEEN 1 AND 5

UNION ALL

SELECT
    'fact_sales.negative_delivery_days',
    COUNT(*)
FROM gold.fact_sales
WHERE delivery_days < 0

UNION ALL

SELECT
    'fact_payments.negative_payment',
    COUNT(*)
FROM gold.fact_payments
WHERE payment_value < 0

UNION ALL

SELECT
    'fact_payments.invalid_installments',
    COUNT(*)
FROM gold.fact_payments
WHERE payment_installments < 1;
GO


-------------------------------------------------------------
-- 6. SOURCE-TO-TARGET DIMENSION COUNTS
-------------------------------------------------------------

SELECT
    'Customers' AS entity_name,
    (SELECT COUNT(*) FROM silver.olist_customers) AS silver_rows,
    (SELECT COUNT(*) FROM gold.dim_customers) AS gold_rows

UNION ALL

SELECT
    'Products',
    (SELECT COUNT(*) FROM silver.olist_products),
    (SELECT COUNT(*) FROM gold.dim_products)

UNION ALL

SELECT
    'Sellers',
    (SELECT COUNT(*) FROM silver.olist_sellers),
    (SELECT COUNT(*) FROM gold.dim_sellers);
GO


-------------------------------------------------------------
-- 7. GOLD PIPELINE HISTORY
-------------------------------------------------------------

SELECT
    *
FROM gold.Load_History
ORDER BY BatchID DESC;
GO


-------------------------------------------------------------
-- 8. GOLD PIPELINE DETAIL HISTORY
-------------------------------------------------------------

SELECT
    *
FROM gold.Load_History_Details
ORDER BY
    BatchID DESC,
    DetailID DESC;
GO