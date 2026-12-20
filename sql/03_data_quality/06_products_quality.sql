/*
====================================================================
FILE        : 06_products_quality.sql
LAYER       : Bronze
TABLE       : bronze.olist_products
PURPOSE     : Data Quality Assessment before Silver Transformation
AUTHOR      : Deng Akoon Majok
DESCRIPTION :
    This script profiles and validates the Olist Products dataset
    before loading into the Silver layer.

CHECKS
-------
1. Row Count
2. Schema Validation
3. Null Value Analysis
4. Primary Key Validation
5. Product Category Validation
6. Numeric Value Validation
7. Product Dimension Statistics
8. Referential Integrity
9. Distribution Analysis
10. Sample Data
====================================================================
*/

SET NOCOUNT ON;

------------------------------------------------------------
-- 1. ROW COUNT
------------------------------------------------------------
SELECT
    COUNT(*) AS total_rows
FROM bronze.olist_products;

------------------------------------------------------------
-- 2. SCHEMA VALIDATION
------------------------------------------------------------
SELECT

    COLUMN_NAME,

    DATA_TYPE,

    CHARACTER_MAXIMUM_LENGTH

FROM INFORMATION_SCHEMA.COLUMNS

WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_products'

ORDER BY ORDINAL_POSITION;

------------------------------------------------------------
-- 3. NULL VALUE ANALYSIS
------------------------------------------------------------
SELECT

    COUNT(*) AS total_rows,

    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END)
        AS null_product_id,

    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END)
        AS null_category,

    SUM(CASE WHEN product_name_lenght IS NULL THEN 1 ELSE 0 END)
        AS null_name_length,

    SUM(CASE WHEN product_description_lenght IS NULL THEN 1 ELSE 0 END)
        AS null_description_length,

    SUM(CASE WHEN product_photos_qty IS NULL THEN 1 ELSE 0 END)
        AS null_photos,

    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END)
        AS null_weight,

    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END)
        AS null_length,

    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END)
        AS null_height,

    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END)
        AS null_width

FROM bronze.olist_products;

------------------------------------------------------------
-- 4. PRIMARY KEY VALIDATION
------------------------------------------------------------

-- Duplicate Product IDs

SELECT

    product_id,

    COUNT(*) AS duplicate_count

FROM bronze.olist_products

GROUP BY product_id

HAVING COUNT(*) > 1

ORDER BY duplicate_count DESC;

------------------------------------------------------------

-- NULL Product IDs

SELECT *

FROM bronze.olist_products

WHERE product_id IS NULL;

------------------------------------------------------------

-- Invalid Product ID Format

SELECT *

FROM bronze.olist_products

WHERE product_id<>LTRIM(RTRIM(product_id))
   OR product_id LIKE '%"%'
   OR product_id LIKE '% %'
   OR LEN(product_id)<>32;

------------------------------------------------------------
-- 5. PRODUCT CATEGORY VALIDATION
------------------------------------------------------------

-- Distribution

SELECT

    product_category_name,

    COUNT(*) AS total_products

FROM bronze.olist_products

GROUP BY product_category_name

ORDER BY total_products DESC;

------------------------------------------------------------

-- Blank Categories

SELECT *

FROM bronze.olist_products

WHERE TRIM(ISNULL(product_category_name,''))='';

------------------------------------------------------------

-- Leading / Trailing Spaces

SELECT *

FROM bronze.olist_products

WHERE product_category_name<>LTRIM(RTRIM(product_category_name));

------------------------------------------------------------

-- Invalid Characters

SELECT *

FROM bronze.olist_products

WHERE product_category_name LIKE '%"%';

------------------------------------------------------------
-- 6. NUMERIC VALUE VALIDATION
------------------------------------------------------------

-- Negative Values

SELECT *

FROM bronze.olist_products

WHERE product_weight_g<0
   OR product_length_cm<0
   OR product_height_cm<0
   OR product_width_cm<0
   OR product_photos_qty<0;

------------------------------------------------------------

-- Zero Values

SELECT *

FROM bronze.olist_products

WHERE product_weight_g=0
   OR product_length_cm=0
   OR product_height_cm=0
   OR product_width_cm=0;

------------------------------------------------------------
-- 7. PRODUCT DIMENSION STATISTICS
------------------------------------------------------------

SELECT

    MIN(product_weight_g) AS minimum_weight,

    MAX(product_weight_g) AS maximum_weight,

    AVG(product_weight_g) AS average_weight,

    MIN(product_length_cm) AS minimum_length,

    MAX(product_length_cm) AS maximum_length,

    AVG(product_length_cm) AS average_length,

    MIN(product_height_cm) AS minimum_height,

    MAX(product_height_cm) AS maximum_height,

    AVG(product_height_cm) AS average_height,

    MIN(product_width_cm) AS minimum_width,

    MAX(product_width_cm) AS maximum_width,

    AVG(product_width_cm) AS average_width

FROM bronze.olist_products;

------------------------------------------------------------

-- Name / Description Length Statistics

SELECT

    MIN(product_name_lenght) AS minimum_name_length,

    MAX(product_name_lenght) AS maximum_name_length,

    AVG(product_name_lenght) AS average_name_length,

    MIN(product_description_lenght) AS minimum_description_length,

    MAX(product_description_lenght) AS maximum_description_length,

    AVG(product_description_lenght) AS average_description_length

FROM bronze.olist_products;

------------------------------------------------------------
-- 8. REFERENTIAL INTEGRITY
------------------------------------------------------------

SELECT

    COUNT(*) AS products_without_orders

FROM bronze.olist_products p

LEFT JOIN bronze.olist_order_items oi

ON p.product_id=oi.product_id

WHERE oi.product_id IS NULL;

------------------------------------------------------------
-- 9. DISTRIBUTION ANALYSIS
------------------------------------------------------------

-- Photo Distribution

SELECT

    product_photos_qty,

    COUNT(*) AS total_products

FROM bronze.olist_products

GROUP BY product_photos_qty

ORDER BY product_photos_qty;

------------------------------------------------------------

-- Products with No Photos

SELECT

    COUNT(*) AS products_without_photos

FROM bronze.olist_products

WHERE product_photos_qty<=0;

------------------------------------------------------------
-- 10. SAMPLE DATA
------------------------------------------------------------

SELECT TOP (20) *

FROM bronze.olist_products;