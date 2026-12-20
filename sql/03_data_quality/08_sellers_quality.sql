/*
====================================================================
FILE        : 07_sellers_quality.sql
LAYER       : Bronze
TABLE       : bronze.olist_sellers
PURPOSE     : Data Quality Assessment before Silver Transformation
AUTHOR      : Deng Akoon Majok
DESCRIPTION :
    This script profiles and validates the Olist Sellers dataset
    before loading into the Silver layer.

CHECKS
-------
1. Row Count
2. Schema Validation
3. Null Value Analysis
4. Primary Key Validation
5. ZIP Code Validation
6. City & State Validation
7. Distribution Analysis
8. Referential Integrity
9. Sample Data
====================================================================
*/

SET NOCOUNT ON;

------------------------------------------------------------
-- 1. ROW COUNT
------------------------------------------------------------
SELECT
    COUNT(*) AS total_rows
FROM bronze.olist_sellers;

------------------------------------------------------------
-- 2. SCHEMA VALIDATION
------------------------------------------------------------
SELECT

    COLUMN_NAME,

    DATA_TYPE,

    CHARACTER_MAXIMUM_LENGTH

FROM INFORMATION_SCHEMA.COLUMNS

WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_sellers'

ORDER BY ORDINAL_POSITION;

------------------------------------------------------------
-- 3. NULL VALUE ANALYSIS
------------------------------------------------------------
SELECT

    COUNT(*) AS total_rows,

    SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END)
        AS null_seller_id,

    SUM(CASE WHEN seller_zip_code_prefix IS NULL THEN 1 ELSE 0 END)
        AS null_zip_code,

    SUM(CASE WHEN seller_city IS NULL THEN 1 ELSE 0 END)
        AS null_city,

    SUM(CASE WHEN seller_state IS NULL THEN 1 ELSE 0 END)
        AS null_state

FROM bronze.olist_sellers;

------------------------------------------------------------
-- 4. PRIMARY KEY VALIDATION
------------------------------------------------------------

-- Duplicate Seller IDs

SELECT

    seller_id,

    COUNT(*) AS duplicate_count

FROM bronze.olist_sellers

GROUP BY seller_id

HAVING COUNT(*) > 1

ORDER BY duplicate_count DESC;

------------------------------------------------------------

-- NULL Seller IDs

SELECT *

FROM bronze.olist_sellers

WHERE seller_id IS NULL;

------------------------------------------------------------

-- Invalid Seller ID Format

SELECT *

FROM bronze.olist_sellers

WHERE seller_id <> LTRIM(RTRIM(seller_id))
   OR seller_id LIKE '%"%'
   OR seller_id LIKE '% %'
   OR LEN(seller_id) <> 32;

------------------------------------------------------------
-- 5. ZIP CODE VALIDATION
------------------------------------------------------------

-- Invalid ZIP Codes

SELECT *

FROM bronze.olist_sellers

WHERE seller_zip_code_prefix IS NULL
   OR LEN(seller_zip_code_prefix) <> 5
   OR TRY_CONVERT(INT,seller_zip_code_prefix) IS NULL;

------------------------------------------------------------

-- ZIP Codes with Leading / Trailing Spaces

SELECT *

FROM bronze.olist_sellers

WHERE seller_zip_code_prefix <> LTRIM(RTRIM(seller_zip_code_prefix));

------------------------------------------------------------

-- ZIP Code Distribution

SELECT

    seller_zip_code_prefix,

    COUNT(*) AS total_sellers

FROM bronze.olist_sellers

GROUP BY seller_zip_code_prefix

ORDER BY total_sellers DESC;

------------------------------------------------------------
-- 6. CITY & STATE VALIDATION
------------------------------------------------------------

-- Blank City Names

SELECT *

FROM bronze.olist_sellers

WHERE TRIM(ISNULL(seller_city,''))='';

------------------------------------------------------------

-- Leading / Trailing Spaces

SELECT *

FROM bronze.olist_sellers

WHERE seller_city<>LTRIM(RTRIM(seller_city));

------------------------------------------------------------

-- Invalid Characters

SELECT *

FROM bronze.olist_sellers

WHERE seller_city LIKE '%"%';

------------------------------------------------------------

-- Invalid State Codes

SELECT *

FROM bronze.olist_sellers

WHERE seller_state NOT IN
(
'AC','AL','AP','AM','BA','CE','DF','ES','GO',
'MA','MT','MS','MG','PA','PB','PR','PE','PI',
'RJ','RN','RS','RO','RR','SC','SP','SE','TO'
);

------------------------------------------------------------

-- Blank States

SELECT *

FROM bronze.olist_sellers

WHERE TRIM(ISNULL(seller_state,''))='';

------------------------------------------------------------
-- 7. DISTRIBUTION ANALYSIS
------------------------------------------------------------

-- Sellers per State

SELECT

    seller_state,

    COUNT(*) AS total_sellers

FROM bronze.olist_sellers

GROUP BY seller_state

ORDER BY total_sellers DESC;

------------------------------------------------------------

-- Sellers per City

SELECT

    seller_city,

    COUNT(*) AS total_sellers

FROM bronze.olist_sellers

GROUP BY seller_city

ORDER BY total_sellers DESC;

------------------------------------------------------------
-- 8. REFERENTIAL INTEGRITY
------------------------------------------------------------

SELECT

    COUNT(*) AS sellers_without_orders

FROM bronze.olist_sellers s

LEFT JOIN bronze.olist_order_items oi

ON s.seller_id=oi.seller_id

WHERE oi.seller_id IS NULL;

------------------------------------------------------------

-- Orders per Seller

SELECT

    s.seller_id,

    COUNT(oi.order_id) AS total_orders

FROM bronze.olist_sellers s

LEFT JOIN bronze.olist_order_items oi

ON s.seller_id=oi.seller_id

GROUP BY s.seller_id

ORDER BY total_orders DESC;

------------------------------------------------------------
-- 9. SAMPLE DATA
------------------------------------------------------------

SELECT TOP (20) *

FROM bronze.olist_sellers;