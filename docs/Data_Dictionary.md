# Data Dictionary
## Olist Sales Data Warehouse

## 1. Introduction

This document defines the structure, purpose, grain, columns, data types, keys, relationships, and business meaning of the principal database objects in the Olist Sales Data Warehouse.

The warehouse is implemented using Microsoft SQL Server and follows a layered Bronze–Silver–Gold architecture. The Gold layer provides a dimensional model for business intelligence and analytical reporting.

The data dictionary serves as a technical reference for developers, database administrators, data analysts, and users of the warehouse.

### 1.1 Architecture Layers

| Layer | Description |
|---|---|
| Bronze | Ingests source data and preserves source-level information with ingestion metadata. |
| Silver | Cleans, standardizes, validates, and prepares data for analytical modelling. |
| Gold | Stores analytics-ready fact and dimension tables. |
| Analytical Views | Exposes reusable datasets for business analysis and reporting. |
| Reporting | Supports SQL analysis and Power BI dashboards. |

### 1.2 Database Information

| Property | Description |
|---|---|
| Database name | `Olist_Datawarehouse` |
| Database platform | Microsoft SQL Server |
| Query language | Transact-SQL (T-SQL) |
| Architecture | Medallion Architecture |
| Data modelling | Dimensional Modelling |
| Reporting platform | Microsoft Power BI |
| Source dataset | Brazilian Olist E-Commerce Public Dataset |

---

# 2. Gold Layer — Dimension Tables

Dimension tables contain descriptive attributes used to filter, group, and interpret business transactions.

## 2.1 `gold.dim_customers`

### Purpose

Stores customer information and provides descriptive attributes for customer-level sales and purchasing analysis.

### Grain

One row per customer record represented by the source customer identifier.

### Columns

| Column | Data Type | Key | Nullable | Description |
|---|---|---|---|---|
| `customer_key` | INT | PK | No | Warehouse-generated surrogate customer key. |
| `customer_id` | NVARCHAR(50) | UK | No | Source customer identifier. |
| `customer_unique_id` | NVARCHAR(50) | — | No | Identifier representing the unique customer across orders. |
| `customer_zip_code_prefix` | CHAR(5) | — | Yes | Customer postal-code prefix. |
| `customer_city` | NVARCHAR(100) | — | No | Customer city. |
| `customer_state` | CHAR(2) | — | No | Customer state abbreviation. |

### Business Use

- Customer distribution by city and state.
- Customer-level sales analysis.
- Customer purchasing behaviour.
- Geographic customer segmentation.
- Customer revenue analysis.

## 2.2 `gold.dim_products`

### Purpose

Stores descriptive product information and category attributes for product performance and merchandise analysis.

### Grain

One row per product.

### Columns

| Column | Data Type | Key | Nullable | Description |
|---|---|---|---|---|
| `product_key` | INT | PK | No | Warehouse-generated surrogate product key. |
| `product_id` | CHAR(32) | UK | No | Source product identifier. |
| `product_category_name` | NVARCHAR(100) | — | Yes | Original product category name. |
| `product_category_english` | NVARCHAR(100) | — | Yes | English-translated product category. |
| `product_name_length` | INT | — | Yes | Length of the product name. |
| `product_description_length` | INT | — | Yes | Length of the product description. |
| `product_photos_qty` | INT | — | Yes | Number of product photographs. |
| `product_weight_g` | INT | — | Yes | Product weight in grams. |
| `product_length_cm` | INT | — | Yes | Product length in centimetres. |
| `product_height_cm` | INT | — | Yes | Product height in centimetres. |
| `product_width_cm` | INT | — | Yes | Product width in centimetres. |

### Business Use

- Product revenue analysis.
- Product category performance.
- Product distribution and classification.
- Product dimension and weight analysis.
- Identification of high-performing products.

## 2.3 `gold.dim_sellers`

### Purpose

Stores seller descriptive information and supports seller-level performance and geographic analysis.

### Grain

One row per seller.

### Columns

| Column | Data Type | Key | Nullable | Description |
|---|---|---|---|---|
| `seller_key` | INT | PK | No | Warehouse-generated surrogate seller key. |
| `seller_id` | NVARCHAR(50) | UK | No | Source seller identifier. |
| `seller_city` | NVARCHAR(100) | — | No | Seller city. |
| `seller_state` | CHAR(2) | — | No | Seller state abbreviation. |

