# SupplyChainIQ 🚚
### Supply Chain Operations & Logistics Analytics Platform

An end-to-end data engineering and business intelligence project that transforms raw supply chain data into structured relational databases, automated ETL pipelines, SQL analytics, and interactive Power BI dashboards.

---

## 📌 Project Overview

**SupplyChainIQ** is an end-to-end Supply Chain Analytics platform designed to analyze sales performance, customer behavior, product performance, shipping operations, and geographical business trends.

The project combines Python-based ETL development, MySQL database engineering, advanced SQL operations, and Power BI reporting to demonstrate how raw transactional data can be transformed into meaningful business intelligence.

Using the DataCo Smart Supply Chain dataset, the platform processes approximately **180,519 order-item records** and organizes them into a relational database for analytical reporting.

## 🎯 Business Problem

Supply chain operations generate large volumes of transactional data across customers, products, orders, sales, and shipping activities.

Without proper data processing and analytical systems, organizations may face challenges in:

- Monitoring sales and revenue performance.
- Identifying high-performing products and categories.
- Understanding customer purchasing behavior.
- Evaluating shipping efficiency and delivery risks.
- Comparing market and geographical performance.
- Understanding discounts and negative-profit transactions.

SupplyChainIQ addresses these challenges through a structured ETL pipeline, relational database architecture, SQL analysis, and interactive business intelligence dashboards.

## 🎯 Project Objectives

- Develop a Python-based ETL pipeline.
- Design and implement a relational MySQL database.
- Perform data cleaning, transformation, and validation.
- Implement SQL stored procedures, triggers, and transaction management.
- Perform business-oriented SQL analytics.
- Develop interactive Power BI dashboards.
- Generate insights into sales, customers, products, and logistics operations.

---

## 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| Programming | Python 3.10+ |
| Data Processing | Pandas, NumPy |
| Database | MySQL 8.4 |
| Database Connectivity | SQLAlchemy, PyMySQL |
| Query Language | SQL |
| Business Intelligence | Microsoft Power BI |
| Testing | Pytest |
| Version Control | Git, GitHub |
| Development Tools | VS Code, MySQL Workbench |

---

## 📊 Dataset Information

**Dataset:** DataCo Smart Supply Chain Dataset

