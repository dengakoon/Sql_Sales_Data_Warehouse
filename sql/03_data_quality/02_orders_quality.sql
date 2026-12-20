/*
====================================================================
FILE        : 02_orders_quality.sql
LAYER       : Bronze
TABLE       : bronze.olist_orders
PURPOSE     : Data Quality Assessment before Silver Transformation
AUTHOR      : Deng Akoon Majok
DESCRIPTION :
    This script profiles and validates the Olist Orders dataset
    before loading into the Silver layer.

CHECKS
-------
1. Row Count
2. Schema Validation
3. Null Value Analysis
4. Primary Key Validation
5. ID Format Validation
6. Order Status Validation
7. Date Consistency Validation
8. Date Range Validation
9. Referential Integrity
10. Distribution Analysis
11. Sample Data
====================================================================
*/

SET NOCOUNT ON;

------------------------------------------------------------
-- 1. ROW COUNT
------------------------------------------------------------
SELECT
    COUNT(*) AS total_rows
FROM bronze.olist_orders;

------------------------------------------------------------
-- 2. SCHEMA VALIDATION
------------------------------------------------------------
SELECT

    COLUMN_NAME,

    DATA_TYPE,

    CHARACTER_MAXIMUM_LENGTH

FROM INFORMATION_SCHEMA.COLUMNS

WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_orders'

ORDER BY ORDINAL_POSITION;

------------------------------------------------------------
-- 3. NULL VALUE ANALYSIS
------------------------------------------------------------
SELECT

    COUNT(*) AS total_rows,

    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)
        AS null_order_id,

    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)
        AS null_customer_id,

    SUM(CASE WHEN order_status IS NULL THEN 1 ELSE 0 END)
        AS null_order_status,

    SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END)
        AS null_purchase_timestamp,

    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END)
        AS null_approved_at,

    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END)
        AS null_carrier_date,

    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END)
        AS null_customer_delivery,

    SUM(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END)
        AS null_estimated_delivery

FROM bronze.olist_orders;

------------------------------------------------------------
-- 4. PRIMARY KEY VALIDATION
------------------------------------------------------------

-- Duplicate Order IDs

SELECT

    order_id,

    COUNT(*) AS duplicate_count

FROM bronze.olist_orders

GROUP BY order_id

HAVING COUNT(*) > 1

ORDER BY duplicate_count DESC;

------------------------------------------------------------

-- NULL Order IDs

SELECT *

FROM bronze.olist_orders

WHERE order_id IS NULL;

------------------------------------------------------------
-- 5. ID FORMAT VALIDATION
------------------------------------------------------------

-- Leading / Trailing Spaces

SELECT *

FROM bronze.olist_orders

WHERE order_id<>LTRIM(RTRIM(order_id));

------------------------------------------------------------

-- Blank Order IDs

SELECT *

FROM bronze.olist_orders

WHERE TRIM(ISNULL(order_id,''))='';

------------------------------------------------------------

-- Blank Customer IDs

SELECT *

FROM bronze.olist_orders

WHERE TRIM(ISNULL(customer_id,''))='';

------------------------------------------------------------

-- IDs containing quotes or spaces

SELECT *

FROM bronze.olist_orders

WHERE order_id LIKE '%"%'
   OR order_id LIKE '% %'
   OR customer_id LIKE '%"%'
   OR customer_id LIKE '% %';

------------------------------------------------------------

-- Invalid ID Length

SELECT *

FROM bronze.olist_orders

WHERE LEN(order_id)<>32
   OR LEN(customer_id)<>32;

------------------------------------------------------------
-- 6. ORDER STATUS VALIDATION
------------------------------------------------------------

-- Distribution

SELECT

    order_status,

    COUNT(*) AS total_orders

FROM bronze.olist_orders

GROUP BY order_status

ORDER BY total_orders DESC;

------------------------------------------------------------

-- Leading / Trailing Spaces

SELECT *

FROM bronze.olist_orders

WHERE order_status<>LTRIM(RTRIM(order_status));

------------------------------------------------------------

-- Blank Status

SELECT *

FROM bronze.olist_orders

WHERE TRIM(ISNULL(order_status,''))='';

------------------------------------------------------------

-- Invalid Characters

SELECT *

FROM bronze.olist_orders

WHERE order_status LIKE '%"%';

------------------------------------------------------------
-- 7. DATE CONSISTENCY VALIDATION
------------------------------------------------------------

-- Approval before Purchase

SELECT *

FROM bronze.olist_orders

WHERE order_approved_at < order_purchase_timestamp;

------------------------------------------------------------

-- Carrier before Approval

SELECT *

FROM bronze.olist_orders

WHERE order_delivered_carrier_date < order_approved_at;

------------------------------------------------------------

-- Customer Delivery before Carrier

SELECT *

FROM bronze.olist_orders

WHERE order_delivered_customer_date < order_delivered_carrier_date;

------------------------------------------------------------

-- Estimated Delivery before Purchase

SELECT *

FROM bronze.olist_orders

WHERE order_estimated_delivery_date < order_purchase_timestamp;

------------------------------------------------------------
-- 8. DATE RANGE VALIDATION
------------------------------------------------------------

-- Unrealistic Future Dates

SELECT *

FROM bronze.olist_orders

WHERE order_purchase_timestamp > DATEADD(YEAR,1,GETDATE());

------------------------------------------------------------

-- Unrealistically Old Dates

SELECT *

FROM bronze.olist_orders

WHERE order_purchase_timestamp < '2010-01-01';

------------------------------------------------------------
-- 9. REFERENTIAL INTEGRITY
------------------------------------------------------------

SELECT

    COUNT(*) AS missing_customers

FROM bronze.olist_orders o

LEFT JOIN bronze.olist_customers c

ON o.customer_id=c.customer_id

WHERE c.customer_id IS NULL;

------------------------------------------------------------
-- 10. DISTRIBUTION ANALYSIS
------------------------------------------------------------

-- Orders per Year

SELECT

    YEAR(order_purchase_timestamp) AS order_year,

    COUNT(*) AS total_orders

FROM bronze.olist_orders

GROUP BY YEAR(order_purchase_timestamp)

ORDER BY order_year;

------------------------------------------------------------

-- Orders per Month

SELECT

    YEAR(order_purchase_timestamp) AS order_year,

    MONTH(order_purchase_timestamp) AS order_month,

    COUNT(*) AS total_orders

FROM bronze.olist_orders

GROUP BY

    YEAR(order_purchase_timestamp),

    MONTH(order_purchase_timestamp)

ORDER BY

    order_year,

    order_month;

------------------------------------------------------------
-- 11. SAMPLE DATA
------------------------------------------------------------

SELECT TOP (20) *

FROM bronze.olist_orders;