USE Olist_Datawarehouse;
GO
------1 CUSTOMERS
/*===========================================================
PROCEDURE : silver.load_silver_customers
LAYER     : Silver
AUTHOR    : Deng Akoon Majok
PURPOSE   : Cleans, validates and loads customer records
             from Bronze into Silver.

SOURCE    : bronze.olist_customers
TARGET    : silver.olist_customers
LOAD TYPE : Full Refresh
===========================================================*/

CREATE OR ALTER PROCEDURE silver.load_silver_customers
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
        
        ---------------------------------------------------
        -- Full Refresh
        ---------------------------------------------------
        TRUNCATE TABLE silver.olist_customers;

        ;WITH CleanData AS
        (
            SELECT

                LOWER(LTRIM(RTRIM(REPLACE(customer_id, '"', '')))) AS customer_id,

                LOWER(LTRIM(RTRIM(REPLACE(customer_unique_id, '"', '')))) AS customer_unique_id,

                RIGHT('00000' +
                    LTRIM(RTRIM(REPLACE(customer_zip_code_prefix, '"', ''))),5)
                    AS customer_zip_code_prefix,

                LOWER(LTRIM(RTRIM(REPLACE(customer_city, '"', ''))))
                    AS customer_city,

                UPPER(LEFT(LTRIM(RTRIM(REPLACE(customer_state, '"', ''))),2))
                    AS customer_state,

                load_datetime,

                source_system,

                batch_id

            FROM bronze.olist_customers
            WHERE NULLIF(
                    REPLACE(LTRIM(RTRIM(customer_id)), '"', ''),
                    ''
                  ) IS NOT NULL
        ),

        ValidatedData AS  

        (

            SELECT
                customer_id,
                customer_unique_id,
                customer_zip_code_prefix,
                customer_city,
                customer_state,
                load_datetime,
                source_system,
                batch_id
            FROM CleanData

          WHERE NULLIF(customer_unique_id, '') IS NOT NULL
          AND LEN(customer_id) = 32
          AND LEN(customer_unique_id) = 32
        ),

        DeduplicatedData AS
        (

            SELECT
                customer_id,
                customer_unique_id,
                customer_zip_code_prefix,
                customer_city,
                customer_state,
                load_datetime,
                source_system,
                batch_id,
                ROW_NUMBER() OVER
           (
                    PARTITION BY customer_id
                    ORDER BY load_datetime DESC,
                             batch_id DESC
           ) AS rn
    FROM  ValidatedData 

      )

        INSERT INTO silver.olist_customers
        (

            customer_id,

            customer_unique_id,

            customer_zip_code_prefix,

            customer_city,

            customer_state,

            load_datetime,

            source_system,

            batch_id

        )

        SELECT

            customer_id,

            customer_unique_id,

            customer_zip_code_prefix,

            customer_city,

            customer_state,

            load_datetime,

            source_system,

            batch_id

        FROM  DeduplicatedData 

        WHERE rn = 1;

        ---------------------------------------------------
        -- Capture ETL Statistics
        ---------------------------------------------------
        SET @RowsInserted = @@ROWCOUNT;

        SELECT
            @TotalRows = COUNT(*)
        FROM bronze.olist_customers;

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
----- 2 geolocation

/*===========================================================
PROCEDURE : silver.load_silver_geolocation
LAYER     : Silver
AUTHOR    : Deng Akoon Majok
PURPOSE   : Cleans, validates and loads geolocation data
             from Bronze into Silver.

SOURCE    : bronze.olist_geolocation
TARGET    : silver.olist_geolocation
LOAD TYPE : Full Refresh
===========================================================*/

