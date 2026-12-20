# Olist E-Commerce Sales Data Warehouse

An end-to-end SQL Server data warehousing and business intelligence project built using the Olist Brazilian E-Commerce Public Dataset. The project transforms raw transactional data into structured, analytics-ready datasets using a Medallion Architecture (Bronze, Silver, and Gold) and delivers business insights through interactive Power BI dashboards.

## Project Overview

This project demonstrates the design and implementation of an analytical data warehouse for an e-commerce business.

The solution takes raw Olist data through a structured ETL process, applies data cleaning and transformation, organizes the data into a dimensional model, and creates analytical SQL views for reporting.

The warehouse supports analysis of:

- Overall sales and revenue performance.
- Customer purchasing behaviour.
- Product and category performance.
- Seller performance.
- Delivery performance and delays.
- Customer reviews and payment activity.

The goal is to transform raw e-commerce transactions into reliable, organized, and meaningful information that supports business reporting and decision-making.

## Data Warehouse Architecture

The project follows the Medallion Architecture, separating data processing into three layers.

| Layer      | Purpose                                                                                |
| ---------- | -------------------------------------------------------------------------------------- |
| **Bronze** | Stores raw data loaded from the original Olist dataset.                                |
| **Silver** | Cleans, standardizes, validates, and prepares data for analytical use.                 |
| **Gold**   | Contains business-ready fact and dimension tables designed for reporting and analysis. |



## Technologies Used

| Technology                          | Purpose                                                    |
| ----------------------------------- | ---------------------------------------------------------- |
| Microsoft SQL Server                | Data warehouse database.                                   |
| T-SQL                               | Data extraction, transformation, loading, and querying.    |
| SQL Server Management Studio (SSMS) | Database development and administration.                   |
| Stored Procedures                   | ETL process implementation and execution.                  |
| Dynamic SQL                         | Dynamic data loading and processing.                       |
| Power BI Desktop                    | Interactive dashboards and business intelligence.          |
| DAX                                 | Measures, calculated columns, and analytical calculations. |
| Power Query                         | Data connection and preparation.                           |
| Draw\.io                            | Data warehouse architecture and process diagrams.          |
| Git and GitHub                      | Version control and project hosting.                       |

## Dataset

The project uses the **Olist Brazilian E-Commerce Public Dataset**, which contains transactional information about customers, orders, products, sellers, payments, reviews, and deliveries.

The dataset provides a foundation for developing a realistic e-commerce data warehouse and performing business performance analysis.

