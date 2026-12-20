/*
===============================================================================
Script:      01_create_database.sql
Purpose:     Create and initialize the Olist Data Warehouse database.

Description:
             Drops the existing database if present and creates a fresh
             Olist_Datawarehouse database for the warehouse project.

Project:     Olist SQL Data Warehouse
===============================================================================
*/

USE master;
GO

IF EXISTS (SELECT * FROM sys.databases WHERE name='Olist_Datawarehouse')
BEGIN
    ALTER DATABASE Olist_Datawarehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE Olist_Datawarehouse;
END
GO

CREATE DATABASE Olist_Datawarehouse;
GO