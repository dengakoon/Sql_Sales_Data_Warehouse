USE Olist_Datawarehouse;
GO

/*
===============================================================================
Script:      06_validate_gold_analytics_views.sql
Purpose:     Validate Gold-layer analytics views used for reporting.

Description:
             Validates the analytical views used by reporting and BI consumers.
             Checks view availability, expected row grain, duplicate records,
             NULL handling, aggregation consistency, and reconciliation against
             the underlying Gold fact and dimension tables.

             The validation covers:
                 - Sales analytics
                 - Customer analytics
                 - Product analytics
                 - Delivery analytics
                 - Seller performance
                 - Review performance

             These checks validate analytical correctness and do not replace
             the business reports that consume the views.

Project:     Olist SQL Data Warehouse
Layer:       Gold
Object Type: Analytics Views
Load Type:   Full Refresh
===============================================================================
*/


/*===========================================================================
1. VERIFY ANALYTICS VIEWS EXIST
===========================================================================*/

SELECT
    v.name AS view_name,
    s.name AS schema_name
FROM sys.views v
INNER JOIN sys.schemas s
    ON v.schema_id = s.schema_id
WHERE s.name = 'gold'
  AND v.name IN
  (
      'vw_sales_summary',
      'vw_customer_summary',
      'vw_product_summary',
      'vw_delivery_summary',
      'vw_seller_performance',
      'vw_review_performance'
  )
ORDER BY
    v.name;


/*===========================================================================
2. VIEW ROW COUNTS
===========================================================================*/

SELECT
    'vw_sales_summary' AS view_name,
    COUNT(*) AS row_count
FROM gold.vw_sales_summary

UNION ALL

SELECT
    'vw_customer_summary',
    COUNT(*)
FROM gold.vw_customer_summary

UNION ALL

SELECT
    'vw_product_summary',
    COUNT(*)
FROM gold.vw_product_summary

UNION ALL

SELECT
    'vw_delivery_summary',
    COUNT(*)
FROM gold.vw_delivery_summary

UNION ALL

SELECT
    'vw_seller_performance',
    COUNT(*)
FROM gold.vw_seller_performance

UNION ALL

SELECT
    'vw_review_performance',
    COUNT(*)
FROM gold.vw_review_performance;


/*===========================================================================
3. SALES SUMMARY VIEW
Expected Grain:
    One row per sales order item.

Expected:
    Row count should match gold.fact_sales.
===========================================================================*/

SELECT
    'Sales Summary - Row Count' AS validation_check,
    COUNT(*) AS sales_view_rows,
    (
        SELECT COUNT(*)
        FROM gold.fact_sales
    ) AS fact_sales_rows,
    CASE
        WHEN COUNT(*) =
             (
                 SELECT COUNT(*)
                 FROM gold.fact_sales
             )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM gold.vw_sales_summary;


/*===========================================================================
4. SALES SUMMARY - DUPLICATE SALES KEYS
===========================================================================*/

SELECT
    sales_key,
    COUNT(*) AS duplicate_count
FROM gold.vw_sales_summary
GROUP BY
    sales_key
HAVING COUNT(*) > 1;


/*===========================================================================
5. SALES SUMMARY - REVENUE RECONCILIATION
===========================================================================*/

SELECT

    CAST(
        SUM(ISNULL(v.total_value,0))
        AS DECIMAL(18,2)
    ) AS view_total_revenue,

    CAST(
        (
            SELECT
                SUM(
                    ISNULL(price,0)
                    + ISNULL(freight_value,0)
                )
            FROM gold.fact_sales
        )
        AS DECIMAL(18,2)
    ) AS fact_total_revenue,

    CASE
        WHEN
            SUM(ISNULL(v.total_value,0))
            =
            (
                SELECT
                    SUM(
                        ISNULL(price,0)
                        + ISNULL(freight_value,0)
                    )
                FROM gold.fact_sales
            )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM gold.vw_sales_summary v;


/*===========================================================================
6. SALES SUMMARY - ORDER COUNT RECONCILIATION
===========================================================================*/

SELECT

    COUNT(DISTINCT v.order_id) AS view_total_orders,

    (
        SELECT COUNT(DISTINCT order_id)
        FROM gold.fact_sales
    ) AS fact_total_orders,

    CASE
        WHEN COUNT(DISTINCT v.order_id) =
             (
                 SELECT COUNT(DISTINCT order_id)
                 FROM gold.fact_sales
             )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM gold.vw_sales_summary v;


/*===========================================================================
7. CUSTOMER SUMMARY VIEW
Expected Grain:
    One row per customer.

Expected:
    Customer count should match gold.dim_customers.
===========================================================================*/

