USE Olist_Datawarehouse;
GO

/*====================================================================
  DATA QUALITY VALIDATION
  TABLE: bronze.olist_order_reviews
  LAYER: Bronze
  PURPOSE:
      Validate review data before loading into the Silver layer.

  VALIDATIONS
      1. Row Count
      2. Schema Validation
      3. Primary Key Validation
      4. Review ID Validation
      5. Order ID Validation
      6. Review Score Validation
      7. Review Comment Validation
      8. Date Validation
      9. Referential Integrity
      10. Distribution Analysis
=====================================================================*/


/*====================================================================
1. ROW COUNT
=====================================================================*/
SELECT
    COUNT(*) AS total_rows
FROM bronze.olist_order_reviews;



/*====================================================================
2. SCHEMA VALIDATION
=====================================================================*/
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA='bronze'
AND TABLE_NAME='olist_order_reviews'
ORDER BY ORDINAL_POSITION;



/*====================================================================
3. PRIMARY KEY VALIDATION
=====================================================================*/

-- Null Review IDs
SELECT *
FROM bronze.olist_order_reviews
WHERE review_id IS NULL;

-- Duplicate Review IDs
SELECT
    review_id,
    COUNT(*) duplicate_count
FROM bronze.olist_order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;



/*====================================================================
4. REVIEW ID FORMAT VALIDATION
=====================================================================*/

-- Leading / trailing spaces
SELECT review_id
FROM bronze.olist_order_reviews
WHERE review_id <> LTRIM(RTRIM(review_id));

-- Unexpected characters
SELECT review_id
FROM bronze.olist_order_reviews
WHERE review_id LIKE '%"%'
   OR review_id LIKE '% %';

-- Expected UUID length
SELECT review_id
FROM bronze.olist_order_reviews
WHERE LEN(review_id) <> 32;

-- Non hexadecimal characters
SELECT review_id
FROM bronze.olist_order_reviews
WHERE review_id LIKE '%[^0-9a-f]%';



/*====================================================================
5. ORDER ID VALIDATION
=====================================================================*/

-- Missing Order IDs
SELECT *
FROM bronze.olist_order_reviews
WHERE order_id IS NULL;

-- Invalid formatting
SELECT order_id
FROM bronze.olist_order_reviews
WHERE order_id <> LTRIM(RTRIM(order_id))
   OR order_id LIKE '%"%'
   OR order_id LIKE '% %';

-- Invalid Length
SELECT order_id
FROM bronze.olist_order_reviews
WHERE LEN(order_id) <> 32;



/*====================================================================
6. REVIEW SCORE VALIDATION
=====================================================================*/

-- Missing review score
SELECT *
FROM bronze.olist_order_reviews
WHERE review_score IS NULL;

-- Invalid review score
SELECT *
FROM bronze.olist_order_reviews
WHERE TRY_CONVERT(INT,review_score) IS NULL
   OR review_score NOT BETWEEN 1 AND 5;

-- Score distribution
SELECT
    review_score,
    COUNT(*) total_reviews
FROM bronze.olist_order_reviews
GROUP BY review_score
ORDER BY review_score;



/*====================================================================
7. REVIEW COMMENT VALIDATION
=====================================================================*/

-- Missing title
SELECT COUNT(*) missing_titles
FROM bronze.olist_order_reviews
WHERE review_comment_title IS NULL
   OR LTRIM(RTRIM(review_comment_title))='';

-- Missing message
SELECT COUNT(*) missing_messages
FROM bronze.olist_order_reviews
WHERE review_comment_message IS NULL
   OR LTRIM(RTRIM(review_comment_message))='';

-- Leading/trailing spaces
SELECT
    review_id,
    review_comment_title,
    review_comment_message
FROM bronze.olist_order_reviews
WHERE review_comment_title<>LTRIM(RTRIM(review_comment_title))
   OR review_comment_message<>LTRIM(RTRIM(review_comment_message));

-- Quotes inside comments
SELECT
    review_id,
    review_comment_title,
    review_comment_message
FROM bronze.olist_order_reviews
WHERE review_comment_title LIKE '%"%'
   OR review_comment_message LIKE '%"%';

-- Extremely long comments
SELECT
    review_id,
    LEN(review_comment_message) comment_length
FROM bronze.olist_order_reviews
WHERE LEN(review_comment_message) > 5000;



/*====================================================================
8. DATE VALIDATION
=====================================================================*/

-- Missing creation dates
SELECT *
FROM bronze.olist_order_reviews
WHERE review_creation_date IS NULL;

-- Invalid datetime values
SELECT *
FROM bronze.olist_order_reviews
WHERE TRY_CONVERT(DATETIME,review_creation_date) IS NULL
   OR (
        review_answer_timestamp IS NOT NULL
        AND TRY_CONVERT(DATETIME,review_answer_timestamp) IS NULL
      );

-- Answer before review creation
SELECT *
FROM bronze.olist_order_reviews
WHERE review_answer_timestamp < review_creation_date;

-- Future review dates
SELECT *
FROM bronze.olist_order_reviews
WHERE review_creation_date > GETDATE();

-- Future answer timestamps
SELECT *
FROM bronze.olist_order_reviews
WHERE review_answer_timestamp > GETDATE();



/*====================================================================
9. REFERENTIAL INTEGRITY
=====================================================================*/

-- Reviews referencing missing orders
SELECT
    COUNT(*) AS reviews_without_orders
FROM bronze.olist_order_reviews r
LEFT JOIN bronze.olist_orders o
ON r.order_id=o.order_id
WHERE o.order_id IS NULL;



/*====================================================================
10. BUSINESS RULE VALIDATION
=====================================================================*/

-- Orders having multiple reviews
SELECT
    order_id,
    COUNT(*) review_count
FROM bronze.olist_order_reviews
GROUP BY order_id
HAVING COUNT(*)>1
ORDER BY review_count DESC;

-- Duplicate review messages
SELECT
    order_id,
    review_comment_message,
    COUNT(*) duplicate_reviews
FROM bronze.olist_order_reviews
WHERE review_comment_message IS NOT NULL
GROUP BY
    order_id,
    review_comment_message
HAVING COUNT(*)>1;



/*====================================================================
11. DATA DISTRIBUTION
=====================================================================*/

-- Reviews by year
SELECT
    YEAR(review_creation_date) review_year,
    COUNT(*) total_reviews
FROM bronze.olist_order_reviews
GROUP BY YEAR(review_creation_date)
ORDER BY review_year;

-- Average review score
SELECT
    AVG(CAST(review_score AS DECIMAL(4,2))) average_score
FROM bronze.olist_order_reviews;

-- Maximum comment length
SELECT
    MAX(LEN(review_comment_message)) longest_comment
FROM bronze.olist_order_reviews;



/*====================================================================
12. QUALITY SUMMARY
=====================================================================*/

SELECT
    COUNT(*) total_reviews,

    SUM(CASE WHEN review_id IS NULL THEN 1 ELSE 0 END) missing_review_ids,

    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) missing_order_ids,

    SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END) missing_scores,

    SUM(CASE WHEN review_comment_title IS NULL THEN 1 ELSE 0 END) missing_titles,

    SUM(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 END) missing_messages,

    SUM(CASE WHEN review_creation_date IS NULL THEN 1 ELSE 0 END) missing_creation_dates

FROM bronze.olist_order_reviews;
GO