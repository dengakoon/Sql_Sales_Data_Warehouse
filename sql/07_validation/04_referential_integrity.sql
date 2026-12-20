USE Olist_Datawarehouse;
GO

/*===========================================================
SCRIPT    : 04_referential_integrity.sql
LAYER     : Gold
PURPOSE   : Detects orphan foreign keys in Gold fact tables.
===========================================================*/

-------------------------------------------------------------
-- 1. FACT SALES -> DIM CUSTOMERS
-------------------------------------------------------------

SELECT
    COUNT(*) AS orphan_customer_keys
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_customers AS dc
    ON fs.customer_key = dc.customer_key
WHERE dc.customer_key IS NULL;
GO


-------------------------------------------------------------
-- 2. FACT SALES -> DIM PRODUCTS
-------------------------------------------------------------

SELECT
    COUNT(*) AS orphan_product_keys
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_products AS dp
    ON fs.product_key = dp.product_key
WHERE dp.product_key IS NULL;
GO


-------------------------------------------------------------
-- 3. FACT SALES -> DIM SELLERS
-------------------------------------------------------------

SELECT
    COUNT(*) AS orphan_seller_keys
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_sellers AS ds
    ON fs.seller_key = ds.seller_key
WHERE ds.seller_key IS NULL;
GO


-------------------------------------------------------------
-- 4. FACT SALES -> DIM DATE
-------------------------------------------------------------

SELECT
    COUNT(*) AS orphan_date_keys
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_date AS dd
    ON fs.date_key = dd.date_key
WHERE dd.date_key IS NULL;
GO


-------------------------------------------------------------
-- 5. FACT PAYMENTS -> DIM CUSTOMERS
-------------------------------------------------------------

SELECT
    COUNT(*) AS orphan_customer_keys
FROM gold.fact_payments AS fp
LEFT JOIN gold.dim_customers AS dc
    ON fp.customer_key = dc.customer_key
WHERE dc.customer_key IS NULL;
GO


-------------------------------------------------------------
-- 6. FACT PAYMENTS -> DIM DATE
-------------------------------------------------------------

SELECT
    COUNT(*) AS orphan_date_keys
FROM gold.fact_payments AS fp
LEFT JOIN gold.dim_date AS dd
    ON fp.date_key = dd.date_key
WHERE dd.date_key IS NULL;
GO


-------------------------------------------------------------
-- 7. COMPLETE REFERENTIAL-INTEGRITY SUMMARY
-------------------------------------------------------------

SELECT
    'fact_sales -> dim_customers' AS relationship_name,
    COUNT(*) AS orphan_rows
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_customers AS dc
    ON fs.customer_key = dc.customer_key
WHERE dc.customer_key IS NULL

UNION ALL

SELECT
    'fact_sales -> dim_products',
    COUNT(*)
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_products AS dp
    ON fs.product_key = dp.product_key
WHERE dp.product_key IS NULL

UNION ALL

SELECT
    'fact_sales -> dim_sellers',
    COUNT(*)
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_sellers AS ds
    ON fs.seller_key = ds.seller_key
WHERE ds.seller_key IS NULL

UNION ALL

SELECT
    'fact_sales -> dim_date',
    COUNT(*)
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_date AS dd
    ON fs.date_key = dd.date_key
WHERE dd.date_key IS NULL

UNION ALL

SELECT
    'fact_payments -> dim_customers',
    COUNT(*)
FROM gold.fact_payments AS fp
LEFT JOIN gold.dim_customers AS dc
    ON fp.customer_key = dc.customer_key
WHERE dc.customer_key IS NULL

UNION ALL

SELECT
    'fact_payments -> dim_date',
    COUNT(*)
FROM gold.fact_payments AS fp
LEFT JOIN gold.dim_date AS dd
    ON fp.date_key = dd.date_key
WHERE dd.date_key IS NULL;
GO