CREATE OR ALTER PROCEDURE silver.load_silver_geolocation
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

        --------------------------------------------------
        -- Full Refresh
        --------------------------------------------------
        TRUNCATE TABLE silver.olist_geolocation;

        ;WITH CleanData AS
        (
                  SELECT

                   RIGHT(
                    '00000' +
                    LTRIM(RTRIM(REPLACE(geolocation_zip_code_prefix, '"', ''))),
                    5
                ) AS geolocation_zip_code_prefix,

                TRY_CAST(geolocation_lat AS DECIMAL(9,6))
                    AS geolocation_lat,

                TRY_CAST(geolocation_lng AS DECIMAL(9,6))
                    AS geolocation_lng,

                LOWER
                (
                    LTRIM(RTRIM
                    (
                        REPLACE
                        (
                            REPLACE
                            (
                                REPLACE(geolocation_city,'"',''),
                                '┬║','o'
                            ),
                            '├ú','a'
                        )
                    ))
             )AS geolocation_city,

                UPPER
                (
                    LEFT
                    (
                        REPLACE(LTRIM(RTRIM(geolocation_state)),'"',''),
                        2
                    )
                ) AS geolocation_state,
                load_datetime,
                source_system,
                batch_id
            FROM bronze.olist_geolocation
        ),

        ValidatedData AS
        (
            SELECT
                geolocation_zip_code_prefix,
                geolocation_lat,
                geolocation_lng,
                geolocation_city,
                geolocation_state,
                load_datetime,
                source_system,
                batch_id
            FROM CleanData
            WHERE geolocation_zip_code_prefix IS NOT NULL
              AND LEN(geolocation_zip_code_prefix) = 5
              AND geolocation_lat IS NOT NULL
              AND geolocation_lng IS NOT NULL
              AND geolocation_lat BETWEEN -90 AND 90
              AND geolocation_lng BETWEEN -180 AND 180
        ),
        DeduplicatedData AS
        (
            SELECT 
                    geolocation_zip_code_prefix,
                    geolocation_lat,
                    geolocation_lng,
                    geolocation_city,
                    geolocation_state,
                    load_datetime,
                    source_system,
                    batch_id,


                   ROW_NUMBER() OVER
                (
                    PARTITION BY
                        geolocation_zip_code_prefix,
                        geolocation_lat,
                        geolocation_lng

                    ORDER BY load_datetime DESC,
                    batch_id DESC
                ) AS rn

            FROM ValidatedData
        )

        INSERT INTO silver.olist_geolocation
        (
            geolocation_zip_code_prefix,
            geolocation_lat,
            geolocation_lng,
            geolocation_city,
            geolocation_state,
            load_datetime,
            source_system,
            batch_id
        )

        SELECT

            geolocation_zip_code_prefix,
            geolocation_lat,
            geolocation_lng,
            geolocation_city,
            geolocation_state,
            load_datetime,
            source_system,
            batch_id

        FROM DeduplicatedData

        WHERE rn = 1;

        SET @RowsInserted=@@ROWCOUNT;

        SELECT
            @TotalRows = COUNT(*)
        FROM bronze.olist_geolocation;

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
--- 3 order_items

/*===========================================================
PROCEDURE : silver.load_silver_order_items
LAYER     : Silver
AUTHOR    : Deng Akoon Majok
PURPOSE   : Cleans, validates and loads order item records
             from Bronze into Silver.

SOURCE    : bronze.olist_order_items
TARGET    : silver.olist_order_items
LOAD TYPE : Full Refresh
===========================================================*/

CREATE OR ALTER PROCEDURE silver.load_silver_order_items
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

        ---------------------------------------------------
        -- Full Refresh
        ---------------------------------------------------
        TRUNCATE TABLE silver.olist_order_items;

        ;WITH CleanData AS
        (
            SELECT

                LOWER(LTRIM(RTRIM(REPLACE(order_id, '"', '')))) AS order_id,

                TRY_CONVERT(INT,order_item_id) AS order_item_id,

                LOWER(LTRIM(RTRIM(REPLACE(product_id, '"', '')))) AS product_id,

                LOWER(LTRIM(RTRIM(REPLACE(seller_id, '"', '')))) AS seller_id,

                TRY_CONVERT(DATETIME2(0),shipping_limit_date) AS shipping_limit_date,

                TRY_CONVERT(DECIMAL(10,2),price) AS price,

                TRY_CONVERT(DECIMAL(10,2),freight_value) AS freight_value,

                load_datetime,

                source_system,

                batch_id

            FROM bronze.olist_order_items
            WHERE TRY_CONVERT(INT, order_item_id) IS NOT NULL
              AND TRY_CONVERT(DECIMAL(10,2), price) IS NOT NULL
              AND TRY_CONVERT(DECIMAL(10,2), freight_value) IS NOT NULL
        ),

        ValidatedData AS
        (
            SELECT
                order_id,
                order_item_id,
                product_id,
                seller_id,
                shipping_limit_date,
                price,
                freight_value,
                load_datetime,
                source_system,
                batch_id
            FROM CleanData

            WHERE NULLIF(order_id,'') IS NOT NULL
              AND NULLIF(product_id,'') IS NOT NULL
              AND NULLIF(seller_id,'') IS NOT NULL
              AND LEN(order_id)=32
              AND LEN(product_id)=32
              AND LEN(seller_id)=32
              AND order_item_id IS NOT NULL
        ),

        DeduplicatedData AS
        (
            SELECT
                order_id,
                order_item_id,
                product_id,
                seller_id,
                shipping_limit_date,
                price,
                freight_value,
                load_datetime,
                source_system,
                batch_id,
                
                ROW_NUMBER() OVER
                (
                    PARTITION BY
                        order_id,
                        order_item_id

                    ORDER BY
                        load_datetime DESC,
                        batch_id DESC
                ) AS rn

            FROM ValidatedData
        )

        INSERT INTO silver.olist_order_items
        (
            order_id,
            order_item_id,
            duplicate_item_flag,
            product_id,
            seller_id,
            shipping_limit_date,
            price,
            freight_value,
            freight_exceeds_price_flag,
            load_datetime,
            source_system,
            batch_id
        )

        SELECT

            order_id,

            order_item_id,

            CAST(0 AS BIT),

            product_id,

            seller_id,

            shipping_limit_date,

            price,

            freight_value,

           CASE
                WHEN price IS NOT NULL
                 AND freight_value IS NOT NULL
                 AND freight_value > price
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,
            load_datetime,

            source_system,

            batch_id

        FROM DeduplicatedData

        WHERE rn = 1;

        SET @RowsInserted=@@ROWCOUNT;

        SELECT
            @TotalRows = COUNT(*)
        FROM bronze.olist_order_items;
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
--- 4 
/*===========================================================
PROCEDURE : silver.load_silver_orders
LAYER     : Silver
AUTHOR    : Deng Akoon Majok
PURPOSE   : Cleans, validates and loads order records
             from Bronze into Silver.

SOURCE    : bronze.olist_orders
TARGET    : silver.olist_orders
LOAD TYPE : Full Refresh
===========================================================*/

