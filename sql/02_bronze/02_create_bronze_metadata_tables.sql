
/*
===============================================================================
Script:      02_create_bronze_audit_tables.sql
Purpose:     Create Bronze-layer load metadata and audit tables.

Description:
             Stores file configuration, batch information, load status,
             execution history, and load errors for Bronze ingestion.

Project:     Olist SQL Data Warehouse
===============================================================================
*/
USE Olist_Datawarehouse;
IF OBJECT_ID('bronze.load_metadata', 'U') IS NOT NULL
   DROP TABLE bronze.load_metadata;
GO
CREATE TABLE bronze.load_metadata (
    id INT IDENTITY(1,1) PRIMARY KEY,
    file_name NVARCHAR(MAX),
    table_schema NVARCHAR(100),
    table_name NVARCHAR(100),
    first_row INT NOT NULL DEFAULT 2,
    field_terminator CHAR(1) DEFAULT ',',
    row_terminator VARCHAR(10) DEFAULT '0x0a',
    load_status VARCHAR(20)  DEFAULT 'pending',
    inserted_at DATETIME DEFAULT GETDATE(),
    format NVARCHAR(10) NULL DEFAULT 'CSV',
    field_quote CHAR(1) NULL DEFAULT '"',
    truncate_before_load BIT NOT NULL DEFAULT 1
);

GO
IF OBJECT_ID('bronze.Load_history', 'U') IS NOT NULL
   DROP TABLE bronze.Load_history;
GO

CREATE TABLE bronze.Load_history
(
    ID INT IDENTITY(1,1) PRIMARY KEY,

    BatchID INT,

    SourceTable NVARCHAR(200),

    TableName NVARCHAR(200),

    StartTime DATETIME,

    EndTime DATETIME,

    DurationSeconds INT,

    RowsInserted BIGINT,

    Status NVARCHAR(20),

    ErrorMessage NVARCHAR(MAX)
);
GO
IF OBJECT_ID('bronze.Bronze_Load_Config', 'U') IS NOT NULL
    DROP TABLE bronze.Bronze_Load_Config;
GO

CREATE TABLE bronze.Bronze_Load_Config(
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Raw_Table NVARCHAR(200) NOT NULL,
    Bronze_Table NVARCHAR(200) NOT NULL,
    Is_Active BIT NOT NULL DEFAULT 1
);
GO
IF OBJECT_ID('silver.Load_history_details','U') IS NOT NULL
    DROP TABLE silver.Load_history_details;
GO
CREATE TABLE silver.Load_history_details (
    id INT IDENTITY(1,1) PRIMARY KEY,
    batch_id INT,
    table_name NVARCHAR(100),
    rows_before INT,
    rows_after INT,
    rows_inserted AS (rows_after - rows_before),
    status NVARCHAR(20),
    start_time DATETIME,
    end_time DATETIME,
    error_message NVARCHAR(MAX)
);
GO

