
/*
===============================================================================
Script:      02_create_schemas.sql
Purpose:     Create the Bronze, Silver, and Gold warehouse schemas.

Description:
             Establishes the logical layers used to organize raw, transformed,
             and business-ready data within the Olist Data Warehouse.

Project:     Olist SQL Data Warehouse
===============================================================================
*/

USE Olist_Datawarehouse;
GO

-- Create bronze schema if missing
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'bronze')
    EXEC('CREATE SCHEMA bronze');
GO

-- Create silver schema if missing
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'silver')
    EXEC('CREATE SCHEMA silver');
GO

-- Create gold schema if missing
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'gold')
    EXEC('CREATE SCHEMA gold');
GO