CREATE OR ALTER PROCEDURE silver.load_silver_orders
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

        ------------------------------------------------------
        -- Full Refresh
        ------------------------------------------------------
        TRUNCATE TABLE silver.olist_orders;

        ;WITH CleanData AS
        (
            SELECT

                LOWER(LTRIM(RTRIM(REPLACE(order_id, '"', '')))) AS order_id,

                LOWER(LTRIM(RTRIM(REPLACE(customer_id, '"', '')))) AS customer_id,

               LOWER(
                        LTRIM(
                            RTRIM(
                                REPLACE(order_status,'"','')
                            )
                        )
                    ) AS order_status,

                TRY_CONVERT(datetime2(0),order_purchase_timestamp) AS order_purchase_timestamp,

                TRY_CONVERT(datetime2(0),order_approved_at) AS order_approved_at,

                TRY_CONVERT(datetime2(0),order_delivered_carrier_date)  AS order_delivered_carrier_date,  

                TRY_CONVERT(datetime2(0),order_delivered_customer_date) AS order_delivered_customer_date,

                TRY_CONVERT(datetime2(0),order_estimated_delivery_date) AS order_estimated_delivery_date,

                load_datetime,
                source_system,
                batch_id

            FROM bronze.olist_orders
        ),

        ValidatedData AS
        (
            SELECT
                order_id,
                customer_id,
                order_status,
                order_purchase_timestamp,
                order_approved_at,
                order_delivered_carrier_date,
                order_delivered_customer_date,
                order_estimated_delivery_date,
                load_datetime,
                source_system,
                batch_id
            FROM CleanData
            WHERE NULLIF(order_id,'') IS NOT NULL
              AND NULLIF(customer_id,'') IS NOT NULL
              AND LEN(order_id)=32
              AND LEN(customer_id)=32
              AND order_status IN
                    (
                        'approved',
                        'canceled',
                        'created',
                        'delivered',
                        'invoiced',
                        'processing',
                        'shipped',
                        'unavailable'
                    )
       ),

        DeduplicatedData AS
        (
            SELECT
                order_id,
                customer_id,
                order_status,
                order_purchase_timestamp,
                order_approved_at,
                order_delivered_carrier_date,
                order_delivered_customer_date,
                order_estimated_delivery_date,
                load_datetime,
                source_system,
                batch_id,
                ROW_NUMBER() OVER
                (
                    PARTITION BY order_id
                    ORDER BY 
                     load_datetime DESC,
                     batch_id DESC
                ) AS rn

            FROM ValidatedData
        )

        INSERT INTO silver.olist_orders
        (

            order_id,
            customer_id,
            order_status,

            order_purchase_timestamp,
            order_approved_at,
            order_delivered_carrier_date,
            order_delivered_customer_date,
            order_estimated_delivery_date,

            approved_missing_flag,
            carrier_missing_flag,
            delivered_missing_flag,

            purchase_vs_carrier_anomaly,
            approved_vs_carrier_anomaly,
            approved_vs_delivered_anomaly,
            approved_vs_estimated_date,
            carrier_vs_approved,
            carrier_vs_purchase,
            carrier_vs_delivered,
            delivered_vs_carrier,
            delivered_vs_purchase,
            delivered_vs_approved,

            load_datetime,
            source_system,
            batch_id

        )

        SELECT

            order_id,
            customer_id,
            order_status,

            order_purchase_timestamp,
            order_approved_at,
            order_delivered_carrier_date,
            order_delivered_customer_date,
            order_estimated_delivery_date,

            CASE
                WHEN order_approved_at IS NULL
                    THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_carrier_date IS NULL
                    THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE 
               WHEN order_delivered_customer_date IS NULL 
               THEN CAST(1 AS BIT)
               ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_carrier_date IS NOT NULL
                 AND order_purchase_timestamp IS NOT NULL
                 AND order_delivered_carrier_date < order_purchase_timestamp
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

             CASE
                WHEN order_delivered_carrier_date IS NOT NULL
                 AND order_approved_at IS NOT NULL
                 AND order_delivered_carrier_date < order_approved_at
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_customer_date IS NOT NULL
                AND order_approved_at IS NOT NULL
                AND order_delivered_customer_date < order_approved_at
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_approved_at IS NOT NULL
                AND order_estimated_delivery_date IS NOT NULL
                AND order_approved_at > order_estimated_delivery_date
               THEN CAST(1 AS BIT)
               ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_carrier_date IS NOT NULL
                AND order_approved_at IS NOT NULL
                AND order_delivered_carrier_date < order_approved_at
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_carrier_date IS NOT NULL
                AND order_purchase_timestamp IS NOT NULL
                AND order_delivered_carrier_date < order_purchase_timestamp
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_carrier_date IS NOT NULL
                AND order_delivered_customer_date IS NOT NULL
                AND order_delivered_carrier_date > order_delivered_customer_date
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_customer_date IS NOT NULL
                AND order_delivered_carrier_date IS NOT NULL
                AND order_delivered_customer_date < order_delivered_carrier_date
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_customer_date IS NOT NULL
                AND order_purchase_timestamp IS NOT NULL
                AND order_delivered_customer_date < order_purchase_timestamp
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            CASE
                WHEN order_delivered_customer_date IS NOT NULL
                AND order_approved_at IS NOT NULL
                AND order_delivered_customer_date < order_approved_at
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,

            load_datetime,
            source_system,
            batch_id

        FROM DeduplicatedData
        WHERE rn=1;

        SET @RowsInserted=@@ROWCOUNT;

       SELECT
            @TotalRows = COUNT(*)
        FROM bronze.olist_orders;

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


