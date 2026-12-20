USE Olist_Datawarehouse;
GO

/*====================================================================
  DATA QUALITY VALIDATION
  TABLE: bronze.olist_customers
  LAYER: Bronze
  PURPOSE:
      Validate customer data before loading into the Silver layer.

  VALIDATIONS
      1. Row Count
      2. Schema Validation
      3. Primary Key Validation
      4. Customer ID Validation
      5. Customer Unique ID Validation
      6. ZIP Code Validation
      7. City Validation
      8. State Validation
      9. Referential Integrity
      10. Distribution Analysis
      11. Quality Summary
=====================================================================*/


/*====================================================================
1. ROW COUNT
=====================================================================*/
SELECT
    COUNT(*) AS total_rows
FROM bronze.olist_customers;



/*====================================================================
2. SCHEMA VALIDATION
=====================================================================*/
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_customers'
ORDER BY ORDINAL_POSITION;



/*====================================================================
3. PRIMARY KEY VALIDATION
=====================================================================*/

-- Missing Customer IDs
SELECT *
FROM bronze.olist_customers
WHERE customer_id IS NULL;

-- Duplicate Customer IDs
SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM bronze.olist_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;



/*====================================================================
4. CUSTOMER ID VALIDATION
=====================================================================*/

-- Leading / Trailing Spaces
SELECT customer_id
FROM bronze.olist_customers
WHERE customer_id <> LTRIM(RTRIM(customer_id));

-- Quotes or embedded spaces
SELECT customer_id
FROM bronze.olist_customers
WHERE customer_id LIKE '%"%'
   OR customer_id LIKE '% %';

-- Invalid Length
SELECT customer_id
FROM bronze.olist_customers
WHERE LEN(customer_id) <> 32;

-- Invalid hexadecimal characters
SELECT customer_id
FROM bronze.olist_customers
WHERE customer_id LIKE '%[^0-9a-f]%';



/*====================================================================
5. CUSTOMER UNIQUE ID VALIDATION
=====================================================================*/

-- Missing IDs
SELECT *
FROM bronze.olist_customers
WHERE customer_unique_id IS NULL;

-- Duplicate Unique IDs (Expected in Olist)
SELECT
    customer_unique_id,
    COUNT(*) AS customer_count
FROM bronze.olist_customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
ORDER BY customer_count DESC;

-- Invalid Length
SELECT customer_unique_id
FROM bronze.olist_customers
WHERE LEN(customer_unique_id) <> 32;

-- Invalid Characters
SELECT customer_unique_id
FROM bronze.olist_customers
WHERE customer_unique_id LIKE '%[^0-9a-f]%';



/*====================================================================
6. ZIP CODE VALIDATION
=====================================================================*/

-- Missing ZIP Codes
SELECT *
FROM bronze.olist_customers
WHERE customer_zip_code_prefix IS NULL;

-- Invalid ZIP Length
SELECT customer_zip_code_prefix
FROM bronze.olist_customers
WHERE LEN(customer_zip_code_prefix) <> 5;

-- Non-numeric ZIP Codes
SELECT customer_zip_code_prefix
FROM bronze.olist_customers
WHERE customer_zip_code_prefix LIKE '%[^0-9]%';

-- Leading / Trailing Spaces
SELECT customer_zip_code_prefix
FROM bronze.olist_customers
WHERE customer_zip_code_prefix <> LTRIM(RTRIM(customer_zip_code_prefix));



/*====================================================================
7. CUSTOMER CITY VALIDATION
=====================================================================*/

-- Missing City
SELECT *
FROM bronze.olist_customers
WHERE customer_city IS NULL
   OR LTRIM(RTRIM(customer_city))='';

-- Leading / Trailing Spaces
SELECT customer_city
FROM bronze.olist_customers
WHERE customer_city <> LTRIM(RTRIM(customer_city));

-- Quotes
SELECT customer_city
FROM bronze.olist_customers
WHERE customer_city LIKE '%"%';

-- Distinct Cities
SELECT
    COUNT(DISTINCT customer_city) AS distinct_cities
FROM bronze.olist_customers;



/*====================================================================
8. CUSTOMER STATE VALIDATION
=====================================================================*/

-- Missing States
SELECT *
FROM bronze.olist_customers
WHERE customer_state IS NULL
   OR LTRIM(RTRIM(customer_state))='';

-- Invalid State Codes
SELECT DISTINCT customer_state
FROM bronze.olist_customers
WHERE customer_state NOT IN
(
'AC','AL','AP','AM','BA','CE','DF','ES',
'GO','MA','MT','MS','MG','PA','PB','PR',
'PE','PI','RJ','RN','RS','RO','RR','SC',
'SP','SE','TO'
);

-- Leading / Trailing Spaces
SELECT customer_state
FROM bronze.olist_customers
WHERE customer_state <> LTRIM(RTRIM(customer_state));



/*====================================================================
9. REFERENTIAL INTEGRITY
=====================================================================*/

-- Customers without Orders
SELECT
    COUNT(*) AS customers_without_orders
FROM bronze.olist_customers c
LEFT JOIN bronze.olist_orders o
ON c.customer_id=o.customer_id
WHERE o.customer_id IS NULL;



/*====================================================================
10. DATA DISTRIBUTION
=====================================================================*/

-- Customers per State
SELECT
    customer_state,
    COUNT(*) total_customers
FROM bronze.olist_customers
GROUP BY customer_state
ORDER BY total_customers DESC;

-- Top Cities
SELECT TOP (20)
    customer_city,
    COUNT(*) total_customers
FROM bronze.olist_customers
GROUP BY customer_city
ORDER BY total_customers DESC;

-- Distinct ZIP Codes
SELECT
    COUNT(DISTINCT customer_zip_code_prefix) AS distinct_zip_codes
FROM bronze.olist_customers;



/*====================================================================
11. QUALITY SUMMARY
=====================================================================*/

SELECT

    COUNT(*) AS total_rows,

    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)
        AS missing_customer_id,

    SUM(CASE WHEN customer_unique_id IS NULL THEN 1 ELSE 0 END)
        AS missing_customer_unique_id,

    SUM(CASE WHEN customer_zip_code_prefix IS NULL THEN 1 ELSE 0 END)
        AS missing_zip_code,

    SUM(CASE WHEN customer_city IS NULL THEN 1 ELSE 0 END)
        AS missing_city,

    SUM(CASE WHEN customer_state IS NULL THEN 1 ELSE 0 END)
        AS missing_state

FROM bronze.olist_customers;
GO