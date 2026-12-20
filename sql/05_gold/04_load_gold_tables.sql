USE Olist_Datawarehouse;
GO

/*===========================================================
PROCEDURE : gold.load_dim_customers
LAYER     : Gold
AUTHOR    : Deng Akoon Majok

PURPOSE   : Loads Customer Dimension
SOURCE    : silver.olist_customers
TARGET    : gold.dim_customers

LOAD TYPE : Full Refresh
===========================================================*/

CREATE OR ALTER PROCEDURE gold.load_dim_customers
(
    @RowsInserted INT OUTPUT,
    @RowsRejected INT OUTPUT
)
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;

    DECLARE
        @TotalRows INT;

    BEGIN TRY
       
        BEGIN TRANSACTION;

        ----------------------------------------------------
        -- Full Refresh
        ----------------------------------------------------

       DELETE FROM gold.dim_customers;

        ----------------------------------------------------
        -- Load Dimension
        ----------------------------------------------------

        INSERT INTO gold.dim_customers
        (
            customer_id,
            customer_unique_id,
            customer_zip_code_prefix,
            customer_city,
            customer_state
        )

        SELECT

            customer_id,

            customer_unique_id,

            customer_zip_code_prefix,

            customer_city,

            customer_state

        FROM silver.olist_customers;

        ----------------------------------------------------
        -- ETL Statistics
        ----------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;

        SELECT
            @TotalRows = COUNT(*)
        FROM silver.olist_customers;

        SET @RowsRejected =
            @TotalRows - @RowsInserted;

        IF @@TRANCOUNT > 0
        BEGIN
            COMMIT TRANSACTION;
        END;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;
        SET @RowsInserted = 0;
        SET @RowsRejected = 0;

        THROW;

    END CATCH

END;
GO

USE Olist_Datawarehouse;
GO

/*===========================================================
PROCEDURE : gold.load_dim_products
LAYER     : Gold
AUTHOR    : Deng Akoon Majok

PURPOSE   : Loads Product Dimension from Silver layer
             and enriches products with English category
             translations.

SOURCE    : silver.olist_products
            silver.olist_product_category

TARGET    : gold.dim_products

LOAD TYPE : Full Refresh
===========================================================*/

CREATE OR ALTER PROCEDURE gold.load_dim_products
    @RowsInserted INT OUTPUT,
    @RowsRejected INT OUTPUT
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;

    DECLARE
        @TotalRows INT;

    BEGIN TRY
    
        BEGIN TRANSACTION;

        ----------------------------------------------------
        -- Full Refresh
        ----------------------------------------------------
        DELETE FROM gold.dim_products;

        ----------------------------------------------------
        -- Load Product Dimension
        ----------------------------------------------------
        INSERT INTO gold.dim_products
        (
            product_id,
            product_category_name,
            product_category_english,
            product_name_length,
            product_description_length,
            product_photos_qty,
            product_weight_g,
            product_length_cm,
            product_height_cm,
            product_width_cm
        )

        SELECT

            p.product_id,

            p.product_category_name,

            pc.product_category_name_english,

            p.product_name_length,

            p.product_description_length,

            p.product_photos_qty,

            p.product_weight_g,

            p.product_length_cm,

            p.product_height_cm,

            p.product_width_cm

        FROM silver.olist_products AS p

        LEFT JOIN silver.olist_product_category AS pc
            ON p.product_category_name = pc.product_category_name;

        ----------------------------------------------------
        -- Capture ETL Statistics
        ----------------------------------------------------
        SET @RowsInserted = @@ROWCOUNT;

        SELECT
            @TotalRows = COUNT(*)
        FROM silver.olist_products;

        SET @RowsRejected =
            @TotalRows - @RowsInserted;

        ----------------------------------------------------
        -- Commit Transaction
        ----------------------------------------------------
        IF @@TRANCOUNT > 0
        BEGIN
            COMMIT TRANSACTION;
        END;

    END TRY

    BEGIN CATCH

        ----------------------------------------------------
        -- Rollback Transaction
        ----------------------------------------------------
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        SET @RowsInserted = 0;
        SET @RowsRejected = 0;

        THROW;

    END CATCH;

