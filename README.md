# Enterprise Expense & Reimbursement Analytics System

An end-to-end enterprise financial analytics project
built using Python, SQL Server, Excel and Power BI,
following a Medallion Architecture.

## Project Overview

This project simulates an enterprise employee expense
and reimbursement management system.

It covers the complete analytics lifecycle, from
synthetic data generation and automated data ingestion
to data quality engineering, dimensional modeling,
financial analysis and executive reporting.

## Executive Dashboard

![Executive Dashboard](powerbi/screenshots/executive_overview.png)


## Business Scenario

Northwind Global is a fictional multinational
organization operating across multiple departments
and geographic locations.

The finance department requires a centralized
analytical solution to monitor employee expenditure,
reimbursement efficiency, budget utilization,
policy compliance and suspicious expense patterns.

## Dataset Configuration

| Parameter | Value |
|---|---:|
| Dataset version | V2 |
| Expense claims | 500,000 |
| Employees | 30,000 |
| Vendors | 2,000 |
| Departments | 10 |
| Expense categories | 9 |
| Locations | 8 |
| Source records | 1,003,158 |
| CSV files | 21 |
| Analysis period | 2023–2025 |
| Reporting cutoff | March 31, 2026 |
| Reporting currency | INR |

All data used in this project is synthetic.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data generation and automation |
| NumPy | Numerical processing |
| Pandas | Data validation and analytics |
| Matplotlib | Exploratory data visualization |
| SQL Server | Data warehouse and transformations |
| SSMS | Database development and execution analysis |
| Excel | Financial reporting |
| Power Query | Data connectivity and preparation |
| Power BI | Interactive executive reporting |
| DAX | Analytical measures and KPIs |
| Git and GitHub | Version control and documentation |

## Data Architecture

```mermaid
flowchart TD
    A[Python Synthetic Dataset] --> B[Source Data Validation]
    B --> C[Bronze Layer]
    C --> D[Silver Layer]
    D --> E[Gold Dimensional Warehouse]
    E --> F[Advanced SQL Business Analytics]
    E --> G[Excel Financial Reporting]
    E --> H[Power BI Executive Dashboard]
```

The project follows a Medallion Architecture:

- Bronze: Raw data ingestion and validation.
- Silver: Data cleaning and standardization.
- Gold: Dimensional modeling and analytical reporting.

See [Data Warehouse Architecture](docs/data_warehouse_architecture.md)
for further details.


## Synthetic Data Generation

Developed a reproducible Python-based generator
with:

- Fixed random seed.
- Batch-based CSV generation.
- Employee and vendor master data.
- Multi-currency expense transactions.
- Departmental monthly budgets.
- Realistic reimbursement patterns.
- Policy violation scenarios.
- Injected suspicious transaction patterns.
- Dataset manifest.

## Data Quality Engineering

Implemented automated validation across the
Python source and SQL warehouse layers.

Validation includes:

- Source completeness.
- Data type validation.
- Key uniqueness.
- Referential integrity.
- Business rule validation.
- Financial control totals.
- Reimbursement consistency.
- Source-to-target reconciliation.

| Validation Stage | Result |
|---|---|
| Python data quality | 82/82 passed |
| Bronze data quality | 101/101 passed |
| Silver transformation | Completed |
| Gold warehouse validation | Completed |

## Bronze Layer

Developed automated SQL Server ingestion using:

- BULK INSERT.
- Metadata-driven ingestion.
- Persistent audit logging.
- Row count reconciliation.
- Duplicate load prevention.
- Transaction management.
- Exception handling.

### Ingestion Results

| Metric | Result |
|---|---:|
| CSV files loaded | 21 |
| Bronze tables | 9 |
| Records loaded | 1,003,158 |
| Row count mismatches | 0 |
| Execution duration | 265.04 seconds |
| Throughput | 3,784.96 rows/second |
| Status | SUCCESS |

## Silver Layer

Implemented automated Bronze-to-Silver
transformations including:

- Data type standardization.
- Data cleaning.
- Constraint enforcement.
- Business rule transformations.
- Referential integrity.
- Transformation audit logging.

## Gold Dimensional Warehouse

Designed a dimensional warehouse containing:

### Dimensions

- Employee
- Department
- Category
- Vendor
- Date

### Fact Tables

- Expense fact: One row per claim.
- Budget fact: One row per department-month.

See [Dimensional Model](docs/dimensional_model.md).

## Advanced SQL Business Analytics

Implemented:

- Common table expressions.
- Subqueries.
- Window functions.
- Conditional aggregation.
- Department and category rankings.
- Running totals and rolling averages.
- Month-over-month and year-over-year growth.
- Pareto analysis.
- Budget variance analysis.
- Reimbursement SLA analysis.
- Outstanding payment analysis.
- Employee policy compliance.
- Independent suspicious transaction screening.

## Key Business Metrics