SELECT
    'Customer Summary - Row Count' AS validation_check,
    COUNT(*) AS view_rows,
    (
        SELECT COUNT(*)
        FROM gold.dim_customers
    ) AS dimension_rows,
    CASE
        WHEN COUNT(*) =
             (
                 SELECT COUNT(*)
                 FROM gold.dim_customers
             )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM gold.vw_customer_summary;


/*===========================================================================
8. CUSTOMER SUMMARY - DUPLICATE CUSTOMER IDs
===========================================================================*/

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM gold.vw_customer_summary
GROUP BY
    customer_id
HAVING COUNT(*) > 1;


/*===========================================================================
9. CUSTOMER SUMMARY - REVENUE RECONCILIATION
===========================================================================*/

SELECT

    CAST(
        SUM(ISNULL(total_customer_value,0))
        AS DECIMAL(18,2)
    ) AS view_total_customer_value,

    CAST(
        (
            SELECT
                SUM(
                    ISNULL(price,0)
                    + ISNULL(freight_value,0)
                )
            FROM gold.fact_sales
        )
        AS DECIMAL(18,2)
    ) AS fact_total_revenue,

    CASE
        WHEN
            SUM(ISNULL(total_customer_value,0))
            =
            (
                SELECT
                    SUM(
                        ISNULL(price,0)
                        + ISNULL(freight_value,0)
                    )
                FROM gold.fact_sales
            )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM gold.vw_customer_summary;


/*===========================================================================
10. PRODUCT SUMMARY VIEW
Expected Grain:
    One row per product.

Expected:
    Product count should match gold.dim_products.
===========================================================================*/

SELECT
    'Product Summary - Row Count' AS validation_check,
    COUNT(*) AS view_rows,
    (
        SELECT COUNT(*)
        FROM gold.dim_products
    ) AS dimension_rows,
    CASE
        WHEN COUNT(*) =
             (
                 SELECT COUNT(*)
                 FROM gold.dim_products
             )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM gold.vw_product_summary;


/*===========================================================================
11. PRODUCT SUMMARY - DUPLICATE PRODUCTS
===========================================================================*/

SELECT
    product_id,
    COUNT(*) AS duplicate_count
FROM gold.vw_product_summary
GROUP BY
    product_id
HAVING COUNT(*) > 1;


/*===========================================================================
12. PRODUCT SUMMARY - REVENUE RECONCILIATION
===========================================================================*/

SELECT

    CAST(
        SUM(ISNULL(total_sales_value,0))
        AS DECIMAL(18,2)
    ) AS view_total_sales_value,

    CAST(
        (
            SELECT
                SUM(
                    ISNULL(price,0)
                    + ISNULL(freight_value,0)
                )
            FROM gold.fact_sales
        )
        AS DECIMAL(18,2)
    ) AS fact_total_sales_value,

    CASE
        WHEN
            SUM(ISNULL(total_sales_value,0))
            =
            (
                SELECT
                    SUM(
                        ISNULL(price,0)
                        + ISNULL(freight_value,0)
                    )
                FROM gold.fact_sales
            )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM gold.vw_product_summary;


/*===========================================================================
13. DELIVERY SUMMARY VIEW
Expected Grain:
    One row per sales order item.

Expected:
    Row count should match gold.fact_sales.
===========================================================================*/

SELECT
    'Delivery Summary - Row Count' AS validation_check,
    COUNT(*) AS view_rows,
    (
        SELECT COUNT(*)
        FROM gold.fact_sales
    ) AS fact_sales_rows,
    CASE
        WHEN COUNT(*) =
             (
                 SELECT COUNT(*)
                 FROM gold.fact_sales
             )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM gold.vw_delivery_summary;


/*===========================================================================
14. DELIVERY SUMMARY - DUPLICATE SALES KEYS
===========================================================================*/

SELECT
    sales_key,
    COUNT(*) AS duplicate_count
FROM gold.vw_delivery_summary
GROUP BY
    sales_key
HAVING COUNT(*) > 1;


/*===========================================================================
15. DELIVERY SUMMARY - DELIVERY METRIC CHECK
===========================================================================*/

SELECT
    COUNT(*) AS total_rows,

    SUM(
        CASE
            WHEN delivery_days IS NULL
                THEN 1
            ELSE 0
        END
    ) AS missing_delivery_days,

    SUM(
        CASE
            WHEN delivery_delay_days IS NULL
                THEN 1
            ELSE 0
        END
    ) AS missing_delivery_delay_days,

    SUM(
        CASE
            WHEN is_late IS NULL
                THEN 1
            ELSE 0
        END
    ) AS missing_late_status