**Source:** [Mendeley Data – DataCo Smart Supply Chain Dataset](https://data.mendeley.com/datasets/8gx2fvg2k6/5)

| Attribute | Details |
|---|---|
| Original Records | 180,519 |
| Original Columns | 53 |
| Processed Records | 180,519 |
| Processed Columns | 40 |
| Distinct Orders | 65,752 |
| Distinct Customers | 20,652 |
| Distinct Products | 118 |
| Date Range | January 2015 – January 2018 |

### Data Preprocessing

The original dataset underwent preprocessing before database ingestion.

Key operations included:

- Removing columns containing entirely missing values.
- Removing columns with excessive missing data where they were not required for analysis.
- Removing personally identifiable information and redundant identifier columns.
- Standardizing column names.
- Converting date and numerical fields into appropriate data types.
- Preserving important business identifiers and transactional records.
- Maintaining all 180,519 source records.

The raw and processed datasets are maintained locally and excluded from the GitHub repository.

---

## 🏗️ System Architecture

SupplyChainIQ follows an ETL-based architecture.

```text
                  DATA SOURCE
                       |
                       v
             DataCo Supply Chain CSV
                       |
                       v
               PYTHON ETL PIPELINE
                       |
              +--------+--------+
              |        |        |
              v        v        v
           Extract   Clean   Transform
              |        |        |
              +--------+--------+
                       |
                       v
                Data Validation
                       |
                       v
                 MYSQL DATABASE
                       |
              +--------+--------+
              |                 |
              v                 v
         SQL Analytics    Database Engineering
                          - Stored Procedures
                          - Triggers
                          - Transactions
                          - Constraints
              |                 |
              +--------+--------+
                       |
                       v
                  POWER BI
                       |
                       v
              Interactive Reports
                       |
                       v
                Business Insights
```

---

## 🐍 Python ETL Pipeline

The Python ETL implementation is organized into modular components under `src/supplychain/`.

### 1. Extraction

File: `src/supplychain/ingestion/extract.py`

- Reads the processed CSV dataset.
- Checks file availability.
- Validates the input structure.
- Loads the data into Pandas DataFrames.

### 2. Cleaning

File: `src/supplychain/transformation/clean.py`

- Standardizes column names.
- Handles missing and empty values.
- Converts date columns.
- Converts numerical fields.
- Preserves transactional records.

### 3. Transformation

File: `src/supplychain/transformation/transform.py`

Transforms the source dataset into seven relational DataFrames:

- Categories
- Departments
- Customers
- Products
- Orders
- Shipping Details
- Order Items

The transformation process also performs dimension deduplication and primary key consistency checks.

### 4. Validation

File: `src/supplychain/transformation/validate.py`

Validates:

- Required columns.
- Primary key uniqueness.
- Foreign key references.
- Quantity constraints.
- Discount rate constraints.
- Late delivery risk values.

### 5. Database Loading

File: `src/supplychain/loading/load.py`

- Establishes MySQL connectivity through SQLAlchemy.
- Loads data in relational dependency order.
- Uses transactional loading.
- Verifies destination row counts.
- Prevents unsafe loading into partially populated destination tables.

### Pipeline Execution

```bash
python scripts/run_pipeline.py
```

Persistent execution logs are maintained in:

```text
reports/pipeline.log
```

The pipeline includes logging, exception handling, and database connection management.

**Implementation note:** The pipeline has been executed against the populated database and its existing-data verification path has been tested. A fresh-database bulk-load test remains a separate validation item.

---

## 🗄️ MySQL Database Engineering

**Database:** `supplychainiq`

The database contains a staging table and seven normalized business tables.

| Table | Description |
|---|---|
| `stg_supply_chain` | Cleaned source data staging table |
| `categories` | Product category information |
| `departments` | Department information |
| `customers` | Customer details |
| `products` | Product details and classifications |
| `orders` | Order-level information |
| `shipping_details` | Shipping and delivery information |
| `order_items` | Individual order-item transactions |

### Database Relationships

The database uses primary keys and foreign keys to maintain relational integrity.

Main relationships:

- Customers → Orders
- Orders → Order Items
- Orders → Shipping Details
- Products → Order Items
- Categories → Products
- Departments → Products

### Database Engineering Features

- Primary key and foreign key constraints.
- Referential integrity validation.
- InnoDB storage engine.
- Stored procedures for order and data operations.
- Centralized audit logging.
- AFTER INSERT, AFTER UPDATE, and AFTER DELETE triggers.
- Old and new record values captured in JSON.
- Transaction management using COMMIT and ROLLBACK.
- SAVEPOINT and ROLLBACK TO SAVEPOINT demonstrations.
- Row-level locking using `SELECT ... FOR UPDATE`.
- Multi-table transactional operations.

### SQL Business Analysis

SQL analysis was performed using MySQL Workbench notebooks.

Areas covered:

- Overall business KPIs.
- Monthly and yearly sales trends.
- Market performance.
- Customer segmentation.
- Customer purchasing behavior.
- Product and category performance.
- Department performance.
- Order status and order type analysis.
- Shipping and delivery performance.
- Regional and country-level analysis.
- Discount and negative-profit analysis.

---

## 📊 Power BI Dashboards

The Power BI report contains five analytical pages.

### 1. Executive Overview

High-level view of overall business performance.

Key metrics:

- Total Sales
- Net Sales
- Total Orders
- Total Customers
- Total Order Items
- Total Units Sold
- Total Discount
- Average Order Value

Visualizations:

- Monthly Sales Trend
- Sales by Market
- Order Status Distribution
- Top 10 Products by Sales

![Executive Overview](reports/dashboard_screenshots/01_Executive%20Overview.png)

### 2. Sales & Customer Analytics

Analyzes customer purchasing behavior and sales contribution.

Visualizations:

- Sales by Customer Segment
- Orders by Customer Segment
- Top 10 Customers by Sales
- Monthly Orders Trend
- Sales by Customer Country

![Sales and Customer Analytics](reports/dashboard_screenshots/02_sales_customer_analytics.png)

### 3. Product & Category Performance

Evaluates product sales, category contribution, and product performance.

Visualizations:

- Sales by Product Category
- Sales by Department
- Top 10 Products by Sales
- Top 10 Products by Profit
- Units Sold by Category
- Product Price vs Sales Performance

![Product and Category Performance](reports/dashboard_screenshots/03_product_category_performance.png)

### 4. Shipping & Logistics Performance

Analyzes shipping efficiency and delivery outcomes.

Key metrics:

- Total Shipments
- Average Actual Shipping Days
- Late Delivery Risk

Visualizations:

- Delivery Status Distribution
- Shipping Mode Performance
- Actual vs Scheduled Shipping Days

![Shipping and Logistics Performance](reports/dashboard_screenshots/04_shipping_logistics_performance.png)

### 5. Market & Regional Analysis

Examines geographical sales distribution and market performance.

Visualizations:

- Sales by Market
- Orders by Market
- Sales by State
- Sales by Country

![Market and Regional Analysis](reports/dashboard_screenshots/05_market_regional_analysis.png)

**Power BI report:** `dashboard/power_bi/SupplyChainIQ.pbix`

---

## 🧪 Testing & Validation

The project includes Python and SQL testing components.

### Python Testing

Framework: Pytest

Automated test coverage includes:

- Data cleaning and transformation.
- Record preservation.
- Date conversion.
- Relational table generation.
- Expected record counts.
- Primary key validation.
- Foreign key validation.
- Data quality constraints.
- Pipeline execution.
- Error handling and cleanup.

**Latest recorded Python test result: 14 passed.**

Execute tests using:

```bash
pytest tests/ -v
```

### SQL Testing

SQL validation scripts cover:

- Database primary key and foreign key constraints.
- Referential integrity.
- Duplicate primary key detection.
- Transaction behavior.
- SAVEPOINT and ROLLBACK behavior.
- Multi-table transaction verification.
- Analytical query validation.

SQL test files are maintained in `tests/`.

---

## 📁 Project Structure

The following represents the actual project directory organization.

```text
SupplyChainIQ/
│
├── .env
├── .gitignore
├── README.md
├── requirements.txt
│
├── dashboard/
│   └── power_bi/
│       └── SupplyChainIQ.pbix
│
├── data/
│   ├── raw/
│   │   ├── DataCoSupplyChainDataset.csv
│   │   └── DescriptionDataCoSupplyChain.csv
│   │
│   ├── processed/
│   │   └── supply_chain_cleaned.csv
│   │
│   └── staging/
│
├── docs/
│   ├── business_requirements.md
│   ├── database_schema_blueprint.md
│   └── project_overview.md
│
├── notebooks/
│   ├── 01_dataset_exploration.ipynb
│   └── 02_data_cleaning.ipynb
│
├── reports/
│   ├── pipeline.log
│   └── dashboard_screenshots/
│       ├── 01_Executive Overview.png
│       ├── 02_sales_customer_analytics.png
│       ├── 03_product_category_performance.png
│       ├── 04_shipping_logistics_performance.png
│       └── 05_market_regional_analysis.png
│
├── scripts/
│   └── run_pipeline.py
│
├── sql/
│   ├── 01_database_and_table_creation.mysql-notebook
│   ├── 02_data_population_from_staging.mysql-notebook
│   ├── 03_data_validation.mysql-notebook
│   ├── 04_relationships_and_foreign_keys.mysql-notebook
│   ├── 05_business_analysis.mysql-notebook
│   │
│   ├── 01_stored_procedures/
│   │   ├── data_operations.sql
│   │   ├── order_operations.sql
│   │   └── Testing.sql
│   │
│   ├── 02_triggers/
│   │   ├── 01_create_audit_table.sql
│   │   ├── 02_orders_triggers.sql
│   │   ├── 03_shipping_triggers.sql
│   │   ├── 04_order_items_triggers.sql
│   │   ├── 05_products_triggers.sql
│   │   ├── 06_customers_triggers.sql
│   │   └── 07_trigger_testing.sql
│   │
│   └── 03_transactions/
│       ├── 01_order_status_management.sql
│       ├── 02_order_cancellation.sql
│       ├── 03_shipping_rescheduling.sql
│       ├── 04_delivery_updates.sql
│       ├── 05_order_item_modifications.sql
│       └── 06_multi_table_transactions.sql
│
├── src/
│   └── supplychain/
│       ├── config.py
│       ├── database.py
│       ├── pipeline.py
│       │
│       ├── ingestion/
│       │   └── extract.py
│       │
│       ├── transformation/
│       │   ├── clean.py
│       │   ├── transform.py
│       │   └── validate.py
│       │
│       └── loading/
│           └── load.py
│
└── tests/
    ├── test_constraints.sql
    ├── test_data_quality.py
    ├── test_pipeline.py
    └── test_transactions.sql
```

*Note: The raw and processed CSV files, `.env`, temporary cache folders, and local development artifacts are maintained locally and should not be committed to GitHub.*

---

## 🚀 Installation & Execution

### Prerequisites

- Python 3.10+
- MySQL 8.4+
- MySQL Workbench
- Microsoft Power BI Desktop
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/yuva-19/SupplyChainIQ.git

cd SupplyChainIQ
```

### 2. Create a Virtual Environment

```bash
python -m venv .venv

.venv\Scripts\activate
```

### 3. Install Dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure Environment Variables

Create a `.env` file in the project root.

Configure the MySQL connection:

```env
MYSQL_HOST=localhost
MYSQL_PORT=3306
MYSQL_DATABASE=supplychainiq
MYSQL_USER=your_mysql_user
MYSQL_PASSWORD=your_mysql_password

CSV_ENCODING=utf-8
```

Never commit database credentials or `.env` files to GitHub.

### 5. Prepare the Dataset

Download the DataCo Smart Supply Chain dataset from the source.

Place the required cleaned dataset at:

```text
data/processed/supply_chain_cleaned.csv
```

### 6. Set Up the MySQL Database

Execute the database creation, table creation, staging population, validation, and relationship scripts using MySQL Workbench.

Follow the SQL execution order documented in the repository.

### 7. Run the ETL Pipeline

```bash
python scripts/run_pipeline.py
```

### 8. Run Automated Tests

```bash
pytest tests/ -v
```

### 9. Open the Power BI Report

Open:

```text
dashboard/power_bi/SupplyChainIQ.pbix
```

Configure the MySQL connection when prompted.

---

## 🔍 Key Business Questions

SupplyChainIQ explores questions such as:

1. Which markets contribute the most to overall sales?
2. Which customer segments generate the highest revenue?
3. Which products and categories contribute most to sales?
4. Which products demonstrate stronger profitability?
5. How do actual shipping days compare with scheduled shipping days?
6. Which shipping modes have different delivery outcomes?
7. What is the distribution of order statuses?
8. Which geographical areas contribute most to sales?
9. How do discounts relate to profitability?

---

## 🔮 Future Enhancements

Potential future improvements include:

- Incremental ETL loading.
- Automated scheduled pipeline execution.
- Apache Airflow orchestration.
- Docker-based deployment.
- Cloud database integration.
- Data warehouse implementation.
- Advanced demand forecasting.
- Predictive late-delivery risk modelling.
- CI/CD integration.

---

## 👨‍💻 Author

**Yuvanesh J**

Electrical and Electronics Engineering Graduate | Python | SQL | Data Analytics | Business Intelligence

- GitHub: [yuva-19](https://github.com/yuva-19)
- LinkedIn: [Yuvanesh J](https://linkedin.com/in/yuvaneshj)

---

### SupplyChainIQ

**Turning Supply Chain Data into Business Intelligence.** 🚚📊