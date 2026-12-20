
/*
===============================================================================
Script:      04_run_silver_etl.sql
Purpose:     Execute the complete Silver-layer ETL pipeline.

Description:
             Orchestrates the Silver transformation procedures, records
             pipeline- and table-level load statistics, and captures execution
             status, row counts, duration, and errors.

             Each Silver table is processed through its dedicated load
             procedure and logged against the current pipeline batch.

Project:     Olist SQL Data Warehouse
Layer:       Silver
Load Type:   Full Refresh
===============================================================================
*/

USE Olist_Datawarehouse;
GO


CREATE OR ALTER PROCEDURE silver.Run_Silver_ETL_Pipeline

AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    DECLARE

        @BatchID INT,

        @StartTime DATETIME2(0)=SYSDATETIME(),

        @TableStart DATETIME2(0),
        @TableName SYSNAME,
        @RowsInserted INT,
        @RowsRejected INT;



    -------------------------------------------------------
    -- Start Pipeline Logging
    -------------------------------------------------------

    INSERT INTO silver.Load_history
    (
        PipelineName,
        StartTime,
        Status
    )

    VALUES
    (
        'Silver ETL Pipeline',
        @StartTime,
        'RUNNING'
    );


    SET @BatchID = SCOPE_IDENTITY();



BEGIN TRY



-----------------------------------------------------------
-- CUSTOMERS
-----------------------------------------------------------

SET @TableName = 'olist_customers';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_customers
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;


INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_customers',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- GEOLOCATION
-----------------------------------------------------------

SET @TableName = 'olist_geolocation';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_geolocation
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;


INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_geolocation',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- ORDERS
-----------------------------------------------------------

SET @TableName = 'olist_orders';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_orders
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;


INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_orders',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- ORDER ITEMS
-----------------------------------------------------------

SET @TableName = 'olist_order_items';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_order_items
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;


INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_order_items',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- PAYMENTS
-----------------------------------------------------------

SET @TableName = 'olist_order_payments';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_payments
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;


INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_order_payments',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- PRODUCTS
-----------------------------------------------------------

SET @TableName = 'olist_products';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_products
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;


INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_products',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- SELLERS
-----------------------------------------------------------

SET @TableName = 'olist_sellers';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_sellers
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;

INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_sellers',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- PRODUCT CATEGORY
-----------------------------------------------------------

SET @TableName = 'olist_product_category';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_product_category
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;


INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_product_category',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- REVIEWS
-----------------------------------------------------------

SET @TableName = 'olist_order_reviews';

SET @TableStart = SYSDATETIME();

SET @RowsInserted = 0;

SET @RowsRejected = 0;

EXEC silver.load_silver_reviews
     @RowsInserted = @RowsInserted OUTPUT,
     @RowsRejected = @RowsRejected OUTPUT;


INSERT INTO silver.Load_history_details
(
BatchID,
TableName,
RowsInserted,
RowsRejected,
StartTime,
EndTime,
DurationSeconds,
Status
)

VALUES
(
@BatchID,
'olist_order_reviews',
@RowsInserted,
@RowsRejected,
@TableStart,
SYSDATETIME(),
DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
'SUCCESS'
);



-----------------------------------------------------------
-- COMPLETE PIPELINE
-----------------------------------------------------------

UPDATE silver.Load_history

SET

EndTime = SYSDATETIME(),

DurationSeconds =
DATEDIFF(SECOND,@StartTime,SYSDATETIME()),

Status='SUCCESS'


WHERE BatchID=@BatchID;



END TRY



BEGIN CATCH

    -------------------------------------------------------
    -- Log the table that failed
    -------------------------------------------------------

    INSERT INTO silver.Load_history_details
    (
        BatchID,
        TableName,
        RowsInserted,
        RowsRejected,
        StartTime,
        EndTime,
        DurationSeconds,
        Status,
        ErrorMessage
    )
    VALUES
    (
        @BatchID,
        @TableName,
        0,
        0,
        @TableStart,
        SYSDATETIME(),
        DATEDIFF
        (
            SECOND,
            @TableStart,
            SYSDATETIME()
        ),
        'FAILED',
        ERROR_MESSAGE()
    );

    -------------------------------------------------------
    -- Update main pipeline history
    -------------------------------------------------------

    UPDATE silver.Load_history
    SET
        EndTime = SYSDATETIME(),

        DurationSeconds =
            DATEDIFF
            (
                SECOND,
                @StartTime,
                SYSDATETIME()
            ),

        Status = 'FAILED',

        ErrorMessage = ERROR_MESSAGE()

    WHERE BatchID = @BatchID;

    -------------------------------------------------------
    -- Return the original error
    -------------------------------------------------------

    THROW;

END CATCH


END;
GO

SELECT 
    name
FROM sys.procedures
WHERE schema_id = SCHEMA_ID('silver');

DECLARE
    @Inserted INT,
    @Rejected INT;

EXEC silver.load_silver_orders
    @RowsInserted = @Inserted OUTPUT,
    @RowsRejected = @Rejected OUTPUT;

SELECT
    @Inserted AS RowsInserted,
    @Rejected AS RowsRejected;

    SELECT COUNT(*)
FROM silver.olist_orders;

EXEC silver.Run_Silver_ETL_Pipeline;

SELECT *
FROM silver.Load_history
ORDER BY BatchID DESC;

SELECT *
FROM silver.Load_history_details
ORDER BY DetailID;

SELECT COUNT(*) AS InvalidReviews
FROM bronze.olist_order_reviews
WHERE TRY_CONVERT(INT, review_score) NOT BETWEEN 1 AND 5
   OR TRY_CONVERT(INT, review_score) IS NULL;

   SELECT COUNT(*)
FROM bronze.olist_geolocation;

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT review_id) AS DistinctReviewIDs
FROM bronze.olist_order_reviews;
SELECT
    review_id,
    COUNT(*) AS DuplicateCount
FROM bronze.olist_order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;