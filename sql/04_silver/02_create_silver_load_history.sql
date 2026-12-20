/*
===============================================================================
Script:      02_create_silver_audit_tables.sql
Purpose:     Create Silver-layer ETL audit and load history tables.

Description:
             Creates pipeline-level and table-level audit tables used to track
             Silver ETL executions, processing status, row counts, execution
             duration, and load errors.

             Load_history stores one record for each Silver pipeline execution.
             Load_history_details stores execution details for each Silver table
             processed within a pipeline batch.

Project:     Olist SQL Data Warehouse
Layer:       Silver
Load Type:   Full Refresh
===============================================================================
*/

USE Olist_Datawarehouse;
GO

IF OBJECT_ID('silver.Load_history','U') IS NOT NULL
    DROP TABLE silver.Load_history;
GO

CREATE TABLE silver.Load_history
(
    BatchID             INT IDENTITY(1,1) PRIMARY KEY,
    PipelineName        NVARCHAR(100) NOT NULL,
    StartTime           DATETIME2(0) NOT NULL,
    EndTime             DATETIME2(0),
    DurationSeconds     INT,
    Status              VARCHAR(20),
    ErrorMessage        NVARCHAR(MAX)
);
GO

ALTER TABLE silver.Load_history
ADD CONSTRAINT CK_Silver_LoadHistory_Status
CHECK
(
    Status IN
    (
        'RUNNING',
        'SUCCESS',
        'FAILED'
    )
);
GO


IF OBJECT_ID('silver.Load_history_details','U') IS NOT NULL
    DROP TABLE silver.Load_history_details;
GO

CREATE TABLE silver.Load_history_details
(
    DetailID            INT IDENTITY(1,1) PRIMARY KEY,
    BatchID             INT NOT NULL,
    TableName            SYSNAME NOT NULL,
    RowsInserted        INT,
    RowsRejected        INT DEFAULT 0,
    StartTime           DATETIME2(0),
    EndTime             DATETIME2(0),
    DurationSeconds     INT,
    Status              VARCHAR(20),
    ErrorMessage        NVARCHAR(MAX)
);
GO

ALTER TABLE silver.Load_history_details
ADD CONSTRAINT FK_SilverLoadHistoryDetails_LoadHistory
FOREIGN KEY (BatchID)
REFERENCES silver.Load_history(BatchID);
GO

CREATE INDEX IX_Silver_LoadHistoryDetails_BatchID
ON silver.Load_history_details(BatchID);
GO

ALTER TABLE silver.Load_history_details
ADD CONSTRAINT CK_Silver_LoadHistoryDetails_Status
CHECK
(
    Status IN
    (
        'SUCCESS',
        'FAILED'
    )
);
GO