# SupplyChainIQ — Business Requirements

## 1. Business Problem Statement

E-commerce supply chain operations generate large volumes of transactional data related to orders, customers, products, sales, profitability, and shipping.

Raw transactional data does not provide management with a clear understanding of business performance, product profitability, delivery efficiency, customer purchasing patterns, or operational inefficiencies.

SupplyChainIQ aims to transform raw transactional data into a structured relational database and analytical platform that supports data-driven business decisions.

## 2. Proposed Solution

The project will implement a database and analytics platform using MySQL and Python.

The system will ingest, clean, validate, transform, and load transactional data into a relational database. Advanced SQL queries and database features will then be used to analyze business performance and operational efficiency.

## 3. Stakeholders

- Business Management
- Sales Team
- Logistics and Operations Team
- Data Analysts
- Data Engineers
- Database Administrators

## 4. Functional Requirements

- FR-01: Import source transactional data.
- FR-02: Preserve raw data for traceability.
- FR-03: Identify and handle missing values.
- FR-04: Detect duplicate records.
- FR-05: Validate data types and business rules.
- FR-06: Organize data into relational tables.
- FR-07: Enforce keys, relationships and constraints.
- FR-08: Perform sales and revenue analysis.
- FR-09: Perform product profitability analysis.
- FR-10: Perform customer analysis.
- FR-11: Perform shipping and delivery performance analysis.
- FR-12: Create analytical views.
- FR-13: Implement stored procedures and triggers where appropriate.
- FR-14: Demonstrate transaction handling and rollback.
- FR-15: Evaluate indexes and query performance.
- FR-16: Implement database access control.
- FR-17: Test database integrity and analytical queries.

## 5. Non-Functional Requirements

- Reliability: Data loading should be dependable and validated.
- Integrity: Database constraints should maintain consistent relationships.
- Maintainability: Python and SQL code should be modular.
- Reproducibility: The ETL pipeline should be rerunnable.
- Performance: SQL query performance should be measured.
- Security: Users should receive appropriate database privileges.
- Scalability: The design should accommodate larger datasets.
- Documentation: Project implementation and results should be documented.

## 6. Project Scope

### In Scope

- Real-world dataset ingestion
- Data exploration and quality assessment
- Python ETL pipeline
- MySQL relational database design
- Advanced SQL analytics
- Stored procedures and triggers
- Transactions and error handling
- Views and user-defined functions
- Indexing and optimization
- Security and access control
- Testing and documentation

### Out of Scope

- Production e-commerce application
- Real payment processing
- Live courier tracking
- Real-time data streaming
- Cloud deployment
- Machine learning prediction models in the initial implementation

## 7. Analytical Objectives

### Sales

- Analyze revenue across products, categories and regions.
- Identify sales trends.
- Evaluate order volume and average order value.

### Profitability

- Identify high-profit and low-profit products.
- Analyze the relationship between discounts and profit.
- Compare profitability across categories and regions.

### Logistics

- Analyze shipping performance.
- Identify late-delivery patterns.
- Compare delivery performance across shipping modes and regions.

### Customers

- Identify high-value customers.
- Analyze order frequency and spending.
- Understand customer revenue distribution.

## 8. Key Performance Indicators

- Total Sales
- Total Profit
- Total Orders
- Average Order Value
- Profit Margin
- Late Delivery Rate
- Average Discount
- Sales by Region
- Profit by Product Category
- Customer Revenue Ranking

KPI definitions will be finalized after source dataset inspection.

## 9. Acceptance Criteria

The project will be considered complete when:

- The dataset is documented and inspected.
- Data quality issues are identified.
- The relational database schema is implemented.
- The ETL pipeline executes successfully.
- Data loading is validated.
- Analytical SQL queries are implemented.
- Stored procedures and triggers are tested.
- Transaction handling and rollback are demonstrated.
- Views and functions are validated.
- Query optimization is evaluated.
- Access control is tested.
- Documentation and GitHub repository are finalized.

## 10. Technology Stack

- MySQL 8
- Python
- Pandas
- NumPy
- SQLAlchemy
- Jupyter Notebook
- Git
- GitHub

## 11. Project Deliverables

- Relational database schema
- Data quality report
- Python ETL pipeline
- Advanced SQL query collection
- Database programming implementation
- Performance benchmark report
- Security and access-control implementation
- Business insights report
- Project documentation