END;
GO

USE Olist_Datawarehouse;
GO

/*===========================================================
PROCEDURE : gold.load_dim_sellers
LAYER     : Gold
AUTHOR    : Deng Akoon Majok

PURPOSE   : Loads Seller Dimension from Silver layer.

SOURCE    : silver.olist_sellers
TARGET    : gold.dim_sellers

LOAD TYPE : Full Refresh
===========================================================*/

CREATE OR ALTER PROCEDURE gold.load_dim_sellers
    @RowsInserted INT OUTPUT,
    @RowsRejected INT OUTPUT
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;

    DECLARE
        @TotalRows INT;

    BEGIN TRY

        BEGIN TRANSACTION;

        ----------------------------------------------------
        -- Full Refresh
        ----------------------------------------------------
         DELETE FROM gold.dim_sellers;

        ----------------------------------------------------
        -- Load Seller Dimension
        ----------------------------------------------------
        INSERT INTO gold.dim_sellers
        (
            seller_id,
            seller_city,
            seller_state
        )

        SELECT

            seller_id,

            seller_city,

            seller_state

        FROM silver.olist_sellers;

        ----------------------------------------------------
        -- Capture ETL Statistics
        ----------------------------------------------------
        SET @RowsInserted = @@ROWCOUNT;

        SELECT
            @TotalRows = COUNT(*)
        FROM silver.olist_sellers;

        SET @RowsRejected =
            @TotalRows - @RowsInserted;

        ----------------------------------------------------
        -- Commit Transaction
        ----------------------------------------------------
        IF @@TRANCOUNT > 0
        BEGIN
            COMMIT TRANSACTION;
        END;

    END TRY

    BEGIN CATCH

        ----------------------------------------------------
        -- Rollback Transaction
        ----------------------------------------------------
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        SET @RowsInserted = 0;
        SET @RowsRejected = 0;

        THROW;

    END CATCH;

END;
GO
USE Olist_Datawarehouse;
GO

/*===========================================================
PROCEDURE : gold.load_dim_date
LAYER     : Gold
AUTHOR    : Deng Akoon Majok

PURPOSE   : Generates and loads Date Dimension
             for analytical reporting.

SOURCE    : Generated Calendar

TARGET    : gold.dim_date

LOAD TYPE : Full Refresh
===========================================================*/

CREATE OR ALTER PROCEDURE gold.load_dim_date
(
    @RowsInserted INT OUTPUT,
    @RowsRejected INT OUTPUT
)
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    DECLARE
        @TotalRows INT;


    BEGIN TRY

        BEGIN TRANSACTION;


        ----------------------------------------------------
        -- Full Refresh
        ----------------------------------------------------
        DELETE FROM gold.dim_date;



        ----------------------------------------------------
        -- Generate Calendar
        ----------------------------------------------------

        ;WITH DateSequence AS
        (

            SELECT 
                CAST('2016-01-01' AS DATE) AS full_date


            UNION ALL


            SELECT
                DATEADD(DAY,1,full_date)

            FROM DateSequence

            WHERE full_date < '2020-12-31'

        )


        INSERT INTO gold.dim_date
        (
            date_key,

            full_date,

            day_number,

            day_name,

            day_of_week,

            week_of_year,

            month_number,

            month_name,

            quarter,

            year,

            is_weekend,

            month_start_date,

            month_end_date
        )


        SELECT


            CONVERT(INT,
                FORMAT(full_date,'yyyyMMdd')
            ) AS date_key,


            full_date,


            DAY(full_date) AS day_number,


            DATENAME(WEEKDAY,full_date)
                AS day_name,


            DATEPART(WEEKDAY,full_date)
                AS day_of_week,


            DATEPART(WEEK,full_date)
                AS week_of_year,


            MONTH(full_date)
                AS month_number,


            DATENAME(MONTH,full_date)
                AS month_name,


            DATEPART(QUARTER,full_date)
                AS quarter,


            YEAR(full_date)
                AS year,


            CASE
                WHEN DATEPART(WEEKDAY,full_date)
                     IN (1,7)
                THEN CAST(1 AS BIT)

                ELSE CAST(0 AS BIT)

            END AS is_weekend,


            DATEFROMPARTS
            (
                YEAR(full_date),
                MONTH(full_date),
                1
            )
            AS month_start_date,


            EOMONTH(full_date)
                AS month_end_date


        FROM DateSequence


        OPTION (MAXRECURSION 2000);



        ----------------------------------------------------
        -- Capture ETL Statistics
        ----------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;


        SELECT
            @TotalRows = COUNT(*)

        FROM gold.dim_date;


        SET @RowsRejected =
            @TotalRows - @RowsInserted;



        ----------------------------------------------------
        -- Commit Transaction
        ----------------------------------------------------

        IF @@TRANCOUNT > 0
        BEGIN
            COMMIT TRANSACTION;
        END;



    END TRY



    BEGIN CATCH


        ----------------------------------------------------
        -- Rollback Transaction
        ----------------------------------------------------

        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;



        SET @RowsInserted = 0;
        SET @RowsRejected = 0;


        THROW;


    END CATCH;


