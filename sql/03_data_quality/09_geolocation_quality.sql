/*
====================================================================
FILE        : 08_geolocation_quality.sql
LAYER       : Bronze
TABLE       : bronze.olist_geolocation
PURPOSE     : Data Quality Assessment before Silver Transformation
AUTHOR      : Deng Akoon Majok
DESCRIPTION :
    This script profiles and validates the Olist Geolocation dataset.
    The objective is to identify data quality issues before loading
    the curated Silver layer.

CHECKS
-------
1. Row Count
2. Schema Validation
3. Null Analysis
4. Duplicate Analysis
5. ZIP Code Validation
6. Coordinate Validation
7. City Validation
8. State Validation
9. Distinct Value Analysis
10. Summary Statistics
====================================================================
*/

SET NOCOUNT ON;

------------------------------------------------------------
-- 1. ROW COUNT
------------------------------------------------------------
SELECT
    COUNT(*) AS total_rows
FROM bronze.olist_geolocation;

------------------------------------------------------------
-- 2. SCHEMA VALIDATION
------------------------------------------------------------
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_geolocation'
ORDER BY ORDINAL_POSITION;

------------------------------------------------------------
-- 3. NULL VALUE ANALYSIS
------------------------------------------------------------
SELECT

    COUNT(*) AS total_rows,

    SUM(CASE WHEN geolocation_zip_code_prefix IS NULL THEN 1 ELSE 0 END)
        AS null_zip_prefix,

    SUM(CASE WHEN geolocation_lat IS NULL THEN 1 ELSE 0 END)
        AS null_latitude,

    SUM(CASE WHEN geolocation_lng IS NULL THEN 1 ELSE 0 END)
        AS null_longitude,

    SUM(CASE WHEN geolocation_city IS NULL THEN 1 ELSE 0 END)
        AS null_city,

    SUM(CASE WHEN geolocation_state IS NULL THEN 1 ELSE 0 END)
        AS null_state

FROM bronze.olist_geolocation;

------------------------------------------------------------
-- 4. DUPLICATE ZIP PREFIX ANALYSIS
------------------------------------------------------------
SELECT

    geolocation_zip_code_prefix,

    COUNT(*) AS duplicate_count

FROM bronze.olist_geolocation

GROUP BY geolocation_zip_code_prefix

HAVING COUNT(*) > 1

ORDER BY duplicate_count DESC;

------------------------------------------------------------
-- 5. DUPLICATE COORDINATE CHECK
------------------------------------------------------------
SELECT

    geolocation_lat,

    geolocation_lng,

    COUNT(*) AS duplicate_coordinates

FROM bronze.olist_geolocation

GROUP BY

    geolocation_lat,

    geolocation_lng

HAVING COUNT(*) > 1

ORDER BY duplicate_coordinates DESC;

------------------------------------------------------------
-- 6. ZIP CODE VALIDATION
------------------------------------------------------------

-- Non-numeric ZIP codes
SELECT *
FROM bronze.olist_geolocation
WHERE geolocation_zip_code_prefix LIKE '%[^0-9]%';

------------------------------------------------------------
-- 7. LATITUDE / LONGITUDE VALIDATION
------------------------------------------------------------

-- Invalid coordinates

SELECT *
FROM bronze.olist_geolocation

WHERE geolocation_lat NOT BETWEEN -90 AND 90

OR geolocation_lng NOT BETWEEN -180 AND 180;

------------------------------------------------------------
-- 8. CITY VALIDATION
------------------------------------------------------------

-- Leading / trailing spaces

SELECT *
FROM bronze.olist_geolocation

WHERE geolocation_city<>LTRIM(RTRIM(geolocation_city));

------------------------------------------------------------

-- Blank city

SELECT *
FROM bronze.olist_geolocation

WHERE TRIM(ISNULL(geolocation_city,''))='';

------------------------------------------------------------

-- Double quotes inside city

SELECT *
FROM bronze.olist_geolocation

WHERE geolocation_city LIKE '%"%';

------------------------------------------------------------
-- 9. STATE VALIDATION
------------------------------------------------------------

-- Leading / trailing spaces

SELECT *
FROM bronze.olist_geolocation

WHERE geolocation_state<>LTRIM(RTRIM(geolocation_state));

------------------------------------------------------------

-- Blank state

SELECT *
FROM bronze.olist_geolocation

WHERE TRIM(ISNULL(geolocation_state,''))='';

------------------------------------------------------------

-- Unexpected quotes

SELECT *
FROM bronze.olist_geolocation

WHERE geolocation_state LIKE '%"%';

------------------------------------------------------------
-- 10. DISTINCT VALUE ANALYSIS
------------------------------------------------------------

SELECT

    COUNT(DISTINCT geolocation_zip_code_prefix)
        AS distinct_zip_prefix,

    COUNT(DISTINCT geolocation_city)
        AS distinct_city,

    COUNT(DISTINCT geolocation_state)
        AS distinct_state

FROM bronze.olist_geolocation;

------------------------------------------------------------
-- 11. COORDINATE SUMMARY
------------------------------------------------------------

SELECT

    MIN(geolocation_lat) AS minimum_latitude,

    MAX(geolocation_lat) AS maximum_latitude,

    AVG(geolocation_lat) AS average_latitude,

    MIN(geolocation_lng) AS minimum_longitude,

    MAX(geolocation_lng) AS maximum_longitude,

    AVG(geolocation_lng) AS average_longitude

FROM bronze.olist_geolocation;

------------------------------------------------------------
-- 12. SAMPLE DATA
------------------------------------------------------------

SELECT TOP (20) *

FROM bronze.olist_geolocation;