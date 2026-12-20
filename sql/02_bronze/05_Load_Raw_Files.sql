USE Olist_Datawarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.Load_Raw_Files
(
      @DataPath NVARCHAR(500)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE

        @id INT,
        @max INT,

        @file NVARCHAR(MAX),
        @schema NVARCHAR(100),
        @table NVARCHAR(100),

        @firstrow INT,
        @field CHAR(1),
        @rowterm VARCHAR(10),
        @format NVARCHAR(20),
        @quote CHAR(1),
        @truncate BIT,

        @sql NVARCHAR(MAX),

        @start DATETIME,
        @finish DATETIME,

        @rows BIGINT,
     
        @batch INT;

    -------------------------------------------------------
    -- Generate BatchID
    -------------------------------------------------------

    SELECT @batch = ISNULL(MAX(BatchID),0)+1
    FROM bronze.Load_history;

    -------------------------------------------------------
    -- Cursor
    -------------------------------------------------------

   DECLARE c CURSOR LOCAL FAST_FORWARD
   FOR

    SELECT
        id,
        file_name,
        table_schema,
        table_name,
        first_row,
        field_terminator,
        row_terminator,
        format,
        field_quote,
        truncate_before_load

    FROM bronze.load_metadata
    ORDER BY id;

    OPEN c;

    FETCH NEXT FROM c
    INTO

        @id,
        @file,
        @schema,
        @table,
        @firstrow,
        @field,
        @rowterm,
        @format,
        @quote,
        @truncate;

    WHILE @@FETCH_STATUS = 0
    BEGIN
    BEGIN TRY

    BEGIN TRAN;

    SET @start = GETDATE();

    UPDATE bronze.load_metadata
SET load_status = 'Loading'
WHERE id = @id;
    PRINT 'Loading File: ' + @file;

    IF @truncate = 1
    BEGIN

        SET @sql =
        'TRUNCATE TABLE '
        + QUOTENAME(@schema)
        + '.'
        + QUOTENAME(@table);

        EXEC(@sql);

    END;

    SET @sql = '

BULK INSERT '
+ QUOTENAME(@schema)
+ '.'
+ QUOTENAME(@table)
+ '

FROM '''
+ @DataPath
+ '\'
+ @file
+ '''

WITH
(
    FIRSTROW=' + CAST(@firstrow AS VARCHAR(10)) + ',

    FIELDTERMINATOR=''' + @field + ''',

    ROWTERMINATOR=''' + @rowterm + ''',

    FORMAT=''' + @format + ''',

    FIELDQUOTE=''' + @quote + ''',

    CODEPAGE = ''65001'',

    KEEPNULLS,

    TABLOCK
);';
  
    EXEC(@sql);

    COMMIT TRAN;

    SET @finish = GETDATE();
            SET @sql='SELECT @r=COUNT(*) FROM '
            +QUOTENAME(@schema)+'.'+QUOTENAME(@table);

            EXEC sp_executesql

            @sql,

            N'@r BIGINT OUTPUT',

            @r=@rows OUTPUT;
            UPDATE bronze.load_metadata
SET load_status = 'Success'
WHERE id = @id;

            INSERT INTO bronze.Load_history
            (

                BatchID,

                SourceTable,

                TableName,

                StartTime,

                EndTime,

                DurationSeconds,

                RowsInserted,

                Status,

                ErrorMessage

            )

            VALUES
            (

                @batch,

                @file,

                @schema+'.'+@table,

                @start,

                @finish,

                DATEDIFF(SECOND,@start,@finish),

                @rows,

                'SUCCESS',

                NULL

            );

        END TRY

        BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;

    SET @finish = GETDATE();

    PRINT 'FAILED : ' + @file;
    UPDATE bronze.load_metadata
SET load_status = 'Failed'
WHERE id = @id;

            INSERT INTO bronze.Load_history
            (

                BatchID,

                SourceTable,

                TableName,

                StartTime,

                EndTime,

                DurationSeconds,

                RowsInserted,

                Status,

                ErrorMessage

            )

            VALUES
            (

                @batch,

                @file,

                @schema+'.'+@table,

                @start,

               @finish,

               DATEDIFF(SECOND,@start,@finish),

                0,

                'FAILED',

                ERROR_MESSAGE()

            );

        END CATCH
        

        FETCH NEXT FROM c

        INTO

        @id,
        @file,
        @schema,
        @table,
        @firstrow,
        @field,
        @rowterm,
        @format,
        @quote,
        @truncate;

    END

    CLOSE c;

    DEALLOCATE c;

END
GO



EXEC bronze.Load_Raw_Files
     @DataPath ='E:\DataScience\Projects\Sql_Sales_Data_Warehouse\datasets\cleaned';