/*===========================================================
PROCEDURE : silver.load_silver_products
LAYER     : Silver
AUTHOR    : Deng Akoon Majok

PURPOSE   : Cleans, validates, standardizes and loads product
            records from Bronze into Silver.

SOURCE    : bronze.olist_products
TARGET    : silver.olist_products

LOAD TYPE : Full Refresh
===========================================================*/


CREATE OR ALTER PROCEDURE silver.load_silver_products

@RowsInserted INT OUTPUT,
@RowsRejected INT OUTPUT

AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    ----------------------------------------------------------
    -- Initialize Output Parameters
    ----------------------------------------------------------

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    DECLARE 
        @TotalRows INT;



    BEGIN TRY


        BEGIN TRANSACTION;



        ------------------------------------------------------
        -- Full Refresh
        ------------------------------------------------------

        TRUNCATE TABLE silver.olist_products;



        ;WITH CleanData AS
        (

            SELECT

                LOWER(
                    LTRIM(
                        RTRIM(
                            REPLACE(product_id,'"','')
                        )
                    )
                ) AS product_id,


                NULLIF(
                    LOWER(
                        LTRIM(
                            RTRIM(
                                REPLACE(product_category_name,'"','')
                            )
                        )
                    ),
                    ''
                ) AS product_category_name,


                TRY_CONVERT(INT,product_name_lenght)
                    AS product_name_length,


                TRY_CONVERT(INT,product_description_lenght)
                    AS product_description_length,


                TRY_CONVERT(INT,product_photos_qty)
                    AS product_photos_qty,


                TRY_CONVERT(INT,product_weight_g)
                    AS product_weight_g,


                TRY_CONVERT(INT,product_length_cm)
                    AS product_length_cm,


                TRY_CONVERT(INT,product_height_cm)
                    AS product_height_cm,


                TRY_CONVERT(INT,product_width_cm)
                    AS product_width_cm,


                load_datetime,

                source_system,

                batch_id


            FROM bronze.olist_products

        ),



        ValidatedData AS
        (

            SELECT

                product_id,

                product_category_name,

                product_name_length,

                product_description_length,

                product_photos_qty,

                product_weight_g,

                product_length_cm,

                product_height_cm,

                product_width_cm,

                load_datetime,

                source_system,

                batch_id


            FROM CleanData


            WHERE NULLIF(product_id,'') IS NOT NULL

              AND LEN(product_id)=32

        ),



        DeduplicatedData AS
        (

            SELECT

                product_id,

                product_category_name,

                product_name_length,

                product_description_length,

                product_photos_qty,

                product_weight_g,

                product_length_cm,

                product_height_cm,

                product_width_cm,

                load_datetime,

                source_system,

                batch_id,


                ROW_NUMBER() OVER
                (

                    PARTITION BY product_id

                    ORDER BY 
                        load_datetime DESC,
                        batch_id DESC

                ) AS rn


            FROM ValidatedData

        )



        ------------------------------------------------------
        -- Load Silver Table
        ------------------------------------------------------

        INSERT INTO silver.olist_products
        (

            product_id,

            product_category_name,


            product_category_missing_flag,

            name_length_missing_flag,

            description_length_missing_flag,

            photos_missing_flag,

            weight_missing_flag,

            length_missing_flag,

            height_missing_flag,

            width_missing_flag,


            product_name_length,

            product_description_length,

            product_photos_qty,

            product_weight_g,

            product_length_cm,

            product_height_cm,

            product_width_cm,


            length_zero_flag,

            height_zero_flag,

            width_zero_flag,

            photos_zero_flag,

            weight_zero_flag,

            name_length_zero_flag,

            description_length_zero_flag,


            load_datetime,

            source_system,

            batch_id

        )



        SELECT


            product_id,

            product_category_name,



            CASE
                WHEN product_category_name IS NULL
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_name_length IS NULL
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_description_length IS NULL
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_photos_qty IS NULL
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_weight_g IS NULL
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_length_cm IS NULL
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_height_cm IS NULL
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_width_cm IS NULL
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,



            product_name_length,

            product_description_length,

            product_photos_qty,

            product_weight_g,

            product_length_cm,

            product_height_cm,

            product_width_cm,



            CASE
                WHEN product_length_cm = 0
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_height_cm = 0
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_width_cm = 0
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_photos_qty = 0
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_weight_g = 0
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_name_length = 0
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            CASE
                WHEN product_description_length = 0
                THEN CAST(1 AS BIT)
                ELSE CAST(0 AS BIT)
            END,


            load_datetime,

            source_system,

            batch_id



        FROM DeduplicatedData

        WHERE rn = 1;



        ------------------------------------------------------
        -- Capture Load Statistics
        ------------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;



        SELECT 
            @TotalRows = COUNT(*)
        FROM bronze.olist_products;



        SET @RowsRejected =
            @TotalRows - @RowsInserted;



        ------------------------------------------------------
        -- Commit Transaction
        ------------------------------------------------------

        IF @@TRANCOUNT > 0

        BEGIN

            COMMIT TRANSACTION;

        END;



    END TRY



    BEGIN CATCH


        ------------------------------------------------------
        -- Rollback Transaction
        ------------------------------------------------------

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