END;
GO
USE Olist_Datawarehouse;
GO

/*===========================================================
PROCEDURE : gold.load_fact_sales
LAYER     : Gold
AUTHOR    : Deng Akoon Majok

PURPOSE   : Loads Sales Fact Table
            Combines orders, order items, customers,
            products, sellers, reviews and date dimension.

SOURCE    : 
            silver.olist_order_items
            silver.olist_orders
            silver.olist_order_reviews

TARGET    : gold.fact_sales

LOAD TYPE : Full Refresh
===========================================================*/


CREATE OR ALTER PROCEDURE gold.load_fact_sales
(
    @RowsInserted INT OUTPUT,
    @RowsRejected INT OUTPUT
)
AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    DECLARE
        @TotalRows INT;



    BEGIN TRY


        BEGIN TRANSACTION;



        -----------------------------------------------------
        -- Full Refresh
        -----------------------------------------------------

         DELETE FROM gold.fact_sales;



        -----------------------------------------------------
        -- Load Fact Sales
        -----------------------------------------------------

        INSERT INTO gold.fact_sales
        (

            customer_key,
            product_key,
            seller_key,
            date_key,

            order_id,
            order_item_id,

            price,
            freight_value,

            review_score,

            delivery_days,

            delivery_delay_days,

            is_late,

            load_datetime

        )


        SELECT


            dc.customer_key,

            dp.product_key,

            ds.seller_key,

            dd.date_key,


            oi.order_id,

            oi.order_item_id,


            oi.price,

            oi.freight_value,


            r.review_score,



            -------------------------------------------------
            -- Delivery Duration
            -------------------------------------------------

            CASE
                WHEN o.order_delivered_customer_date IS NOT NULL
                THEN
                    DATEDIFF
                    (
                        DAY,
                        o.order_purchase_timestamp,
                        o.order_delivered_customer_date
                    )
                ELSE NULL
            END,



            -------------------------------------------------
            -- Delivery Delay
            -------------------------------------------------

            CASE
                WHEN 
                    o.order_delivered_customer_date IS NOT NULL
                    AND
                    o.order_estimated_delivery_date IS NOT NULL
                THEN

                    DATEDIFF
                    (
                        DAY,
                        o.order_estimated_delivery_date,
                        o.order_delivered_customer_date
                    )

                ELSE NULL

            END,



            -------------------------------------------------
            -- Late Delivery Flag
            -------------------------------------------------

            CASE
                WHEN 
                    o.order_delivered_customer_date >
                    o.order_estimated_delivery_date
                THEN CAST(1 AS BIT)

                ELSE CAST(0 AS BIT)

            END,


            SYSDATETIME()



        FROM silver.olist_order_items oi



        INNER JOIN silver.olist_orders o

            ON oi.order_id = o.order_id



        -----------------------------------------------------
        -- Customer Dimension
        -----------------------------------------------------

        INNER JOIN gold.dim_customers dc

            ON o.customer_id = dc.customer_id



        -----------------------------------------------------
        -- Product Dimension
        -----------------------------------------------------

        INNER JOIN gold.dim_products dp

            ON oi.product_id = dp.product_id



        -----------------------------------------------------
        -- Seller Dimension
        -----------------------------------------------------

        INNER JOIN gold.dim_sellers ds

            ON oi.seller_id = ds.seller_id



        -----------------------------------------------------
        -- Date Dimension
        -----------------------------------------------------

        INNER JOIN gold.dim_date dd

            ON CAST(o.order_purchase_timestamp AS DATE)
            =
            dd.full_date



        -----------------------------------------------------
        -- Reviews
        -----------------------------------------------------

       LEFT JOIN
        (
            SELECT
                order_id,
                review_score
            FROM
            (
                SELECT
                    order_id,
                    review_score,
                    ROW_NUMBER() OVER
                    (
                        PARTITION BY order_id
                        ORDER BY load_datetime DESC
                    ) rn
                FROM silver.olist_order_reviews
            ) x
            WHERE rn = 1
        ) r

        ON oi.order_id = r.order_id



        -----------------------------------------------------
        -- ETL Statistics
        -----------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;



        SELECT 
            @TotalRows = COUNT(*)

        FROM silver.olist_order_items;



        SET @RowsRejected =
        CASE
            WHEN @TotalRows > @RowsInserted
            THEN @TotalRows - @RowsInserted
            ELSE 0
        END;



        COMMIT TRANSACTION;



    END TRY



    BEGIN CATCH



        IF @@TRANCOUNT > 0

            ROLLBACK TRANSACTION;



        SET @RowsInserted = 0;

        SET @RowsRejected = 0;



        THROW;



    END CATCH