**Dataset source:** [Olist Brazilian E-Commerce Public Dataset – Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The repository organizes the dataset into:

- `datasets/raw/` – Original source CSV files.
- `datasets/cleaned/` – Prepared CSV files used during data processing.

## Data Warehouse Design

The Gold layer uses dimensional modelling to organize business transactions and descriptive information.

### Dimension Tables

| Table                | Description                                  |
| -------------------- | -------------------------------------------- |
| `gold.dim_customers` | Customer information and attributes.         |
| `gold.dim_products`  | Product information and product categories.  |
| `gold.dim_sellers`   | Seller information and attributes.           |
| `gold.dim_date`      | Calendar attributes for time-based analysis. |

### Fact Tables

| Table                | Description                                        |
| -------------------- | -------------------------------------------------- |
| `gold.fact_sales`    | Sales transactions at order-item level.            |
| `gold.fact_payments` | Payment transactions and payment-related measures. |

The fact and dimension tables provide the foundation for analytical queries and Power BI reporting.

## ETL Process

The ETL process moves data through the three warehouse layers.

1. **Extract:** Load the original Olist CSV files into the Bronze layer.
2. **Transform:** Clean and standardize data, handle missing values, and prepare records in the Silver layer.
3. **Load:** Populate Gold dimension and fact tables using the transformed data.
4. **Validate:** Perform data quality checks and validate warehouse records and relationships.
5. **Analyse:** Create analytical SQL views and connect the warehouse to Power BI.

## Analytical SQL Views

The project includes analytical views designed to simplify reporting and provide business-ready datasets.

| View                    | Purpose                                                      |
| ----------------------- | ------------------------------------------------------------ |
| `vw_sales_summary`      | Sales, revenue, order, customer, product, and date analysis. |
| `vw_product_summary`    | Product-level sales and revenue performance.                 |
| `vw_customer_summary`   | Customer purchasing behaviour and value analysis.            |
| `vw_seller_performance` | Seller-level performance analysis.                           |
| `vw_delivery_summary`   | Delivery time and late-delivery analysis.                    |
| `vw_review_performance` | Customer review and delivery performance analysis.           |

These views provide a reporting layer between the SQL Server data warehouse and Power BI.

## Power BI Dashboards

The warehouse is connected to Power BI to provide interactive business intelligence dashboards.

The report contains six analytical pages:

1. **Executive Overview** – High-level business performance and key performance indicators.
2. **Sales Performance** – Revenue trends and sales performance analysis.
3. **Customer Analytics** – Customer distribution, purchasing behaviour, and customer value.
4. **Product & Category** – Product and category performance.
5. **Seller & Delivery** – Seller revenue performance and seller revenue by state.
6. **Reviews & Payments** – Customer review and payment analysis.

### Dashboard Previews

**1. Executive Overview**

The Executive Overview dashboard provides a high-level summary of business performance through key performance indicators and sales insights.


![Executive Overview](powerbi/dashboard_pages/01_Executive_Overview.png)


**2. Sales Performance**

The Sales Performance dashboard provides a detailed analysis of revenue trends and sales performance.

![Executive Overview](powerbi/dashboard_pages/2_sales_performance.png)



The complete editable Power BI report is available at:

`powerbi/Olist_Sales_Data_Warehouse.pbix`

## Repository Structure

```text
Sql_Sales_Data_Warehouse/
│
├── datasets/
│   ├── raw/
│   ├── cleaned/
│   └── README.md
│
├── docs/
│   ├── architecture/
│   │   ├── Olist_Data_Warehouse_Architecture.drawio
│   │   └── Olist_Data_Warehouse_Architecture.png
│   │
│   ├── diagrams/
│   │   ├── Bronze_Schema_Tables.png
│   │   ├── Olist_Data_Model.png
│   │   ├── Olist_Data_Model_ERD.png
│   │   ├── Olist_ETL_Process_Data_Flow.png
│   │   └── silver_and_gold_schema_tables.png
│   │
│   ├── images/
│   │   └── SQL_Server_Database.png
│   │
│   ├── Data_Dictionary.md
│   └── README.md.txt
│
├── powerbi/
│   ├── dashboard_pages/
│   │   ├── 01_Executive_Overview.png
│   │   └── 2_sales_performance.png
│   │
│   ├── exports/
│   ├── Olist_Sales_Data_Warehouse.pbix
│   └── README.md
│
├── sql/
│   ├── 01_database/
│   ├── 02_bronze/
│   ├── 03_data_quality/
│   ├── 04_silver/
│   ├── 05_gold/
│   ├── 06_views/
│   ├── 07_validation/
│   └── 08_reporting/
│
├── .gitignore
└── README.md
```

## Getting Started

### Prerequisites

Before running the project, make sure you have:

- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- Microsoft Power BI Desktop.
- Git (optional, for cloning the repository).

### 1. Clone the Repository

```powershell
git clone https://github.com/dengakoon/Sql_Sales_Data_Warehouse.git
```

Navigate into the project directory:

```powershell
cd Sql_Sales_Data_Warehouse
```

### 2. Prepare the Dataset

The repository contains the Olist CSV files in:

- `datasets/raw/`
- `datasets/cleaned/`

Use the appropriate source and prepared files when executing the Bronze and Silver loading scripts.

### 3. Set Up SQL Server

Open SQL Server Management Studio and connect to your SQL Server instance.

Create the project database:

```sql
CREATE DATABASE Olist_Datawarehouse;
GO
```

### 4. Execute the SQL Scripts

Execute the scripts in the appropriate order, following their dependencies:

1. `sql/01_database/` – Database and schema creation.
2. `sql/02_bronze/` – Bronze table creation and raw data loading.
3. `sql/03_data_quality/` – Data quality checks and load history.
4. `sql/04_silver/` – Silver table creation and transformation.
5. `sql/05_gold/` – Gold fact and dimension table creation and loading.
6. `sql/06_views/` – Analytical SQL view creation.
7. `sql/07_validation/` – Warehouse and business validation.
8. `sql/08_reporting/` – SQL reporting queries.

Follow the execution order and dependencies documented in the individual SQL scripts.

### 5. Open the Power BI Report

Open the Power BI Desktop file:

```text
powerbi/Olist_Sales_Data_Warehouse.pbix
```

Configure the SQL Server connection for your own environment and the `Olist_Datawarehouse` database.

Refresh the report after configuring the connection.

## Documentation

Additional technical documentation and diagrams are available in the `docs/` directory.

| Resource                      | Description                                                         |
| ----------------------------- | ------------------------------------------------------------------- |
| `docs/Data_Dictionary.md.txt` | Descriptions of warehouse tables, columns, keys, and relationships. |
| `docs/architecture/`          | Overall data warehouse architecture diagram and editable source.    |
| `docs/diagrams/`              | ETL process, data model, and schema diagrams.                       |
| `docs/images/`                | SQL Server implementation screenshot.                               |
| `powerbi/README.md.txt`       | Power BI report documentation.                                      |
| `datasets/README.md`          | Dataset documentation.                                              |

## Project Outcomes

This project demonstrates practical skills in:

- Relational database design and SQL Server development.
- Data warehousing and dimensional modelling.
- Medallion Architecture implementation.
- ETL pipeline development using T-SQL.
- Stored procedures and dynamic SQL.
- Data cleaning, transformation, and validation.
- Fact and dimension table design.
- Analytical SQL view development.
- Power BI dashboard development.
- DAX-based business metrics and KPIs.
- Technical documentation and version control.

## Future Improvements

Potential future improvements include:

- Automating and scheduling ETL execution.
- Implementing incremental data loading.
- Improving pipeline monitoring and error logging.
- Adding advanced customer segmentation.
- Developing sales forecasting and predictive analytics.
- Improving data warehouse performance as data volumes increase.

## Author

**Deng Akoon Majok Yum**

Data Science Student

GitHub: [@dengakoon](https://github.com/dengakoon/Sql_Sales_Data_Warehouse)
