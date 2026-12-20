# Power BI Dashboard — Olist Sales Data Warehouse

## Overview

This folder contains the Power BI reporting and visualization component of the Olist Sales Data Warehouse project.

The report connects to the analytical data warehouse and presents business insights through interactive dashboards.

## Power BI Report

Main report: Olist_Sales_Data_Warehouse.pbix

The PBIX file is the editable Power BI Desktop report.

## Dashboard Pages

The report is organized into the following analytical pages:

1. Executive Overview — Overall business performance and key metrics.
2. Sales Performance — Revenue trends, sales performance and business comparisons.
3. Customer Analytics — Customer behavior, purchase patterns and revenue contribution.
4. Product & Category — Product performance and category analysis.
5. Seller & Delivery — Seller revenue performance and delivery operations.
6. Reviews & Payments — Customer review performance and payment analysis.

Only completed report pages are included in the published exports.

## Dashboard Exports

- exports/Olist_Dashboard.pdf — PDF version of the report.
- exports/dashboard_pages/ — Individual dashboard page screenshots.

## Data Sources

The report uses analytical views from the SQL Server database Olist_Datawarehouse, including sales, customer, product, seller, delivery and review data.

## How to Open

1. Install Microsoft Power BI Desktop.
2. Open Olist_Sales_Data_Warehouse.pbix.
3. Configure the SQL Server connection for your own environment if necessary.
4. Refresh the data after configuring the connection.

**Note:** The PBIX report may require access to the SQL Server database and its underlying data sources to refresh successfully.