/*===========================================================
PROCEDURE : silver.load_silver_sellers
LAYER     : Silver
AUTHOR    : Deng Akoon Majok

PURPOSE   : Cleans, validates, standardizes and loads seller
            records from Bronze into Silver.

SOURCE    : bronze.olist_sellers
TARGET    : silver.olist_sellers

LOAD TYPE : Full Refresh
===========================================================*/


CREATE OR ALTER PROCEDURE silver.load_silver_sellers

@RowsInserted INT OUTPUT,
@RowsRejected INT OUTPUT

AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    ----------------------------------------------------------
    -- Initialize Output Parameters
    ----------------------------------------------------------

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    DECLARE
        @TotalRows INT;



    BEGIN TRY


        BEGIN TRANSACTION;



        ------------------------------------------------------
        -- Full Refresh
        ------------------------------------------------------

        TRUNCATE TABLE silver.olist_sellers;



        ;WITH CleanData AS
        (

            SELECT


                LOWER(
                    LTRIM(
                        RTRIM(
                            REPLACE(seller_id,'"','')
                        )
                    )
                ) AS seller_id,



                RIGHT
                (
                    '00000' +
                    LTRIM(
                        RTRIM(
                            REPLACE(seller_zip_code_prefix,'"','')
                        )
                    ),
                    5
                ) AS seller_zip_code_prefix,



                NULLIF
                (
                    LOWER(
                        LTRIM(
                            RTRIM(
                                REPLACE(seller_city,'"','')
                            )
                        )
                    ),
                    ''
                ) AS seller_city,



                UPPER
                (
                    LEFT
                    (
                        LTRIM(
                            RTRIM(
                                REPLACE(seller_state,'"','')
                            )
                        ),
                        2
                    )
                ) AS seller_state,



                load_datetime,

                source_system,

                batch_id



            FROM bronze.olist_sellers

        ),



        ValidatedData AS
        (

            SELECT

                seller_id,

                seller_zip_code_prefix,

                seller_city,

                seller_state,

                load_datetime,

                source_system,

                batch_id


            FROM CleanData


            WHERE NULLIF(seller_id,'') IS NOT NULL

              AND LEN(seller_id)=32

              AND seller_state IS NOT NULL

        ),



        DeduplicatedData AS
        (

            SELECT


                seller_id,

                seller_zip_code_prefix,

                seller_city,

                seller_state,

                load_datetime,

                source_system,

                batch_id,


                ROW_NUMBER() OVER
                (

                    PARTITION BY seller_id

                    ORDER BY

                        load_datetime DESC,

                        batch_id DESC

                ) AS rn


            FROM ValidatedData

        )



        ------------------------------------------------------
        -- Insert Into Silver
        ------------------------------------------------------

        INSERT INTO silver.olist_sellers
        (

            seller_id,

            seller_zip_code_prefix,

            seller_city,

            seller_state,

            load_datetime,

            source_system,

            batch_id

        )


        SELECT


            seller_id,

            seller_zip_code_prefix,

            seller_city,

            seller_state,

            load_datetime,

            source_system,

            batch_id


        FROM DeduplicatedData

        WHERE rn = 1;



        ------------------------------------------------------
        -- Capture Load Statistics
        ------------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;



        SELECT

            @TotalRows = COUNT(*)

        FROM bronze.olist_sellers;



        SET @RowsRejected =
            @TotalRows - @RowsInserted;



        ------------------------------------------------------
        -- Commit Transaction
        ------------------------------------------------------

        IF @@TRANCOUNT > 0

        BEGIN

            COMMIT TRANSACTION;

        END;



    END TRY



    BEGIN CATCH


        ------------------------------------------------------
        -- Rollback Transaction
        ------------------------------------------------------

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