END;
GO
USE Olist_Datawarehouse;
GO

/*===========================================================
PROCEDURE : gold.load_fact_payments
LAYER     : Gold
AUTHOR    : Deng Akoon Majok

PURPOSE   : Loads Payment Fact Table
            Combines payments with customer and date dimensions.

SOURCE    :
            silver.olist_order_payments
            silver.olist_orders

TARGET    :
            gold.fact_payments

LOAD TYPE :
            Full Refresh
===========================================================*/


CREATE OR ALTER PROCEDURE gold.load_fact_payments
(
    @RowsInserted INT OUTPUT,
    @RowsRejected INT OUTPUT
)

AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    DECLARE
        @TotalRows INT;



    BEGIN TRY


        BEGIN TRANSACTION;



        -----------------------------------------------------
        -- Full Refresh
        -----------------------------------------------------

         DELETE FROM gold.fact_payments;



        -----------------------------------------------------
        -- Load Fact Payments
        -----------------------------------------------------

        INSERT INTO gold.fact_payments
        (

            customer_key,

            date_key,

            order_id,

            payment_sequential,

            payment_type,

            payment_installments,

            payment_value,

            load_datetime

        )

        SELECT


            dc.customer_key,


            dd.date_key,


            p.order_id,


            p.payment_sequential,


            p.payment_type,


            p.payment_installments,


            p.payment_value,


            SYSDATETIME()



        FROM silver.olist_order_payments p



        -----------------------------------------------------
        -- Orders for Customer and Date
        -----------------------------------------------------

        INNER JOIN silver.olist_orders o

            ON p.order_id = o.order_id



        -----------------------------------------------------
        -- Customer Dimension Lookup
        -----------------------------------------------------

        INNER JOIN gold.dim_customers dc

            ON o.customer_id = dc.customer_id



        -----------------------------------------------------
        -- Date Dimension Lookup
        -----------------------------------------------------

        INNER JOIN gold.dim_date dd

            ON CAST(o.order_purchase_timestamp AS DATE)
            =
            dd.full_date;



        -----------------------------------------------------
        -- ETL Statistics
        -----------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;



        SELECT
            @TotalRows = COUNT(*)

        FROM silver.olist_order_payments;



        SET @RowsRejected =
            @TotalRows - @RowsInserted;



        COMMIT TRANSACTION;



    END TRY



    BEGIN CATCH


        IF @@TRANCOUNT > 0

            ROLLBACK TRANSACTION;



        SET @RowsInserted = 0;

        SET @RowsRejected = 0;



        THROW;


    END CATCH


END;
GO

