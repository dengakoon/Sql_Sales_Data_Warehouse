
/*
===============================================================================
Script:      06_load_bronze_dynamic_pipeline.sql
Purpose:     Dynamically load and audit data from raw tables into Bronze.

Description:
             Loads configured raw tables into typed Bronze tables using
             metadata-driven transformations, batch tracking, and execution
             logging.

Project:     Olist SQL Data Warehouse
===============================================================================
*/

USE Olist_Datawarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.Load_Bronze_Dynamic_Logged_Batch
    @SourceSystem NVARCHAR(50) = 'Olist Raw',
    @LoadDatetime DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @LoadDatetime IS NULL
        SET @LoadDatetime = GETDATE();

    DECLARE 
        @raw_table NVARCHAR(200),
        @bronze_table NVARCHAR(200),
        @raw_schema NVARCHAR(100),
        @raw_name NVARCHAR(100),
        @bronze_schema NVARCHAR(100),
        @bronze_name NVARCHAR(100),
        @sql NVARCHAR(MAX),
        @counter INT = 1,
        @max INT,
        @start DATETIME,
        @end DATETIME,
        @duration INT,
        @rows BIGINT,
        @batch_id INT,
        @ColumnList NVARCHAR(MAX),
        @SelectList NVARCHAR(MAX);

    -- =====================================
    -- Generate Batch ID safely
    -- =====================================
    BEGIN TRAN
        SELECT @batch_id = ISNULL(MAX(BatchID),0) + 1 
        FROM bronze.Load_history WITH (UPDLOCK, HOLDLOCK);
    COMMIT TRAN;

    PRINT '🎯 Starting BatchID = ' + CAST(@batch_id AS NVARCHAR);

    -- =====================================
    -- Load active tables
    -- =====================================
    IF OBJECT_ID('tempdb..#TableList') IS NOT NULL
        DROP TABLE #TableList;

    SELECT 
        ROW_NUMBER() OVER(ORDER BY id) AS rn,
        raw_table,
        bronze_table
    INTO #TableList
    FROM bronze.Bronze_Load_Config
    WHERE is_active = 1;

    SELECT @max = MAX(rn) FROM #TableList;

    -- =====================================
    -- Loop through tables
    -- =====================================
    WHILE @counter <= @max
    BEGIN
        SELECT 
            @raw_table = raw_table, 
            @bronze_table = bronze_table
        FROM #TableList
        WHERE rn = @counter;

        -- Split schema + table
        SET @raw_schema = PARSENAME(@raw_table, 2);
        SET @raw_name   = PARSENAME(@raw_table, 1);

        SET @bronze_schema = PARSENAME(@bronze_table, 2);
        SET @bronze_name   = PARSENAME(@bronze_table, 1);

        SET @start = GETDATE();
        SET @rows = 0;

        BEGIN TRY
            PRINT 'Processing ' + @bronze_table;

            BEGIN TRAN;

            -- =====================================
            -- TRUNCATE TABLE
            -- =====================================
            SET @sql = 'TRUNCATE TABLE ' 
                + QUOTENAME(@bronze_schema) + '.' + QUOTENAME(@bronze_name);

            EXEC sp_executesql @sql;

            -- =====================================
            -- BUILD COLUMN + SELECT LIST SAFELY
            -- =====================================
            SELECT 
                @ColumnList = STRING_AGG(QUOTENAME(c.name), ','),

                @SelectList = STRING_AGG(
                    CASE 
                        -- Numeric types
                        WHEN t.name IN ('int','bigint','smallint','tinyint','decimal','numeric','float')
                            THEN 'TRY_CAST(REPLACE(r.' + QUOTENAME(c.name) + ', ''"'','''') AS ' + t.name + ')'

                        -- Date types
                        WHEN t.name IN ('datetime','datetime2','date')
                            THEN 'TRY_CAST(r.' + QUOTENAME(c.name) + ' AS ' + t.name + ')'

                        -- Strings
                       ELSE
                        'LTRIM(RTRIM(
                            REPLACE(
                                REPLACE(
                                    REPLACE(r.' + QUOTENAME(c.name) + ',
                                        CHAR(13), ''''),
                                    CHAR(10), ''''),
                                ''"'','''')
                        ))'
                    END
                , ',')
            FROM sys.columns c
            JOIN sys.types t 
                ON c.user_type_id = t.user_type_id
            WHERE c.object_id = OBJECT_ID(@bronze_table)
            AND c.name NOT IN ('load_datetime','source_system','batch_id');

            -- =====================================
            -- BUILD INSERT STATEMENT
            -- =====================================
            SET @sql = '