### Business Use

- Seller revenue analysis.
- Seller performance comparisons.
- Seller geographic distribution.
- Revenue contribution by seller location.
- Identification of high-performing sellers.

## 2.4 `gold.dim_date`

### Purpose

Provides standardized calendar attributes for time-based reporting and trend analysis.

### Grain

One row per calendar date.

### Columns

| Column | Data Type | Key | Nullable | Description |
|---|---|---|---|---|
| `date_key` | INT | PK | No | Integer date key used by fact tables. |
| `full_date` | DATE | — | No | Complete calendar date. |
| `day_number` | INT | — | Yes | Day number within the month. |
| `day_name` | NVARCHAR(20) | — | Yes | Name of the day. |
| `day_of_week` | INT | — | Yes | Numeric day-of-week value. |
| `week_of_year` | INT | — | Yes | Calendar week number. |
| `month_number` | INT | — | Yes | Numeric month number. |
| `month_name` | NVARCHAR(20) | — | Yes | Month name. |
| `quarter` | INT | — | Yes | Calendar quarter. |
| `year` | INT | — | Yes | Calendar year. |
| `is_weekend` | BIT | — | Yes | Indicates whether the date is a weekend. |
| `month_start_date` | DATE | — | Yes | First date of the month. |
| `month_end_date` | DATE | — | Yes | Last date of the month. |

### Business Use

- Daily, monthly, quarterly, and yearly sales analysis.
- Sales trend reporting.
- Time-based comparisons.
- Seasonal performance analysis.
- Calendar-based filtering in Power BI.

---

# 3. Gold Layer — Fact Tables

Fact tables contain measurable business events and foreign keys connecting transactions to their descriptive dimensions.

## 3.1 `gold.fact_sales`

### Purpose

Stores sales transactions at order-item level. It combines sales, customer, product, seller, review, and delivery information for business analysis.

### Grain

One row per order item.

### Columns

| Column | Data Type | Key | Nullable | Description |
|---|---|---|---|---|
| `sales_key` | INT | PK | No | Warehouse-generated sales transaction key. |
| `customer_key` | INT | FK | Yes | References `gold.dim_customers.customer_key`. |
| `product_key` | INT | FK | Yes | References `gold.dim_products.product_key`. |
| `seller_key` | INT | FK | Yes | References `gold.dim_sellers.seller_key`. |
| `date_key` | INT | FK | Yes | References `gold.dim_date.date_key`. |
| `order_id` | NVARCHAR(50) | — | No | Source order identifier. |
| `order_item_id` | INT | — | No | Item sequence within an order. |
| `price` | DECIMAL(10,2) | — | Yes | Product selling price. |
| `freight_value` | DECIMAL(10,2) | — | Yes | Freight or shipping charge. |
| `total_value` | DECIMAL(10,2) | — | Yes | Combined product price and freight value. |
| `order_count` | TINYINT | — | No | Transaction count used for aggregation. |
| `review_score` | INT | — | Yes | Customer review score associated with the order. |
| `delivery_days` | INT | — | Yes | Actual delivery duration in days. |
| `delivery_delay_days` | INT | — | Yes | Difference between actual and estimated delivery dates. |
| `is_late` | BIT | — | No | Indicates whether the delivery was late. |
| `load_datetime` | DATETIME2(0) | — | Yes | Warehouse load timestamp. |

### Business Measures

**Total product revenue**

Sum of the `price` column.

**Total freight value**

Sum of the `freight_value` column.

**Total sales value**

Sum of the `total_value` column.

The total value is calculated as:

`total_value = price + freight_value`

**Total orders**

Distinct count of `order_id`.

**Average delivery duration**

Average of `delivery_days` for records with valid delivery information.

**Late delivery rate**

Percentage of eligible transactions where `is_late` indicates a late delivery.

### Business Use

- Total sales and revenue analysis.
- Order and product performance.
- Customer purchasing behaviour.
- Seller performance.
- Delivery duration and delay analysis.
- Review-score analysis.
- Geographic sales analysis.

## 3.2 `gold.fact_payments`

### Purpose

Stores payment transactions associated with customer orders. It supports payment value, payment method, and installment analysis.

