/*
====================================================================
FILE        : 05_payments_quality.sql
LAYER       : Bronze
TABLE       : bronze.olist_order_payments
PURPOSE     : Data Quality Assessment before Silver Transformation
AUTHOR      : Deng Akoon Majok
DESCRIPTION :
    This script profiles and validates the Olist Order Payments
    dataset before loading into the Silver layer.

CHECKS
-------
1. Row Count
2. Schema Validation
3. Null Value Analysis
4. Primary Key Validation
5. Payment Sequential Validation
6. Payment Type Validation
7. Payment Installments Validation
8. Payment Value Validation
9. Referential Integrity
10. Distribution Analysis
11. Sample Data
====================================================================
*/

SET NOCOUNT ON;

------------------------------------------------------------
-- 1. ROW COUNT
------------------------------------------------------------
SELECT COUNT(*) AS total_rows
FROM bronze.olist_order_payments;

------------------------------------------------------------
-- 2. SCHEMA VALIDATION
------------------------------------------------------------
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_order_payments'
ORDER BY ORDINAL_POSITION;

------------------------------------------------------------
-- 3. NULL VALUE ANALYSIS
------------------------------------------------------------
SELECT

    COUNT(*) AS total_rows,

    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)
        AS null_order_id,

    SUM(CASE WHEN payment_sequential IS NULL THEN 1 ELSE 0 END)
        AS null_payment_sequential,

    SUM(CASE WHEN payment_type IS NULL THEN 1 ELSE 0 END)
        AS null_payment_type,

    SUM(CASE WHEN payment_installments IS NULL THEN 1 ELSE 0 END)
        AS null_installments,

    SUM(CASE WHEN payment_value IS NULL THEN 1 ELSE 0 END)
        AS null_payment_value

FROM bronze.olist_order_payments;

------------------------------------------------------------
-- 4. PRIMARY KEY VALIDATION
------------------------------------------------------------

SELECT

    order_id,

    payment_sequential,

    COUNT(*) AS duplicate_count

FROM bronze.olist_order_payments

GROUP BY
    order_id,
    payment_sequential

HAVING COUNT(*)>1

ORDER BY duplicate_count DESC;

------------------------------------------------------------

SELECT *

FROM bronze.olist_order_payments

WHERE order_id IS NULL
OR payment_sequential IS NULL;

------------------------------------------------------------
-- 5. PAYMENT SEQUENTIAL VALIDATION
------------------------------------------------------------

SELECT *

FROM bronze.olist_order_payments

WHERE payment_sequential<=0;

------------------------------------------------------------
-- 6. PAYMENT TYPE VALIDATION
------------------------------------------------------------

SELECT DISTINCT payment_type

FROM bronze.olist_order_payments

ORDER BY payment_type;

------------------------------------------------------------

SELECT *

FROM bronze.olist_order_payments

WHERE payment_type NOT IN
(
'credit_card',
'boleto',
'voucher',
'debit_card'
);

------------------------------------------------------------
-- 7. PAYMENT INSTALLMENTS VALIDATION
------------------------------------------------------------

SELECT *

FROM bronze.olist_order_payments

WHERE payment_installments<=0;

------------------------------------------------------------

SELECT

    MIN(payment_installments) AS minimum_installments,

    MAX(payment_installments) AS maximum_installments,

    AVG(payment_installments) AS average_installments

FROM bronze.olist_order_payments;

------------------------------------------------------------
-- 8. PAYMENT VALUE VALIDATION
------------------------------------------------------------

SELECT *

FROM bronze.olist_order_payments

WHERE payment_value<=0;

------------------------------------------------------------

SELECT

    MIN(payment_value) AS minimum_payment,

    MAX(payment_value) AS maximum_payment,

    AVG(payment_value) AS average_payment

FROM bronze.olist_order_payments;

------------------------------------------------------------

SELECT *

FROM bronze.olist_order_payments

WHERE payment_value>50000;

------------------------------------------------------------
-- 9. REFERENTIAL INTEGRITY
------------------------------------------------------------

SELECT

COUNT(*) AS payments_without_orders

FROM bronze.olist_order_payments p

LEFT JOIN bronze.olist_orders o

ON p.order_id=o.order_id

WHERE o.order_id IS NULL;

------------------------------------------------------------
-- 10. DISTRIBUTION ANALYSIS
------------------------------------------------------------

SELECT

payment_type,

COUNT(*) AS total_payments

FROM bronze.olist_order_payments

GROUP BY payment_type

ORDER BY total_payments DESC;

------------------------------------------------------------

SELECT

order_id,

COUNT(*) AS total_payment_records

FROM bronze.olist_order_payments

GROUP BY order_id

ORDER BY total_payment_records DESC;

------------------------------------------------------------
-- 11. SAMPLE DATA
------------------------------------------------------------

SELECT TOP (20) *

FROM bronze.olist_order_payments;