FROM gold.vw_delivery_summary;


/*===========================================================================
16. SELLER PERFORMANCE VIEW
Expected Grain:
    One row per seller.

Expected:
    Seller count should match gold.dim_sellers.
===========================================================================*/

SELECT
    'Seller Performance - Row Count' AS validation_check,
    COUNT(*) AS view_rows,
    (
        SELECT COUNT(*)
        FROM gold.dim_sellers
    ) AS dimension_rows,
    CASE
        WHEN COUNT(*) =
             (
                 SELECT COUNT(*)
                 FROM gold.dim_sellers
             )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM gold.vw_seller_performance;


/*===========================================================================
17. SELLER PERFORMANCE - DUPLICATE SELLERS
===========================================================================*/

SELECT
    seller_id,
    COUNT(*) AS duplicate_count
FROM gold.vw_seller_performance
GROUP BY
    seller_id
HAVING COUNT(*) > 1;


/*===========================================================================
18. SELLER PERFORMANCE - REVENUE RECONCILIATION
===========================================================================*/

SELECT

    CAST(
        SUM(ISNULL(total_revenue,0))
        AS DECIMAL(18,2)
    ) AS view_total_revenue,

    CAST(
        (
            SELECT
                SUM(
                    ISNULL(price,0)
                    + ISNULL(freight_value,0)
                )
            FROM gold.fact_sales
        )
        AS DECIMAL(18,2)
    ) AS fact_total_revenue,

    CASE
        WHEN
            SUM(ISNULL(total_revenue,0))
            =
            (
                SELECT
                    SUM(
                        ISNULL(price,0)
                        + ISNULL(freight_value,0)
                    )
                FROM gold.fact_sales
            )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM gold.vw_seller_performance;


/*===========================================================================
19. REVIEW PERFORMANCE VIEW
Expected Grain:
    One row per review score / review category /
    delivery time bucket / delivery status combination.
===========================================================================*/

SELECT

    COUNT(*) AS total_view_rows,

    COUNT(
        DISTINCT
        CONCAT(
            review_score,
            '|',
            review_category,
            '|',
            delivery_time_bucket,
            '|',
            delivery_status
        )
    ) AS distinct_combinations

FROM gold.vw_review_performance;


/*===========================================================================
20. REVIEW PERFORMANCE - REVIEW SCORE VALIDATION
===========================================================================*/

SELECT
    review_score,
    review_category,
    COUNT(*) AS row_count
FROM gold.vw_review_performance
GROUP BY
    review_score,
    review_category
ORDER BY
    review_score;


/*===========================================================================
21. REVIEW PERFORMANCE - NEGATIVE REVIEW VALIDATION
===========================================================================*/

SELECT

    SUM(ISNULL(negative_review_count,0))
        AS view_negative_reviews,

    (
        SELECT
            COUNT(*)
        FROM gold.fact_sales
        WHERE review_score IN (1,2)
    ) AS fact_negative_reviews,

    CASE
        WHEN
            SUM(ISNULL(negative_review_count,0))
            =
            (
                SELECT
                    COUNT(*)
                FROM gold.fact_sales
                WHERE review_score IN (1,2)
            )
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM gold.vw_review_performance;


/*===========================================================================
22. REVIEW PERFORMANCE - AVERAGE REVIEW SCORE RANGE
===========================================================================*/

SELECT

    MIN(average_review_score) AS minimum_average_review_score,

    MAX(average_review_score) AS maximum_average_review_score,

    CASE
        WHEN
            MIN(average_review_score) >= 1
            AND MAX(average_review_score) <= 5
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM gold.vw_review_performance;


/*===========================================================================
23. DELIVERY STATUS VALIDATION
===========================================================================*/

SELECT

    delivery_status,

    COUNT(*) AS row_count

FROM gold.vw_review_performance

GROUP BY
    delivery_status

ORDER BY
    delivery_status;


/*===========================================================================
24. DELIVERY TIME BUCKET VALIDATION
===========================================================================*/

SELECT

    delivery_time_bucket,

    COUNT(*) AS row_count

FROM gold.vw_review_performance

GROUP BY
    delivery_time_bucket

ORDER BY

    CASE
        WHEN delivery_time_bucket = '0-3 Days'
            THEN 1
        WHEN delivery_time_bucket = '4-7 Days'
            THEN 2
        WHEN delivery_time_bucket = '8-14 Days'
            THEN 3
        WHEN delivery_time_bucket = '15-21 Days'
            THEN 4
        WHEN delivery_time_bucket = '22+ Days'
            THEN 5
        WHEN delivery_time_bucket = 'Unknown'
            THEN 6
        ELSE 7
    END;