/*===========================================================
PROCEDURE : silver.load_silver_payments
LAYER     : Silver
AUTHOR    : Deng Akoon Majok

PURPOSE   : Cleans, validates, standardizes and loads order
            payment records from Bronze into Silver.

SOURCE    : bronze.olist_order_payments
TARGET    : silver.olist_order_payments

LOAD TYPE : Full Refresh
===========================================================*/


CREATE OR ALTER PROCEDURE silver.load_silver_payments

@RowsInserted INT OUTPUT,
@RowsRejected INT OUTPUT

AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    ----------------------------------------------------------
    -- Initialize Output Parameters
    ----------------------------------------------------------

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    DECLARE
        @TotalRows INT;



    BEGIN TRY


        BEGIN TRANSACTION;



        ------------------------------------------------------
        -- Full Refresh
        ------------------------------------------------------

        TRUNCATE TABLE silver.olist_order_payments;



        ;WITH CleanData AS
        (

            SELECT


                LOWER
                (
                    LTRIM
                    (
                        RTRIM
                        (
                            REPLACE(order_id,'"','')
                        )
                    )
                ) AS order_id,



                TRY_CONVERT(INT,payment_sequential)
                    AS payment_sequential,



                NULLIF
                (
                    LOWER
                    (
                        LTRIM
                        (
                            RTRIM
                            (
                                REPLACE(payment_type,'"','')
                            )
                        )
                    ),
                    ''
                ) AS payment_type,



                TRY_CONVERT(INT,payment_installments)
                    AS payment_installments,



                TRY_CONVERT(DECIMAL(10,2),payment_value)
                    AS payment_value,



                load_datetime,

                source_system,

                batch_id



            FROM bronze.olist_order_payments

        ),



        ValidatedData AS
        (

            SELECT


                order_id,

                payment_sequential,

                payment_type,

                payment_installments,

                payment_value,

                load_datetime,

                source_system,

                batch_id



            FROM CleanData



            WHERE NULLIF(order_id,'') IS NOT NULL

              AND LEN(order_id)=32

              AND payment_sequential IS NOT NULL

              AND payment_value >= 0

        ),



        DeduplicatedData AS
        (

            SELECT


                order_id,

                payment_sequential,

                payment_type,

                payment_installments,

                payment_value,

                load_datetime,

                source_system,

                batch_id,



                ROW_NUMBER() OVER
                (

                    PARTITION BY
                        order_id,
                        payment_sequential


                    ORDER BY

                        load_datetime DESC,

                        batch_id DESC


                ) AS rn



            FROM ValidatedData

        )



        ------------------------------------------------------
        -- Insert Into Silver
        ------------------------------------------------------

        INSERT INTO silver.olist_order_payments
        (

            order_id,

            payment_sequential,

            payment_type,

            payment_installments,

            payment_value,


            duplicate_sequential_flag,

            type_not_defined_flag,

            installments_zero_flag,

            value_zero_flag,


            load_datetime,

            source_system,

            batch_id

        )


        SELECT


            order_id,

            payment_sequential,

            payment_type,

            payment_installments,

            payment_value,



            CASE
                WHEN COUNT(*) OVER
                (
                    PARTITION BY 
                    order_id,
                    payment_sequential
                ) > 1
                THEN CAST(1 AS BIT)

                ELSE CAST(0 AS BIT)

            END,



            CASE
                WHEN payment_type IS NULL
                  OR payment_type = 'not_defined'
                THEN CAST(1 AS BIT)

                ELSE CAST(0 AS BIT)

            END,



            CASE
                WHEN payment_installments = 0
                THEN CAST(1 AS BIT)

                ELSE CAST(0 AS BIT)

            END,



            CASE
                WHEN payment_value = 0
                THEN CAST(1 AS BIT)

                ELSE CAST(0 AS BIT)

            END,



            load_datetime,

            source_system,

            batch_id



        FROM DeduplicatedData


        WHERE rn = 1;



        ------------------------------------------------------
        -- Capture Load Statistics
        ------------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;



        SELECT
            @TotalRows = COUNT(*)

        FROM bronze.olist_order_payments;



        SET @RowsRejected =
            @TotalRows - @RowsInserted;



        ------------------------------------------------------
        -- Commit Transaction
        ------------------------------------------------------

        IF @@TRANCOUNT > 0

        BEGIN

            COMMIT TRANSACTION;

        END;



    END TRY



    BEGIN CATCH


        ------------------------------------------------------
        -- Rollback Transaction
        ------------------------------------------------------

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

