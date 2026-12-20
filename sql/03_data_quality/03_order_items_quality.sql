/*
====================================================================
FILE        : 03_order_items_quality.sql
LAYER       : Bronze
TABLE       : bronze.olist_order_items
PURPOSE     : Data Quality Assessment before Silver Transformation
AUTHOR      : Deng Akoon Majok
DESCRIPTION :
    This script profiles and validates the Olist Order Items dataset
    before loading into the Silver layer.

CHECKS
-------
1. Row Count
2. Schema Validation
3. Null Value Analysis
4. Duplicate Key Analysis
5. ID Format Validation
6. Numeric Value Validation
7. Date Validation
8. Referential Integrity
9. Blank String Validation
10. Statistical Summary
11. Order Item Distribution
12. Sample Data
====================================================================
*/

SET NOCOUNT ON;

------------------------------------------------------------
-- 1. ROW COUNT
------------------------------------------------------------
SELECT
    COUNT(*) AS total_rows
FROM bronze.olist_order_items;

------------------------------------------------------------
-- 2. SCHEMA VALIDATION
------------------------------------------------------------
SELECT

    COLUMN_NAME,

    DATA_TYPE,

    CHARACTER_MAXIMUM_LENGTH

FROM INFORMATION_SCHEMA.COLUMNS

WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_order_items'

ORDER BY ORDINAL_POSITION;

------------------------------------------------------------
-- 3. NULL VALUE ANALYSIS
------------------------------------------------------------
SELECT

    COUNT(*) AS total_rows,

    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)
        AS null_order_id,

    SUM(CASE WHEN order_item_id IS NULL THEN 1 ELSE 0 END)
        AS null_order_item_id,

    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END)
        AS null_product_id,

    SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END)
        AS null_seller_id,

    SUM(CASE WHEN shipping_limit_date IS NULL THEN 1 ELSE 0 END)
        AS null_shipping_limit_date,

    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END)
        AS null_price,

    SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END)
        AS null_freight_value

FROM bronze.olist_order_items;

------------------------------------------------------------
-- 4. DUPLICATE PRIMARY KEY ANALYSIS
-- (order_id + order_item_id)
------------------------------------------------------------
SELECT

    order_id,

    order_item_id,

    COUNT(*) AS duplicate_count

FROM bronze.olist_order_items

GROUP BY

    order_id,

    order_item_id

HAVING COUNT(*) > 1

ORDER BY duplicate_count DESC;

------------------------------------------------------------
-- 5. ID FORMAT VALIDATION
------------------------------------------------------------

-- Invalid Order IDs

SELECT *
FROM bronze.olist_order_items
WHERE order_id LIKE '%"%'
   OR order_id LIKE '% %';

------------------------------------------------------------

-- Invalid Product IDs

SELECT *
FROM bronze.olist_order_items
WHERE product_id LIKE '%"%'
   OR product_id LIKE '% %';

------------------------------------------------------------

-- Invalid Seller IDs

SELECT *
FROM bronze.olist_order_items
WHERE seller_id LIKE '%"%'
   OR seller_id LIKE '% %';

------------------------------------------------------------
-- 6. NUMERIC VALUE VALIDATION
------------------------------------------------------------

-- Negative Price

SELECT *
FROM bronze.olist_order_items
WHERE price < 0;

------------------------------------------------------------

-- Negative Freight

SELECT *
FROM bronze.olist_order_items
WHERE freight_value < 0;

------------------------------------------------------------

-- Zero Price

SELECT *
FROM bronze.olist_order_items
WHERE price = 0;

------------------------------------------------------------

-- Zero Freight

SELECT *
FROM bronze.olist_order_items
WHERE freight_value = 0;

------------------------------------------------------------
-- 7. SHIPPING DATE VALIDATION
------------------------------------------------------------

-- Unrealistic dates

SELECT *
FROM bronze.olist_order_items
WHERE shipping_limit_date < '2000-01-01';

------------------------------------------------------------

-- Future dates (more than one year ahead)

SELECT *
FROM bronze.olist_order_items
WHERE shipping_limit_date > DATEADD(YEAR,1,GETDATE());

------------------------------------------------------------
-- 8. REFERENTIAL INTEGRITY
------------------------------------------------------------

-- Missing Products

SELECT
    COUNT(*) AS missing_products
FROM bronze.olist_order_items oi

LEFT JOIN bronze.olist_products p
ON oi.product_id=p.product_id

WHERE p.product_id IS NULL;

------------------------------------------------------------

-- Missing Sellers

SELECT
    COUNT(*) AS missing_sellers
FROM bronze.olist_order_items oi

LEFT JOIN bronze.olist_sellers s
ON oi.seller_id=s.seller_id

WHERE s.seller_id IS NULL;

------------------------------------------------------------

-- Missing Orders

SELECT
    COUNT(*) AS missing_orders
FROM bronze.olist_order_items oi

LEFT JOIN bronze.olist_orders o
ON oi.order_id=o.order_id

WHERE o.order_id IS NULL;

------------------------------------------------------------
-- 9. BLANK STRING VALIDATION
------------------------------------------------------------

SELECT *
FROM bronze.olist_order_items

WHERE

    TRIM(ISNULL(order_id,''))=''

OR  TRIM(ISNULL(product_id,''))=''

OR  TRIM(ISNULL(seller_id,''))='';

------------------------------------------------------------
-- 10. STATISTICAL SUMMARY
------------------------------------------------------------

SELECT

    MIN(price) AS minimum_price,

    MAX(price) AS maximum_price,

    AVG(price) AS average_price,

    MIN(freight_value) AS minimum_freight,

    MAX(freight_value) AS maximum_freight,

    AVG(freight_value) AS average_freight

FROM bronze.olist_order_items;

------------------------------------------------------------
-- 11. ORDER ITEM DISTRIBUTION
------------------------------------------------------------

SELECT

    order_id,

    COUNT(*) AS total_items

FROM bronze.olist_order_items

GROUP BY order_id

ORDER BY total_items DESC;

------------------------------------------------------------
-- 12. SAMPLE DATA
------------------------------------------------------------

SELECT TOP (20) *

FROM bronze.olist_order_items;