| Metric | Result |
|---|---:|
| Total expense claims | 500,000 |
| Total claimed expenditure | ₹143.81 crore |
| Approved reimbursement | ₹125.96 crore |
| Paid reimbursement | ₹125.85 crore |
| Outstanding reimbursement | ₹10.64 lakh |
| Approval rate | 93.42% |
| Policy violation rate | 4.75% |
| Reimbursement SLA compliance | 90.34% |
| Average paid turnaround | 19.06 days |
| Budget utilization | 100.60% |
| Net budget overspend | ₹75.35 lakh |
| Department-months over budget | 179 of 360 |
| Injected anomaly labels | 2,500 |

## Key Business Insights

- Claimed expenditure increased by approximately
  29.28% between 2023 and 2025.

- Sales was the highest-spending department,
  accounting for approximately ₹50.41 crore.

- Airfare was the highest-spending expense category,
  accounting for approximately ₹49.62 crore.

- 45,076 paid reimbursements exceeded the
  30-day analytical SLA.

- Approximately 49.72% of department-month
  combinations exceeded their budgets.

- 391 approved reimbursements remained unpaid
  at the reporting cutoff.

See [Business Insights](docs/business_insights.md)
for detailed recommendations.

## Excel Financial Reporting

Developed an Excel-based financial reporting
solution connected to SQL Server.

The solution includes:

- Financial KPI reporting.
- Departmental expense analysis.
- Budget utilization.
- Reimbursement aging analysis.
- PivotTables.
- Interactive dashboard visualizations.

![Excel Financial Dashboard](excel/screenshots/financial_dashboard.png)

### Power BI Semantic Model

![Power BI Semantic Model](powerbi/screenshots/semantic_model.png)

### Model Validation

![Model Validation](powerbi/screenshots/model_validation.png)


## Power BI Executive Dashboard

Developed an interactive executive dashboard using
a dimensional semantic model and DAX.

### Dashboard Features

- Claimed expenditure.
- Approved reimbursement.
- Outstanding reimbursement.
- Budget utilization.
- Annual expenditure trends.
- SLA compliance.
- Department-month budget performance.
- Interactive year and department slicers.
- Reset filter functionality.

### Semantic Modeling

- Fact and dimension tables.
- One-to-many relationships.
- Shared date and department dimensions.
- Reusable DAX measures.
- Safe budget aggregation.
- DirectQuery connectivity.

## Performance Optimization

Designed for an 8 GB RAM laptop using:

- Batch-based Python processing.
- Efficient SQL data types.
- Sequential loading and validation.
- Targeted indexing.
- SQL query execution plan analysis.
- Memory-conscious SQL processing.
- DirectQuery connectivity.
- Reusable analytical measures.

## Repository Structure

- `python/` — Data generation, validation and EDA.
- `sql/` — Database setup, ingestion, transformations,
  dimensional modeling and analytics.
- `reports/` — Data quality and analytical outputs.
- `excel/` — Financial reporting workbook.
- `powerbi/` — Power BI report and DAX calculations.
- `docs/` — Architecture and project documentation.

## Reproducing the Project

1. Clone the repository.
2. Install the required Python dependencies.
3. Generate the synthetic V2 dataset.
4. Execute the Python validation scripts.
5. Create the SQL Server database and schemas.
6. Execute the Bronze ingestion pipeline.
7. Validate and transform Bronze data into Silver.
8. Populate and validate the Gold warehouse.
9. Execute the advanced SQL analytics scripts.
10. Configure the Excel and Power BI data connections.

The raw dataset is excluded from GitHub to reduce
repository size and can be regenerated using the
provided Python scripts.

The Power BI report uses DirectQuery against a local
SQL Server database. The connection must be updated
when running the report on another computer.

## Project Documentation

## Project Documentation

### Data Preparation and Validation

- [Data Dictionary](docs/data_dictionary.md)
- [Synthetic Data Generation](docs/data_generation.md)
- [Data Quality Validation](docs/data_quality.md)
- [Exploratory Data Analysis](docs/exploratory_data_analysis.md)

### Data Warehouse

- [Data Warehouse Architecture](docs/data_warehouse_architecture.md)
- [Silver Layer](docs/silver_layer.md)
- [Gold Layer](docs/gold_layer.md)
- [Dimensional Model](docs/dimensional_model.md)

### Analytics and Reporting

- [KPI Definitions](docs/kpi_definitions.md)
- [Business Insights](docs/business_insights.md)
- [Excel Financial Reporting](docs/excel_reporting.md)
- [Power BI Semantic Model](docs/powerbi_semantic_model.md)
- [Executive Dashboard](docs/executive_dashboard.md)

### Final Validation

- [End-to-End Project Validation](docs/project_validation.md)

## Project Status

| Milestone | Status |
|---|---|
| Synthetic data generation | Completed |
| Python data quality validation | Completed |
| Exploratory data analysis | Completed |
| SQL database creation | Completed |
| Bronze ingestion | Completed |
| Bronze quality validation | Completed |
| Silver transformation | Completed |
| Gold dimensional modeling | Completed |
| Advanced SQL analytics | Completed |
| Excel financial reporting | Completed |
| Power BI semantic modeling | Completed |
| DAX calculations | Completed |
| Executive dashboard | Completed |

## Author

**Shrushti Surwade**

## Disclaimer

This project uses entirely synthetic data for
educational and portfolio purposes.

Suspicious expense patterns represent analytical
investigation candidates and do not establish fraud.