/*===========================================================
PROCEDURE : silver.load_silver_product_category
LAYER     : Silver
AUTHOR    : Deng Akoon Majok

PURPOSE   : Cleans, validates, standardizes and loads product
            category translation data from Bronze into Silver.

SOURCE    : bronze.olist_product_category
TARGET    : silver.olist_product_category

LOAD TYPE : Full Refresh
===========================================================*/


CREATE OR ALTER PROCEDURE silver.load_silver_product_category

@RowsInserted INT OUTPUT,
@RowsRejected INT OUTPUT

AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    ----------------------------------------------------------
    -- Initialize Output Parameters
    ----------------------------------------------------------

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    DECLARE
        @TotalRows INT;



    BEGIN TRY


        BEGIN TRANSACTION;



        ------------------------------------------------------
        -- Full Refresh
        ------------------------------------------------------

        TRUNCATE TABLE silver.olist_product_category;



        ;WITH CleanData AS
        (

            SELECT


                NULLIF
                (
                    LOWER
                    (
                        LTRIM
                        (
                            RTRIM
                            (
                                REPLACE(product_category_name,'"','')
                            )
                        )
                    ),
                    ''
                ) AS product_category_name,



                NULLIF
                (
                    LOWER
                    (
                        LTRIM
                        (
                            RTRIM
                            (
                                REPLACE(product_category_name_english,'"','')
                            )
                        )
                    ),
                    ''
                ) AS product_category_name_english,



                load_datetime,

                source_system,

                batch_id



            FROM bronze.olist_product_category

        ),



        ValidatedData AS
        (

            SELECT


                product_category_name,

                product_category_name_english,

                load_datetime,

                source_system,

                batch_id



            FROM CleanData



            WHERE NULLIF(product_category_name,'') IS NOT NULL

        ),



        DeduplicatedData AS
        (

            SELECT


                product_category_name,

                product_category_name_english,

                load_datetime,

                source_system,

                batch_id,



                ROW_NUMBER() OVER
                (

                    PARTITION BY product_category_name

                    ORDER BY

                        load_datetime DESC,

                        batch_id DESC


                ) AS rn



            FROM ValidatedData

        )



        ------------------------------------------------------
        -- Insert Into Silver
        ------------------------------------------------------

        INSERT INTO silver.olist_product_category
        (

            product_category_name,

            product_category_name_english,

            load_datetime,

            source_system,

            batch_id

        )



        SELECT


            product_category_name,

            product_category_name_english,

            load_datetime,

            source_system,

            batch_id



        FROM DeduplicatedData


        WHERE rn = 1;



        ------------------------------------------------------
        -- Capture Load Statistics
        ------------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;



        SELECT

            @TotalRows = COUNT(*)

        FROM bronze.olist_product_category;



        SET @RowsRejected =
            @TotalRows - @RowsInserted;



        ------------------------------------------------------
        -- Commit Transaction
        ------------------------------------------------------

        IF @@TRANCOUNT > 0

        BEGIN

            COMMIT TRANSACTION;

        END;



    END TRY



    BEGIN CATCH


        ------------------------------------------------------
        -- Rollback Transaction
        ------------------------------------------------------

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

