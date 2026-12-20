USE Olist_Datawarehouse;
GO

/*====================================================================
  DATA QUALITY SUMMARY REPORT
  LAYER: Bronze
  PURPOSE:
      Provide a complete overview of Bronze layer data quality
      before loading into the Silver layer.

  REPORT SECTIONS

      1. Table Row Counts
      2. Duplicate Summary
      3. Null Value Summary
      4. Referential Integrity Summary
      5. Overall Bronze Layer Status

=====================================================================*/

PRINT '==========================================================';
PRINT '      OLIST DATA WAREHOUSE - BRONZE QUALITY REPORT';
PRINT '==========================================================';
PRINT '';



/*====================================================================
1. ROW COUNTS
=====================================================================*/

PRINT '1. TABLE ROW COUNTS';
PRINT '-------------------';

SELECT
'Customers' AS Table_Name,
COUNT(*) AS Total_Rows
FROM bronze.olist_customers

UNION ALL

SELECT
'Orders',
COUNT(*)
FROM bronze.olist_orders

UNION ALL

SELECT
'Order Items',
COUNT(*)
FROM bronze.olist_order_items

UNION ALL

SELECT
'Payments',
COUNT(*)
FROM bronze.olist_order_payments

UNION ALL

SELECT
'Reviews',
COUNT(*)
FROM bronze.olist_order_reviews

UNION ALL

SELECT
'Products',
COUNT(*)
FROM bronze.olist_products

UNION ALL

SELECT
'Sellers',
COUNT(*)
FROM bronze.olist_sellers

UNION ALL

SELECT
'Geolocation',
COUNT(*)
FROM bronze.olist_geolocation

UNION ALL

SELECT
'Product Categories',
COUNT(*)
FROM bronze.olist_product_category;

PRINT '';



/*====================================================================
2. DUPLICATE SUMMARY
=====================================================================*/

PRINT '2. DUPLICATE RECORD SUMMARY';
PRINT '--------------------------';

SELECT
'Customers' Table_Name,
COUNT(*) Duplicate_Records
FROM
(
SELECT customer_id
FROM bronze.olist_customers
GROUP BY customer_id
HAVING COUNT(*)>1
)d

UNION ALL

SELECT
'Orders',
COUNT(*)
FROM
(
SELECT order_id
FROM bronze.olist_orders
GROUP BY order_id
HAVING COUNT(*)>1
)d

UNION ALL

SELECT
'Products',
COUNT(*)
FROM
(
SELECT product_id
FROM bronze.olist_products
GROUP BY product_id
HAVING COUNT(*)>1
)d

UNION ALL

SELECT
'Sellers',
COUNT(*)
FROM
(
SELECT seller_id
FROM bronze.olist_sellers
GROUP BY seller_id
HAVING COUNT(*)>1
)d

UNION ALL

SELECT
'Reviews',
COUNT(*)
FROM
(
SELECT review_id
FROM bronze.olist_order_reviews
GROUP BY review_id
HAVING COUNT(*)>1
)d

UNION ALL

SELECT
'Payments',
COUNT(*)
FROM
(
SELECT order_id,payment_sequential
FROM bronze.olist_order_payments
GROUP BY order_id,payment_sequential
HAVING COUNT(*)>1
)d

UNION ALL

SELECT
'Order Items',
COUNT(*)
FROM
(
SELECT order_id,order_item_id
FROM bronze.olist_order_items
GROUP BY order_id,order_item_id
HAVING COUNT(*)>1
)d;

PRINT '';



/*====================================================================
3. NULL VALUE SUMMARY
=====================================================================*/

PRINT '3. NULL VALUE SUMMARY';
PRINT '---------------------';

SELECT
'Customers' AS Table_Name,
SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) Missing_Primary_Key
FROM bronze.olist_customers

UNION ALL

SELECT
'Orders',
SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)
FROM bronze.olist_orders

UNION ALL

SELECT
'Products',
SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END)
FROM bronze.olist_products

UNION ALL

SELECT
'Sellers',
SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END)
FROM bronze.olist_sellers

UNION ALL

SELECT
'Reviews',
SUM(CASE WHEN review_id IS NULL THEN 1 ELSE 0 END)
FROM bronze.olist_order_reviews;



PRINT '';



/*====================================================================
4. REFERENTIAL INTEGRITY
=====================================================================*/

PRINT '4. REFERENTIAL INTEGRITY';
PRINT '------------------------';

SELECT
'Orders without Customers' AS Validation,
COUNT(*) Failed_Records
FROM bronze.olist_orders o
LEFT JOIN bronze.olist_customers c
ON o.customer_id=c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
'Order Items without Orders',
COUNT(*)
FROM bronze.olist_order_items oi
LEFT JOIN bronze.olist_orders o
ON oi.order_id=o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
'Order Items without Products',
COUNT(*)
FROM bronze.olist_order_items oi
LEFT JOIN bronze.olist_products p
ON oi.product_id=p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
'Order Items without Sellers',
COUNT(*)
FROM bronze.olist_order_items oi
LEFT JOIN bronze.olist_sellers s
ON oi.seller_id=s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT
'Payments without Orders',
COUNT(*)
FROM bronze.olist_order_payments p
LEFT JOIN bronze.olist_orders o
ON p.order_id=o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
'Reviews without Orders',
COUNT(*)
FROM bronze.olist_order_reviews r
LEFT JOIN bronze.olist_orders o
ON r.order_id=o.order_id
WHERE o.order_id IS NULL;

PRINT '';



/*====================================================================
5. DATA PROFILING
=====================================================================*/

PRINT '5. DATA PROFILING';
PRINT '-----------------';

SELECT

(SELECT COUNT(DISTINCT customer_state)
FROM bronze.olist_customers)
AS States,

(SELECT COUNT(DISTINCT customer_city)
FROM bronze.olist_customers)
AS Cities,

(SELECT COUNT(DISTINCT order_status)
FROM bronze.olist_orders)
AS Order_Statuses,

(SELECT COUNT(DISTINCT payment_type)
FROM bronze.olist_order_payments)
AS Payment_Types,

(SELECT COUNT(DISTINCT seller_state)
FROM bronze.olist_sellers)
AS Seller_States,

(SELECT COUNT(DISTINCT product_category_name)
FROM bronze.olist_products)
AS Product_Categories;

PRINT '';



/*====================================================================
6. BRONZE LAYER STATUS
=====================================================================*/

PRINT '6. BRONZE LAYER STATUS';
PRINT '----------------------';

SELECT

CASE

WHEN EXISTS
(
SELECT customer_id
FROM bronze.olist_customers
GROUP BY customer_id
HAVING COUNT(*)>1
)

OR EXISTS
(
SELECT order_id
FROM bronze.olist_orders
GROUP BY order_id
HAVING COUNT(*)>1
)

OR EXISTS
(
SELECT product_id
FROM bronze.olist_products
GROUP BY product_id
HAVING COUNT(*)>1
)

THEN 'WARNING'

ELSE 'PASSED'

END

AS Bronze_Data_Quality_Status;

PRINT '';

PRINT '==========================================================';
PRINT ' Bronze Layer Data Quality Validation Completed';
PRINT ' Ready for Silver Layer Processing';
PRINT '==========================================================';

GO