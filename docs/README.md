# Project Documentation

## Olist Sales Data Warehouse

This directory contains the technical documentation, architecture diagrams, data model documentation, and project report for the Olist Sales Data Warehouse.

The documentation describes the warehouse architecture, data processing workflow, dimensional model, data structures, and analytical implementation.

## Documentation Structure

```text
docs/
│
├── architecture/
│   ├── Olist_Data_Warehouse_Architecture.png
│   └── Olist_Data_Warehouse_Architecture.drawio
│
├── diagrams/
│   ├── Olist_ETL_Process_Flow.png
│   ├── Olist_Data_Model_ERD.png
│   └── Olist_Medallion_Architecture.png
│
├── images/
│   ├── SQL_Server_Database.png
│   ├── Bronze_Schema_Tables.png
│   ├── Silver_Schema_Tables.png
│   ├── Gold_Schema_Tables.png
│   ├── Data_Quality_Results.png
│   └── PowerBI_Dashboard_Overview.png
│
├── Data_Dictionary.md
├── Project_Report.pdf
└── README.md
```

Only diagrams and screenshots that have actually been created and verified are included in the project.

## 1. Architecture Documentation

The `architecture/` directory contains the overall data warehouse architecture diagram.

It illustrates the flow of data through the Bronze, Silver, and Gold layers and the relationship between the warehouse and its analytical reporting components.

Files:

- `Olist_Data_Warehouse_Architecture.png` — visual representation of the overall warehouse architecture.
- `Olist_Data_Warehouse_Architecture.drawio` — editable Draw.io source file.

## 2. Technical Diagrams

The `diagrams/` directory contains technical diagrams explaining individual warehouse processes and structures.

- **ETL Process Flow:** illustrates the movement of source data through ingestion, transformation, validation, and loading.
- **Data Model ERD:** illustrates the relationships between the Gold fact and dimension tables.
- **Medallion Architecture:** explains the responsibilities of the Bronze, Silver, and Gold data layers.

## 3. Implementation Screenshots

The `images/` directory contains screenshots documenting the actual project implementation.

These include:

- SQL Server database structure.
- Bronze, Silver, and Gold schemas.
- Data-quality validation results.
- Power BI dashboard overview.

## 4. Data Dictionary

`Data_Dictionary.md` documents the principal warehouse tables and their structures.

It covers:

- Table descriptions and purposes.
- Table grain.
- Column names and data types.
- Primary and foreign keys.
- Relationships between fact and dimension tables.
- ETL metadata.
- Data-quality concepts.

## 5. Technical Project Report

`Project_Report.pdf` presents the complete technical description of the project.

It documents the project objectives, dataset, warehouse architecture, ETL implementation, data transformations, data-quality validation, dimensional model, analytical views, Power BI integration, results, limitations, and future improvements.

## 6. Technology Stack

The project uses the following technologies:

| Area | Technology |
|---|---|
| Database | Microsoft SQL Server |
| Query Language | T-SQL |
| Data Processing | SQL Stored Procedures and Dynamic SQL |
| Architecture | Bronze, Silver, Gold |
| Data Modelling | Dimensional Modelling / Star Schema |
| Business Intelligence | Microsoft Power BI |
| Analytics | SQL and DAX |
| Development Tools | SQL Server Management Studio and VS Code |
| Architecture Diagrams | Draw.io |
| Documentation | Markdown and PDF |
| Version Control | Git and GitHub |

## 7. Purpose of This Documentation

The documentation is intended to support:

- Understanding the warehouse architecture.
- Reproducing and maintaining the data processing workflow.
- Understanding the dimensional data model.
- Reviewing data-quality and validation procedures.
- Understanding how analytical datasets support Power BI reporting.

These materials provide technical context for developers, reviewers, lecturers, and other users exploring the project.