### Grain

One row per payment transaction within an order.

### Columns

| Column | Data Type | Key | Nullable | Description |
|---|---|---|---|---|
| `payment_key` | INT | PK | No | Warehouse-generated payment transaction key. |
| `customer_key` | INT | FK | Yes | References `gold.dim_customers.customer_key`. |
| `date_key` | INT | FK | Yes | References `gold.dim_date.date_key`. |
| `order_id` | NVARCHAR(50) | — | No | Source order identifier. |
| `payment_sequential` | INT | — | Yes | Payment sequence within the order. |
| `payment_type` | NVARCHAR(50) | — | Yes | Payment method used by the customer. |
| `payment_installments` | INT | — | Yes | Number of payment installments. |
| `payment_value` | DECIMAL(10,2) | — | Yes | Value of the payment transaction. |
| `load_datetime` | DATETIME | — | Yes | Warehouse load timestamp. |

### Business Use

- Payment value analysis.
- Payment method distribution.
- Installment analysis.
- Payment transaction trends.
- Customer payment behaviour.

---

# 4. Key Relationships and Dimensional Model

The Gold layer uses a dimensional modelling approach based on fact and dimension tables.

### 4.1 Sales Fact Relationships

| Fact Table | Dimension Table | Foreign Key | Referenced Key |
|---|---|---|---|
| `gold.fact_sales` | `gold.dim_customers` | `customer_key` | `customer_key` |
| `gold.fact_sales` | `gold.dim_products` | `product_key` | `product_key` |
| `gold.fact_sales` | `gold.dim_sellers` | `seller_key` | `seller_key` |
| `gold.fact_sales` | `gold.dim_date` | `date_key` | `date_key` |

### 4.2 Payment Fact Relationships

| Fact Table | Dimension Table | Foreign Key | Referenced Key |
|---|---|---|---|
| `gold.fact_payments` | `gold.dim_customers` | `customer_key` | `customer_key` |
| `gold.fact_payments` | `gold.dim_date` | `date_key` | `date_key` |

### 4.3 Relationship Cardinality

The fact-to-dimension relationships are logically many-to-one:

- Many sales transactions can reference one customer.
- Many sales transactions can reference one product.
- Many sales transactions can reference one seller.
- Many sales transactions can reference one date.
- Many payment transactions can reference one customer.
- Many payment transactions can reference one date.

The surrogate keys provide warehouse-controlled relationships between transaction records and descriptive dimensions.

The complete model is represented in the project's Gold data model ERD.

---

# 5. Analytical Views

The warehouse provides analytical views above the Gold layer for business intelligence and reporting.

The following views are used by the Power BI reporting component.

| View | Grain | Purpose |
|---|---|---|
| `vw_sales_summary` | One row per order item | Sales, revenue, customer, product, seller, review, and delivery analysis. |
| `vw_product_summary` | One row per product | Product-level revenue and sales performance. |
| `vw_customer_summary` | One row per customer record | Customer revenue and purchasing behaviour. |
| `vw_seller_performance` | One row per seller | Seller performance and revenue analysis. |
| `vw_delivery_summary` | One row per order item | Delivery duration, delay, and late-delivery analysis. |
| `vw_review_performance` | Aggregated review/delivery groups | Review performance and delivery-related analysis. |

### 5.1 `vw_sales_summary`

Provides an integrated order-item-level analytical dataset.

Known fields include:

- `sales_key`
- `order_id`
- `order_item_id`
- `date_key`
- `order_date`
- `year`
- `quarter`
- `month_number`
- `month_name`
- `customer_key`
- `customer_id`
- `customer_unique_id`
- `customer_city`
- `customer_state`
- `product_key`
- `product_id`
- `product_category_name`
- `product_category_english`
- `seller_key`
- `seller_id`
- `seller_city`
- `seller_state`
- `price`
- `freight_value`
- `total_value`
- `order_count`
- `review_score`
- `delivery_days`
- `delivery_delay_days`
- `is_late`
- `load_datetime`

### 5.2 `vw_product_summary`

Provides product-level information for comparing product performance and category results.

### 5.3 `vw_customer_summary`

Provides customer-level information for customer revenue, order frequency, and purchasing analysis.

### 5.4 `vw_seller_performance`