INSERT INTO ' 
+ QUOTENAME(@bronze_schema) + '.' + QUOTENAME(@bronze_name) + '
(' + @ColumnList + ', load_datetime, source_system, batch_id)

SELECT 
' + @SelectList + ',
@LoadDatetime,
@SourceSystem,
@BatchID

FROM ' + QUOTENAME(@raw_schema) + '.' + QUOTENAME(@raw_name) + ' r';

            -- =====================================
            -- EXECUTE INSERT
            -- =====================================
            EXEC sp_executesql 
                @sql,
                N'@LoadDatetime DATETIME, @SourceSystem NVARCHAR(50), @BatchID INT',
                @LoadDatetime = @LoadDatetime,
                @SourceSystem = @SourceSystem,
                @BatchID = @batch_id;

            SET @rows = @@ROWCOUNT;

            COMMIT TRAN;

            SET @end = GETDATE();
            SET @duration = DATEDIFF(SECOND, @start, @end);

            -- =====================================
            -- LOG SUCCESS
            -- =====================================
            INSERT INTO bronze.Load_history
            (
                TableName, StartTime, EndTime, DurationSeconds,
                RowsInserted, Status, ErrorMessage, BatchID, SourceTable
            )
            VALUES
            (
                @bronze_table, @start, @end, @duration,
                @rows, 'SUCCESS', NULL, @batch_id, @raw_table
            );

            PRINT '✅ Loaded ' + @bronze_table 
                + ' (' + CAST(@rows AS NVARCHAR) 
                + ' rows in ' + CAST(@duration AS NVARCHAR) + ' sec)';

        END TRY
        BEGIN CATCH
            IF XACT_STATE() <> 0
                ROLLBACK TRAN;

            SET @end = GETDATE();
            SET @duration = DATEDIFF(SECOND, @start, @end);

            INSERT INTO bronze.Load_history
            (
                TableName, StartTime, EndTime, DurationSeconds,
                RowsInserted, Status, ErrorMessage, BatchID, SourceTable
            )
            VALUES
            (
                @bronze_table, @start, @end, @duration,
                NULL, 'FAILED',
                'Error: ' + ERROR_MESSAGE() 
                + ' | Line: ' + CAST(ERROR_LINE() AS NVARCHAR)
                + ' | Severity: ' + CAST(ERROR_SEVERITY() AS NVARCHAR),
                @batch_id, @raw_table
            );

            PRINT '❌ Error loading ' + @bronze_table;
            PRINT ERROR_MESSAGE();
        END CATCH;

        SET @counter = @counter + 1;
    END

    PRINT '🎯 BatchID = ' + CAST(@batch_id AS NVARCHAR) + ' completed!';
END;
GO

-- =====================================
-- Execute
-- =====================================
TRUNCATE TABLE bronze.olist_customers;
GO
EXEC bronze.Load_Bronze_Dynamic_Logged_Batch;
GO



SELECT
    'olist_customers' AS TableName,
    COUNT(*) AS Rows
FROM bronze.olist_customers

UNION ALL

SELECT
    'olist_geolocation',
    COUNT(*)
FROM bronze.olist_geolocation

UNION ALL

SELECT
    'olist_orders',
    COUNT(*)
FROM bronze.olist_orders

UNION ALL

SELECT
    'olist_order_items',
    COUNT(*)
FROM bronze.olist_order_items

UNION ALL

SELECT
    'olist_order_payments',
    COUNT(*)
FROM bronze.olist_order_payments

UNION ALL

SELECT
    'olist_order_reviews',
    COUNT(*)
FROM bronze.olist_order_reviews

UNION ALL

SELECT
    'olist_products',
    COUNT(*)
FROM bronze.olist_products

UNION ALL

SELECT
    'olist_sellers',
    COUNT(*)
FROM bronze.olist_sellers

UNION ALL

SELECT
    'olist_product_category',
    COUNT(*)
FROM bronze.olist_product_category;