/*===========================================================
PROCEDURE : silver.load_silver_reviews
LAYER     : Silver
AUTHOR    : Deng Akoon Majok

PURPOSE   : Cleans, validates, standardizes and loads customer
            review records from Bronze into Silver.

SOURCE    : bronze.olist_order_reviews
TARGET    : silver.olist_order_reviews

LOAD TYPE : Full Refresh
===========================================================*/


CREATE OR ALTER PROCEDURE silver.load_silver_reviews

@RowsInserted INT OUTPUT,
@RowsRejected INT OUTPUT

AS
BEGIN

    SET NOCOUNT ON;
    SET XACT_ABORT ON;


    ----------------------------------------------------------
    -- Initialize Output Parameters
    ----------------------------------------------------------

    SET @RowsInserted = 0;
    SET @RowsRejected = 0;


    DECLARE
        @TotalRows INT;



    BEGIN TRY


        BEGIN TRANSACTION;



        ------------------------------------------------------
        -- Full Refresh
        ------------------------------------------------------

        TRUNCATE TABLE silver.olist_order_reviews;



        ;WITH CleanData AS
        (

            SELECT


                LOWER
                (
                    LTRIM
                    (
                        RTRIM
                        (
                            REPLACE(review_id,'"','')
                        )
                    )
                ) AS review_id,



                LOWER
                (
                    LTRIM
                    (
                        RTRIM
                        (
                            REPLACE(order_id,'"','')
                        )
                    )
                ) AS order_id,



                TRY_CONVERT(INT,review_score)
                    AS review_score,



                NULLIF
                (
                    LTRIM
                    (
                        RTRIM
                        (
                            REPLACE(review_comment_title,'"','')
                        )
                    ),
                    ''
                ) AS review_comment_title,



                NULLIF
                (
                    LTRIM
                    (
                        RTRIM
                        (
                            REPLACE(review_comment_message,'"','')
                        )
                    ),
                    ''
                ) AS review_comment_message,



                TRY_CONVERT(DATETIME2(0),review_creation_date)
                    AS review_creation_date,



                TRY_CONVERT(DATETIME2(0),review_answer_timestamp)
                    AS review_answer_timestamp,



                load_datetime,

                source_system,

                batch_id



            FROM bronze.olist_order_reviews

        ),



        ValidatedData AS
        (

            SELECT


                review_id,

                order_id,

                review_score,

                review_comment_title,

                review_comment_message,

                review_creation_date,

                review_answer_timestamp,

                load_datetime,

                source_system,

                batch_id



            FROM CleanData



            WHERE NULLIF(review_id,'') IS NOT NULL

              AND NULLIF(order_id,'') IS NOT NULL

              AND LEN(review_id)=32

              AND LEN(order_id)=32

              AND review_score BETWEEN 1 AND 5

        ),



        DeduplicatedData AS
        (

            SELECT


                review_id,

                order_id,

                review_score,

                review_comment_title,

                review_comment_message,

                review_creation_date,

                review_answer_timestamp,

                load_datetime,

                source_system,

                batch_id,



                ROW_NUMBER() OVER
                (

                    PARTITION BY review_id

                    ORDER BY

                        load_datetime DESC,

                        batch_id DESC


                ) AS rn



            FROM ValidatedData

        )



        ------------------------------------------------------
        -- Insert Into Silver
        ------------------------------------------------------

        INSERT INTO silver.olist_order_reviews
        (

            review_id,

            order_id,

            review_score,

            review_comment_title,

            review_comment_message,

            review_creation_date,

            review_answer_timestamp,


            review_title_missing_flag,

            review_message_missing_flag,


            load_datetime,

            source_system,

            batch_id

        )



        SELECT


            review_id,

            order_id,

            review_score,

            review_comment_title,

            review_comment_message,

            review_creation_date,

            review_answer_timestamp,



            CASE

                WHEN review_comment_title IS NULL

                THEN CAST(1 AS BIT)

                ELSE CAST(0 AS BIT)

            END,



            CASE

                WHEN review_comment_message IS NULL

                THEN CAST(1 AS BIT)

                ELSE CAST(0 AS BIT)

            END,



            load_datetime,

            source_system,

            batch_id



        FROM DeduplicatedData


        WHERE rn = 1;



        ------------------------------------------------------
        -- Capture Load Statistics
        ------------------------------------------------------

        SET @RowsInserted = @@ROWCOUNT;



        SELECT

            @TotalRows = COUNT(*)

        FROM bronze.olist_order_reviews;



        SET @RowsRejected =
            @TotalRows - @RowsInserted;



        ------------------------------------------------------
        -- Commit Transaction
        ------------------------------------------------------

        IF @@TRANCOUNT > 0

        BEGIN

            COMMIT TRANSACTION;

        END;



    END TRY



    BEGIN CATCH


        ------------------------------------------------------
        -- Rollback Transaction
        ------------------------------------------------------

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