Provides seller-level analytical information for evaluating seller performance.

### 5.5 `vw_delivery_summary`

Provides delivery-related information for measuring delivery duration and late-delivery performance.

### 5.6 `vw_review_performance`

Provides aggregated review and delivery information for examining customer review patterns.

---

# 6. Bronze and Silver Layer Data Structures

The Bronze and Silver schemas contain the operational and transformation datasets used to construct the Gold dimensional model.

## 6.1 Bronze Layer

The Bronze layer ingests source datasets and preserves source-level information.

The source entities include:

| Source Entity | Description |
|---|---|
| Customers | Customer identifiers and location information. |
| Geolocation | Geographic postal-code information. |
| Orders | Order identifiers, status, and timestamps. |
| Order Items | Products, sellers, prices, and freight associated with orders. |
| Payments | Payment methods, values, and installments. |
| Reviews | Customer ratings and review information. |
| Products | Product attributes and category information. |
| Sellers | Seller identifiers and locations. |
| Product Categories | Product category translation information. |

Bronze loading structures also maintain ingestion and execution metadata.

## 6.2 Silver Layer

The Silver layer contains cleaned and standardized datasets prepared for analytical modelling.

Its processing responsibilities include:

- Whitespace and text cleanup.
- Identifier standardization.
- Data-type conversion.
- Date and timestamp validation.
- Required-field validation.
- Duplicate detection and deduplication.
- Review-score validation.
- Data-quality checks.
- Rejected-record tracking.
- Load metadata preservation.

The Silver schema contains standardized versions of the source entities used by Gold ETL procedures.

---

# 7. ETL Metadata and Monitoring

The warehouse uses load-history and configuration structures to monitor ETL processing.

Known metadata structures include:

### Bronze

- `bronze.load_metadata`
- `bronze.Load_history`
- `bronze.Bronze_Load_Config`

### Silver

- `silver.Load_history`
- `silver.Load_history_details`

### Gold

- `gold.Load_History`
- `gold.Load_History_Details`

These structures provide operational visibility into ETL execution.

Depending on the processing layer, recorded information includes:

- Batch identifiers.
- Table names.
- Rows inserted.
- Rows rejected.
- Execution start and end times.
- Processing duration.
- Execution status.
- Error information.

---

# 8. Data Quality and Validation

Data quality is incorporated into the data processing workflow.

The warehouse applies controls covering:

| Validation Area | Description |
|---|---|
| Required fields | Checks required identifiers and fields. |
| Data types | Validates and converts source data types. |
| Duplicate records | Identifies duplicates and applies defined deduplication rules. |
| Date validation | Checks date and timestamp values. |
| Review validation | Validates review-score values. |
| Referential integrity | Checks fact-to-dimension relationships. |
| Row reconciliation | Compares source and target record counts. |
| ETL monitoring | Records processing status and errors. |
| Rejected records | Tracks records that fail defined processing rules. |

These controls improve consistency and help identify data issues before the data reaches the reporting layer.

---

# 9. Important Definitions

| Term | Definition |
|---|---|
| Fact Table | A table containing measurable business events and foreign keys. |
| Dimension Table | A table containing descriptive attributes used for analytical grouping and filtering. |
| Grain | The level of detail represented by a single row in a table. |
| Primary Key (PK) | A column or combination of columns uniquely identifying a record. |
| Foreign Key (FK) | A column referencing a key in another table. |
| Surrogate Key | A warehouse-generated identifier used for dimensional relationships. |
| Natural Key | An identifier originating from the source system. |
| ETL | Extract, Transform, Load. |
| Data Quality | The assessment and improvement of data accuracy, completeness, consistency, and validity. |
| Star Schema | A dimensional model in which fact tables connect to descriptive dimension tables. |
| Medallion Architecture | A layered data architecture using Bronze, Silver, and Gold processing stages. |

---

# 10. Document Maintenance

This data dictionary should be updated whenever the warehouse schema, analytical views, ETL structures, or business definitions change.

Before documenting new or modified objects, verify their actual definitions in SQL Server to ensure that the documented column names, data types, keys, and relationships match the deployed database.

**Project:** Olist Sales Data Warehouse  
**Database:** `Olist_Datawarehouse`  
**Platform:** Microsoft SQL Server  
**Documentation:** Data Dictionary