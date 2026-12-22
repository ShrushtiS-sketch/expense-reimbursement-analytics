# Enterprise Expense & Reimbursement Analytics System

## Project Overview

An end-to-end data analytics project designed to simulate an enterprise employee expense and reimbursement management system.

The project analyzes employee spending, reimbursement performance, departmental budgets, policy compliance, vendor expenditure and suspicious expense patterns.

## Business Scenario

Northwind Global is a fictional multinational organization operating across multiple departments and locations.

The finance department requires a centralized analytics solution to monitor expenses, identify financial risks and improve reimbursement efficiency.

## Dataset Configuration

| Parameter | Value |
|---|---|
| Dataset version | V2 |
| Expense claims | 500,000 |
| Employees | 30,000 |
| Vendors | 2,000 |
| Departments | 10 |
| Expense categories | 9 |
| Locations | 8 |
| Analysis period | January 2023 – December 2025 |
| Reporting cutoff | March 31, 2026 |
| Reporting currency | INR |
| Total database records | 1,003,158 |

All data used in this project is synthetic.

## Technology Stack

- Python
- NumPy and Pandas
- Matplotlib
- SQL Server
- SQL Server Management Studio (SSMS)
- Microsoft Excel
- Power BI
- DAX
- Git and GitHub

## Data Architecture

The project follows the Medallion Architecture:

- **Bronze:** Raw data ingestion and data quality validation.
- **Silver:** Data cleaning, standardization and transformation.
- **Gold:** Dimensional data warehouse, analytical KPIs and business reporting.

## Project Objectives

- Build a scalable synthetic data generation pipeline.
- Implement automated SQL data ingestion.
- Perform comprehensive data quality validation.
- Design a dimensional data warehouse.
- Analyze financial performance and policy compliance.
- Identify suspicious expense patterns.
- Develop interactive Power BI dashboards.
- Create business-oriented Excel reports.

## Synthetic Data Generation

Developed a reproducible Python-based synthetic data generation pipeline with:

- Fixed random seed.
- Batch-based CSV generation.
- Realistic expense and reimbursement patterns.
- Departmental monthly budgets.
- Multi-currency expense transactions.
- Policy violation scenarios.
- Injected suspicious expense patterns.
- Dataset manifest for tracking generated files.

## Python Data Quality Validation

Implemented automated source data validation using Python.

- Total validation checks: 82
- Passed: 82
- Failed: 0
- Validation status: PASS

Validation covers data completeness, uniqueness, referential integrity, business rules and financial consistency.

## Exploratory Data Analysis

Performed exploratory data analysis using Python to identify spending patterns, reimbursement delays, budget performance and policy violations.

### Key Business Metrics

| Metric | Result |
|---|---:|
| Total claimed expense | ₹143.81 crore |
| Approved reimbursement | ₹125.96 crore |
| Paid reimbursement | ₹125.85 crore |
| Outstanding reimbursement | ₹10.64 lakh |
| Approval rate | 93.42% |
| Policy violation rate | 4.75% |
| Average paid turnaround | 19.06 days |
| Budget utilization | 100.60% |
| Department-months over budget | 179 |
| Injected anomaly labels | 2,500 |

## Bronze Layer Ingestion

Implemented an automated SQL Server ingestion pipeline for loading validated CSV files into the Bronze layer.

### Key Features

- Automated CSV ingestion using BULK INSERT.
- Metadata-driven ingestion.
- Source-to-target row count reconciliation.
- Persistent ingestion audit logging.
- Duplicate load prevention.
- SQL exception handling.
- Transaction management.

### Ingestion Results

| Metric | Result |
|---|---:|
| CSV files loaded | 21 |
| Bronze tables | 9 |
| Total records loaded | 1,003,158 |
| Row count mismatches | 0 |
| Execution duration | 265.04 seconds |
| Throughput | 3,784.96 rows/second |
| Ingestion status | SUCCESS |

## Bronze Data Quality Validation

Implemented an automated SQL Server data quality validation framework for the Bronze layer.

The framework validates:

- Source data completeness.
- Required fields and data types.
- Primary key uniqueness.
- Referential integrity.
- Expense policy compliance.
- Reimbursement consistency.
- Financial control totals.
- Synthetic anomaly label consistency.

SQL results are reconciled against the previously validated Python exploratory data analysis reports.

Validation executions and individual check outcomes are recorded in persistent audit tables.

## Performance Optimization

The project is designed for an 8 GB RAM laptop using memory-conscious processing techniques.

- Batch-based Python data generation.
- Efficient data types.
- SQL Server memory configuration.
- Query-level parallelism optimization.
- Typed temporary tables.
- Temporary indexing.
- Sequential validation stages.
- Minimal result-set processing.

## Business Questions

1. What is the total claimed expenditure?
2. Which departments spend the most?
3. What are the monthly and annual expense trends?
4. Which expense categories contribute the most expenditure?
5. What percentage of claims are approved or rejected?
6. What is the average reimbursement turnaround time?
7. How much approved reimbursement remains unpaid?
8. Which departments exceed their allocated budgets?
9. Which employees frequently violate expense policies?
10. Which transactions exhibit suspicious duplicate patterns?
11. Which vendors receive the highest expenditure?
12. How do spending and reimbursement patterns change over time?

## Project Status

| Milestone | Status |
|---|---|
| Project planning | Completed |
| Environment setup | Completed |
| Synthetic data generation | Completed |
| Python data quality validation | Completed |
| Exploratory data analysis | Completed |
| SQL database creation | Completed |
| Bronze layer ingestion | Completed |
| Bronze data quality validation | Completed |
| Silver layer transformation | Upcoming |
| Gold layer dimensional modeling | Upcoming |
| SQL business analytics | Upcoming |
| Excel reporting | Upcoming |
| Power BI dashboard | Upcoming |

## Author

Shrushti Surwade

## Disclaimer

This project uses entirely synthetic data for educational and portfolio purposes. Suspicious expense patterns represent analytical investigation candidates and do not constitute evidence of fraud.