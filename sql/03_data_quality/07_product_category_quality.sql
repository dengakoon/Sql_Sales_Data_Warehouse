/*
====================================================================
FILE        : 08_product_category_quality.sql
LAYER       : Bronze
TABLE       : bronze.olist_product_category
PURPOSE     : Data Quality Assessment before Silver Transformation
AUTHOR      : Deng Akoon Majok
DESCRIPTION :
    This script profiles and validates the Olist Product Category
    Translation dataset before loading into the Silver layer.

CHECKS
-------
1. Row Count
2. Schema Validation
3. Null Value Analysis
4. Primary Key Validation
5. Category Name Validation
6. Translation Validation
7. Duplicate & Consistency Analysis
8. Distribution Analysis
9. Sample Data
====================================================================
*/

SET NOCOUNT ON;

------------------------------------------------------------
-- 1. ROW COUNT
------------------------------------------------------------
SELECT
    COUNT(*) AS total_rows
FROM bronze.olist_product_category;

------------------------------------------------------------
-- 2. SCHEMA VALIDATION
------------------------------------------------------------
SELECT

    COLUMN_NAME,

    DATA_TYPE,

    CHARACTER_MAXIMUM_LENGTH

FROM INFORMATION_SCHEMA.COLUMNS

WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_product_category'

ORDER BY ORDINAL_POSITION;

------------------------------------------------------------
-- 3. NULL VALUE ANALYSIS
------------------------------------------------------------
SELECT

    COUNT(*) AS total_rows,

    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END)
        AS null_category_name,

    SUM(CASE WHEN product_category_name_english IS NULL THEN 1 ELSE 0 END)
        AS null_english_name

FROM bronze.olist_product_category;

------------------------------------------------------------
-- 4. PRIMARY KEY VALIDATION
------------------------------------------------------------

-- Duplicate Category Names

SELECT

    product_category_name,

    COUNT(*) AS duplicate_count

FROM bronze.olist_product_category

GROUP BY product_category_name

HAVING COUNT(*) > 1

ORDER BY duplicate_count DESC;

------------------------------------------------------------

-- NULL Category Names

SELECT *

FROM bronze.olist_product_category

WHERE product_category_name IS NULL;

------------------------------------------------------------
-- 5. CATEGORY NAME VALIDATION
------------------------------------------------------------

-- Blank Category Names

SELECT *

FROM bronze.olist_product_category

WHERE TRIM(ISNULL(product_category_name,''))='';

------------------------------------------------------------

-- Leading / Trailing Spaces

SELECT *

FROM bronze.olist_product_category

WHERE product_category_name<>LTRIM(RTRIM(product_category_name));

------------------------------------------------------------

-- Invalid Characters

SELECT *

FROM bronze.olist_product_category

WHERE product_category_name LIKE '%"%';

------------------------------------------------------------

-- Unusually Short or Long Names

SELECT *

FROM bronze.olist_product_category

WHERE LEN(product_category_name)<3
   OR LEN(product_category_name)>100;

------------------------------------------------------------
-- 6. ENGLISH TRANSLATION VALIDATION
------------------------------------------------------------

-- Missing English Translation

SELECT *

FROM bronze.olist_product_category

WHERE product_category_name_english IS NULL
   OR TRIM(ISNULL(product_category_name_english,''))='';

------------------------------------------------------------

-- Leading / Trailing Spaces

SELECT *

FROM bronze.olist_product_category

WHERE product_category_name_english<>
      LTRIM(RTRIM(product_category_name_english));

------------------------------------------------------------

-- Invalid Characters

SELECT *

FROM bronze.olist_product_category

WHERE product_category_name_english LIKE '%"%';

------------------------------------------------------------

-- Unusually Short or Long Translation

SELECT *

FROM bronze.olist_product_category

WHERE LEN(product_category_name_english)<3
   OR LEN(product_category_name_english)>100;

------------------------------------------------------------
-- 7. DUPLICATE & CONSISTENCY ANALYSIS
------------------------------------------------------------

-- Duplicate English Translation

SELECT

    product_category_name_english,

    COUNT(*) AS duplicate_count

FROM bronze.olist_product_category

GROUP BY product_category_name_english

HAVING COUNT(*)>1

ORDER BY duplicate_count DESC;

------------------------------------------------------------

-- Multiple Portuguese Categories
-- mapped to the same English Category

SELECT

    product_category_name_english,

    COUNT(DISTINCT product_category_name)
        AS portuguese_categories

FROM bronze.olist_product_category

GROUP BY product_category_name_english

HAVING COUNT(DISTINCT product_category_name)>1

ORDER BY portuguese_categories DESC;

------------------------------------------------------------

-- Case-insensitive Duplicate Check

SELECT

    LOWER(product_category_name) AS category_name,

    COUNT(*) AS duplicate_count

FROM bronze.olist_product_category

GROUP BY LOWER(product_category_name)

HAVING COUNT(*)>1;

------------------------------------------------------------
-- 8. DISTRIBUTION ANALYSIS
------------------------------------------------------------

SELECT

    COUNT(*) AS total_rows,

    COUNT(DISTINCT product_category_name)
        AS unique_portuguese_categories,

    COUNT(DISTINCT product_category_name_english)
        AS unique_english_categories

FROM bronze.olist_product_category;

------------------------------------------------------------

SELECT

    LEN(product_category_name) AS category_length,

    COUNT(*) AS total_categories

FROM bronze.olist_product_category

GROUP BY LEN(product_category_name)

ORDER BY category_length;

------------------------------------------------------------
-- 9. SAMPLE DATA
------------------------------------------------------------

SELECT TOP (20) *

FROM bronze.olist_product_category;