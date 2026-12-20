/*
===============================================================================
Script:      02_create_gold_audit_tables.sql
Purpose:     Create Gold-layer ETL audit and load history tables.

Description:
             Creates the Gold-layer pipeline audit table used to track
             ETL execution status, batch information, execution duration,
             and load errors.

Project:     Olist SQL Data Warehouse
Layer:       Gold
===============================================================================
*/

USE Olist_Datawarehouse;
GO

IF OBJECT_ID('gold.Load_History','U') IS NOT NULL
    DROP TABLE gold.Load_History;
GO

CREATE TABLE gold.Load_History
(
    BatchID INT IDENTITY(1,1) PRIMARY KEY,

    PipelineName NVARCHAR(100) NOT NULL,

    StartTime DATETIME2(0) NOT NULL,

    EndTime DATETIME2(0),

    DurationSeconds INT,

    Status VARCHAR(20),

    ErrorMessage NVARCHAR(MAX)
);
GO


IF OBJECT_ID('gold.Load_History_Details','U') IS NOT NULL
    DROP TABLE gold.Load_History_Details;
GO

CREATE TABLE gold.Load_History_Details
(
    DetailID INT IDENTITY(1,1) PRIMARY KEY,

    BatchID INT NOT NULL,

    TableName SYSNAME NOT NULL,

    RowsInserted INT,

    RowsRejected INT,

    StartTime DATETIME2(0),

    EndTime DATETIME2(0),

    DurationSeconds INT,

    Status VARCHAR(20),

    ErrorMessage NVARCHAR(MAX)
);
GO
