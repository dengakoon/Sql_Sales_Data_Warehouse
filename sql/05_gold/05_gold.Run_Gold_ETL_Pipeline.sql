USE Olist_Datawarehouse;
GO


/*===========================================================
PROCEDURE : gold.Run_Gold_ETL_Pipeline
LAYER     : Gold
AUTHOR    : Deng Akoon Majok

PURPOSE   : Executes complete Gold Layer ETL pipeline.

            Loads:
            - Dimension Tables
            - Fact Tables

            Tracks execution history.

TARGET LOG TABLES:
            gold.Load_History
            gold.Load_History_Details

LOAD TYPE:
            Full Refresh
===========================================================*/


CREATE OR ALTER PROCEDURE gold.Run_Gold_ETL_Pipeline

AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    DECLARE

        @BatchID INT,

        @StartTime DATETIME2(0)=SYSDATETIME(),

        @TableStart DATETIME2(0),

        @RowsInserted INT,

        @RowsRejected INT;



    ---------------------------------------------------------
    -- START PIPELINE LOG
    ---------------------------------------------------------

    INSERT INTO gold.Load_History
    (
        PipelineName,
        StartTime,
        Status
    )

    VALUES
    (
        'Gold ETL Pipeline',
        @StartTime,
        'RUNNING'
    );


    SET @BatchID = SCOPE_IDENTITY();



    BEGIN TRY

       BEGIN TRANSACTION;
    ---------------------------------------------------------
    -- CLEAR FACT TABLES FIRST
    ---------------------------------------------------------

    DELETE FROM gold.fact_sales;

    DELETE FROM gold.fact_payments;



    ---------------------------------------------------------
    -- DIM CUSTOMERS
    ---------------------------------------------------------

    SET @TableStart = SYSDATETIME();

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;

    EXEC gold.load_dim_customers
        @RowsInserted OUTPUT,
        @RowsRejected OUTPUT;



    INSERT INTO gold.Load_History_Details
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
        'dim_customers',
        @RowsInserted,
        @RowsRejected,
        @TableStart,
        SYSDATETIME(),
        DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
        'SUCCESS'
    );




    ---------------------------------------------------------
    -- DIM PRODUCTS
    ---------------------------------------------------------

    SET @TableStart = SYSDATETIME();

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    EXEC gold.load_dim_products
        @RowsInserted OUTPUT,
        @RowsRejected OUTPUT;



    INSERT INTO gold.Load_History_Details
    VALUES
    (
        @BatchID,
        'dim_products',
        @RowsInserted,
        @RowsRejected,
        @TableStart,
        SYSDATETIME(),
        DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
        'SUCCESS',
        NULL
    );




    ---------------------------------------------------------
    -- DIM SELLERS
    ---------------------------------------------------------

    SET @TableStart = SYSDATETIME();

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;

    EXEC gold.load_dim_sellers
        @RowsInserted OUTPUT,
        @RowsRejected OUTPUT;



    INSERT INTO gold.Load_History_Details
    VALUES
    (
        @BatchID,
        'dim_sellers',
        @RowsInserted,
        @RowsRejected,
        @TableStart,
        SYSDATETIME(),
        DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
        'SUCCESS',
        NULL
    );





    ---------------------------------------------------------
    -- DIM DATE
    ---------------------------------------------------------

    SET @TableStart = SYSDATETIME();

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;

    EXEC gold.load_dim_date
        @RowsInserted OUTPUT,
        @RowsRejected OUTPUT;



    INSERT INTO gold.Load_History_Details
    VALUES
    (
        @BatchID,
        'dim_date',
        @RowsInserted,
        @RowsRejected,
        @TableStart,
        SYSDATETIME(),
        DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
        'SUCCESS',
        NULL
    );





    ---------------------------------------------------------
    -- FACT SALES
    ---------------------------------------------------------

    SET @TableStart = SYSDATETIME();

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    EXEC gold.load_fact_sales
        @RowsInserted OUTPUT,
        @RowsRejected OUTPUT;



    INSERT INTO gold.Load_History_Details
    VALUES
    (
        @BatchID,
        'fact_sales',
        @RowsInserted,
        @RowsRejected,
        @TableStart,
        SYSDATETIME(),
        DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
        'SUCCESS',
        NULL
    );





    ---------------------------------------------------------
    -- FACT PAYMENTS
    ---------------------------------------------------------

    SET @TableStart = SYSDATETIME();

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;

    EXEC gold.load_fact_payments
        @RowsInserted OUTPUT,
        @RowsRejected OUTPUT;



    INSERT INTO gold.Load_History_Details
    VALUES
    (
        @BatchID,
        'fact_payments',
        @RowsInserted,
        @RowsRejected,
        @TableStart,
        SYSDATETIME(),
        DATEDIFF(SECOND,@TableStart,SYSDATETIME()),
        'SUCCESS',
        NULL
    );


    ---------------------------------------------------------
    -- COMMIT TRANSACTION
    ---------------------------------------------------------

    COMMIT TRANSACTION;



    ---------------------------------------------------------
    -- COMPLETE PIPELINE LOG
    ---------------------------------------------------------

    UPDATE gold.Load_History

    SET

        EndTime = SYSDATETIME(),

        DurationSeconds =
            DATEDIFF
            (
                SECOND,
                @StartTime,
                SYSDATETIME()
            ),

        Status='SUCCESS'


    WHERE BatchID=@BatchID;



    END TRY


    BEGIN CATCH

        -----------------------------------------------------
        -- ROLLBACK TRANSACTION IF FAILED
        -----------------------------------------------------

        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;


        -----------------------------------------------------
        -- UPDATE PIPELINE FAILURE LOG
        -----------------------------------------------------

        UPDATE gold.Load_History

        SET

            EndTime = SYSDATETIME(),

            DurationSeconds =
                DATEDIFF(
                    SECOND,
                    @StartTime,
                    SYSDATETIME()
                ),

            Status = 'FAILED',

            ErrorMessage = ERROR_MESSAGE()

        WHERE BatchID = @BatchID;



        -----------------------------------------------------
        -- INSERT FAILURE DETAIL LOG
        -----------------------------------------------------

        INSERT INTO gold.Load_History_Details
        (
            BatchID,
            TableName,
            Status,
            ErrorMessage
        )

        VALUES
        (
            @BatchID,
            'Gold Pipeline',
            'FAILED',
            ERROR_MESSAGE()
        );


        -----------------------------------------------------
        -- THROW ORIGINAL ERROR
        -----------------------------------------------------

        THROW;


    END CATCH;

END;