/*===========================================================================
25. NULL CHECK - ANALYTICS VIEWS
===========================================================================*/


SELECT

    'vw_sales_summary' AS view_name,

    COUNT(*) AS total_rows,

    SUM(
        CASE
            WHEN order_id IS NULL
                THEN 1
            ELSE 0
        END
    ) AS null_order_ids,

    SUM(
        CASE
            WHEN customer_id IS NULL
                THEN 1
            ELSE 0
        END
    ) AS null_customer_ids,

    SUM(
        CASE
            WHEN product_id IS NULL
                THEN 1
            ELSE 0
        END
    ) AS null_product_ids,

    SUM(
        CASE
            WHEN seller_id IS NULL
                THEN 1
            ELSE 0
        END
    ) AS null_seller_ids

FROM gold.vw_sales_summary;

/*===========================================================================
26. CUSTOMER VIEW - BUSINESS METRIC SANITY CHECK
===========================================================================*/

SELECT

    COUNT(*) AS total_customers,

    SUM(
        CASE
            WHEN total_orders < 0
                THEN 1
            ELSE 0
        END
    ) AS negative_order_counts,

    SUM(
        CASE
            WHEN total_customer_value < 0
                THEN 1
            ELSE 0
        END
    ) AS negative_customer_values,

    SUM(
        CASE
            WHEN average_review_score < 1
              OR average_review_score > 5
                THEN 1
            ELSE 0
        END
    ) AS invalid_review_scores

FROM gold.vw_customer_summary;


/*===========================================================================
27. PRODUCT VIEW - BUSINESS METRIC SANITY CHECK
===========================================================================*/

SELECT

    COUNT(*) AS total_products,

    SUM(
        CASE
            WHEN total_items_sold < 0
                THEN 1
            ELSE 0
        END
    ) AS negative_item_counts,

    SUM(
        CASE
            WHEN total_sales_value < 0
                THEN 1
            ELSE 0
        END
    ) AS negative_sales_values,

    SUM(
        CASE
            WHEN average_review_score < 1
              OR average_review_score > 5
                THEN 1
            ELSE 0
        END
    ) AS invalid_review_scores

FROM gold.vw_product_summary;


/*===========================================================================
28. SELLER VIEW - BUSINESS METRIC SANITY CHECK
===========================================================================*/

SELECT

    COUNT(*) AS total_sellers,

    SUM(
        CASE
            WHEN total_orders < 0
                THEN 1
            ELSE 0
        END
    ) AS negative_order_counts,

    SUM(
        CASE
            WHEN total_revenue < 0
                THEN 1
            ELSE 0
        END
    ) AS negative_revenue,

    SUM(
        CASE
            WHEN average_review_score < 1
              OR average_review_score > 5
                THEN 1
            ELSE 0
        END
    ) AS invalid_review_scores,

    SUM(
        CASE
            WHEN late_delivery_percentage < 0
              OR late_delivery_percentage > 100
                THEN 1
            ELSE 0
        END
    ) AS invalid_late_percentages

FROM gold.vw_seller_performance;


/*===========================================================================
29. REVIEW VIEW - PERCENTAGE SANITY CHECK
===========================================================================*/

SELECT

    SUM(
        CASE
            WHEN negative_review_percentage < 0
              OR negative_review_percentage > 100
                THEN 1
            ELSE 0
        END
    ) AS invalid_negative_review_percentages,

    SUM(
        CASE
            WHEN average_review_score < 1
              OR average_review_score > 5
                THEN 1
            ELSE 0
        END
    ) AS invalid_average_review_scores

FROM gold.vw_review_performance;


/*===========================================================================
30. FINAL VALIDATION SUMMARY
===========================================================================*/

SELECT

    'Gold Analytics Views' AS validation_area,

    (
        SELECT COUNT(*)
        FROM gold.vw_sales_summary
    ) AS sales_summary_rows,

    (
        SELECT COUNT(*)
        FROM gold.vw_customer_summary
    ) AS customer_summary_rows,

    (
        SELECT COUNT(*)
        FROM gold.vw_product_summary
    ) AS product_summary_rows,

    (
        SELECT COUNT(*)
        FROM gold.vw_delivery_summary
    ) AS delivery_summary_rows,

    (
        SELECT COUNT(*)
        FROM gold.vw_seller_performance
    ) AS seller_performance_rows,

    (
        SELECT COUNT(*)
        FROM gold.vw_review_performance
    ) AS review_performance_rows;

GO