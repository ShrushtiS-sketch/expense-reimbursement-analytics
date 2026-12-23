# Enterprise Expense & Reimbursement Analytics System

## Project Overview

An end-to-end enterprise data analytics project designed to simulate an employee expense and reimbursement management system.

The project integrates Python-based data engineering, SQL Server data warehousing, financial analytics, Excel reporting and Power BI visualization to support data-driven financial decision-making.

## Business Scenario

Northwind Global is a fictional multinational organization operating across multiple departments and geographical locations.

The finance department requires a centralized analytics solution to monitor employee expenditure, evaluate reimbursement efficiency, track departmental budgets, identify policy violations and investigate suspicious expense patterns.

## Dataset Configuration

| Parameter | Value |
| --- | --- |
| Dataset version | V2 |
| Expense claims | 500,000 |
| Employees | 30,000 |
| Reimbursements | 467,093 |
| Vendors | 2,000 |
| Departments | 10 |
| Expense categories | 9 |
| Locations | 8 |
| Monthly budget records | 360 |
| Synthetic anomaly labels | 2,500 |
| Analysis period | January 2023 – December 2025 |
| Reporting cutoff | March 31, 2026 |
| Reporting currency | INR |
| Source CSV files | 21 |
| Total source records | 1,003,158 |

All data used in this project is synthetic.

## Technology Stack

| Technology | Purpose |
| --- | --- |
| Python | Synthetic data generation and validation |
| NumPy | Numerical processing |
| Pandas | Data manipulation and exploratory analysis |
| Matplotlib | Data visualization |
| SQL Server | Data warehousing and business analytics |
| SQL Server Management Studio | Database development and administration |
| Microsoft Excel | Financial reporting |
| Power BI | Interactive business intelligence dashboards |
| DAX | Analytical measures and calculations |
| Git and GitHub | Version control and project documentation |

## Data Architecture

The project follows the Medallion Architecture.

```text
Synthetic Data Generation
          |
          v
    Python Validation
          |
          v
      CSV Dataset
          |
          v
     BRONZE LAYER
     Raw Ingestion
          |
          v
    Data Quality Gate
          |
          v
      SILVER LAYER
 Cleaning and Transformation
          |
          v
    Data Quality Gate
          |
          v
       GOLD LAYER
  Dimensional Data Warehouse
          |
          v
     Business Analytics
          |
    +-----+-----+
    |           |
  Excel      Power BI
 Reporting   Dashboards
```

### Architecture Layers

| Layer | Responsibility |
| --- | --- |
| Bronze | Raw data ingestion, source preservation and validation |
| Silver | Data cleaning, standardization, transformation and relational integrity |
| Gold | Dimensional modeling, analytical KPIs and business reporting |

## Project Objectives

- Build a reproducible synthetic data generation pipeline.
- Implement automated SQL Server data ingestion.
- Develop comprehensive data quality validation frameworks.
- Implement Medallion Architecture.
- Design a dimensional data warehouse.
- Analyze financial performance and policy compliance.
- Evaluate reimbursement efficiency.
- Monitor departmental budget utilization.
- Identify suspicious expense patterns.
- Optimize processing for limited hardware resources.
- Develop interactive Power BI dashboards.
- Create business-oriented Excel reports.

## Synthetic Data Generation

Developed a reproducible Python-based synthetic data generation pipeline with:

- Fixed random seed for reproducibility.
- Batch-based CSV generation.
- Realistic employee expense and reimbursement patterns.
- Departmental monthly budgets.
- Multi-currency expense transactions.
- Expense policy violation scenarios.
- Missing-value scenarios.
- Injected suspicious expense patterns.
- Dataset manifest for generated file tracking.

The pipeline generates 500,000 expense claims and over one million total source records.

## Python Data Quality Validation

Implemented automated source data validation using Python.

| Metric | Result |
| --- | --- |
| Total validation checks | 82 |
| Passed | 82 |
| Failed | 0 |
| Success rate | 100% |
| Validation status | PASS |

Validation covers:

- Data completeness.
- Data type validity.
- Primary key uniqueness.
- Referential integrity.
- Date consistency.
- Business-rule validation.
- Financial reconciliation.
- Synthetic anomaly consistency.

## Exploratory Data Analysis

Performed exploratory data analysis using Python to identify spending patterns, reimbursement delays, departmental budget performance and policy violations.

### Key Business Metrics

| Metric | Result |
| --- | --- |
| Total claimed expense | ₹143.81 crore |
| Approved reimbursement | ₹125.96 crore |
| Paid reimbursement | ₹125.85 crore |
| Outstanding reimbursement | ₹10.64 lakh |
| Total departmental budget | ₹125.20 crore |
| Approval rate | 93.42% |
| Policy violation rate | 4.75% |
| Average approval time | 8.81 days |
| Average paid turnaround | 19.06 days |
| Budget utilization | 100.60% |
| Department-months over budget | 179 |
| Injected anomaly labels | 2,500 |

### Annual Expense Trends

| Year | Claimed expenditure | Year-over-year growth |
| --- | --- | --- |
| 2023 | ₹41.86 crore | — |
| 2024 | ₹47.83 crore | 14.26% |
| 2025 | ₹54.12 crore | 13.15% |

### Key Business Insights

- Sales is the highest-spending department, accounting for approximately 35.05% of total claimed expenditure.
- Airfare is the largest expense category, contributing approximately 34.50% of total expenditure.
- Approved reimbursement amounts exceeded the total allocated budget by approximately ₹75.35 lakh.
- A total of 391 approved reimbursements remain unpaid as of the reporting cutoff.
- Approximately 49.72% of department-months exceeded their allocated budgets.
- Claimed expenditure increased consistently throughout the three-year analysis period.

## Bronze Layer Ingestion

Implemented an automated SQL Server ingestion pipeline for loading validated CSV files into the Bronze layer.

### Key Features

- Automated CSV ingestion using BULK INSERT.
- Metadata-driven ingestion.
- Source-to-target row count reconciliation.
- Persistent ingestion audit logging.
- Duplicate-load prevention.
- SQL exception handling.
- Transaction management.

### Ingestion Results

| Metric | Result |
| --- | --- |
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

SQL results are reconciled against previously validated Python exploratory data analysis reports.

Validation executions and individual check outcomes are recorded in persistent audit tables.

### Bronze Validation Results

| Metric | Result |
| --- | --- |
| Total validation checks | 101 |
| Passed | 101 |
| Failed | 0 |
| Success rate | 100% |
| Execution duration | 241.756 seconds |
| Financial reconciliation | PASS |
| Validation status | PASS |

## Silver Layer Transformation

Implemented an automated Bronze-to-Silver transformation pipeline in SQL Server.

The Silver layer preserves all 1,003,158 source records across nine structured relational tables.

### Key Features

- Explicit SQL data type conversion.
- Text normalization and whitespace removal.
- NULL handling and missing-value preservation.
- Primary and foreign key constraints.
- Composite primary keys.
- Business-rule check constraints.
- Unique constraints.
- Derived analytical columns.
- Transaction-based data transformation.
- Duplicate-load prevention.
- Persistent audit logging.
- Automated post-transformation validation.
- Financial reconciliation with Python EDA.

### Silver Table Configuration

| Table | Records |
| --- | --- |
| departments | 10 |
| categories | 9 |
| employees | 30,000 |
| vendors | 2,000 |
| dates | 1,186 |
| budgets | 360 |
| claims | 500,000 |
| reimbursements | 467,093 |
| anomaly_labels | 2,500 |
| Total | 1,003,158 |

### Silver Database Design

| Component | Count |
| --- | --- |
| Primary keys | 9 |
| Foreign keys | 12 |
| Check constraints | 16 |
| Additional unique constraints | 1 |
| Computed columns | 6 |
| Analytical views | 1 |

### Derived Analytical Columns

- Expense month.
- Submission lag days.
- Approval days.
- Payment lag days.
- Outstanding amount.
- Budget month.

### Silver Transformation Results

| Metric | Result |
| --- | --- |
| Total committed records | 1,003,158 |
| Validation checks | 79 |
| Passed | 79 |
| Failed | 0 |
| Success rate | 100% |
| Execution duration | 92.314 seconds |
| Financial reconciliation | PASS |
| Transformation status | SUCCESS |

## Gold Layer Dimensional Warehouse

Designed a dimensional data warehouse using a fact constellation model with shared dimensions.

The Gold layer provides an analytical foundation for SQL business analytics, Excel reporting and Power BI dashboards.

### Dimensional Model

```text
dim_employee ----+
                 |
dim_category ----+
                 |
dim_vendor ------+---- fact_expense
                 |           |
dim_department --+           |
       |                     |
       |                     |
       +---- fact_budget     |
                 |           |
dim_date --------+-----------+
```

### Dimension Tables

| Table | Records |
| --- | --- |
| dim_department | 10 |
| dim_category | 9 |
| dim_employee | 30,000 |
| dim_vendor | 2,001 |
| dim_date | 1,186 |

The vendor dimension includes an unknown member to preserve claims with missing vendor information.

### Fact Tables

| Fact table | Grain | Records |
| --- | --- | --- |
| fact_expense | One row per expense claim | 500,000 |
| fact_budget | One row per department per month | 360 |

### Gold Warehouse Configuration

| Component | Result |
| --- | --- |
| Dimension tables | 5 |
| Fact tables | 2 |
| Total Gold tables | 7 |
| Primary keys | 7 |
| Foreign keys | 7 |
| Total Gold records | 533,566 |
| Analytical views | 3 |
| Automated validation checks | 64 |

### Key Features

- Star-schema-based dimensional modeling.
- Integer surrogate keys.
- Natural key preservation.
- Conformed date and department dimensions.
- Explicit fact-table grain.
- Unknown vendor dimension member.
- Claim-level expense and reimbursement modeling.
- Department-month budget modeling.
- Yearly batch-based fact loading.
- Automated Silver-to-Gold transformation.
- Transaction management and rollback.
- Duplicate-load prevention.
- Persistent transformation audit logging.
- Automated financial reconciliation.

### Analytical Reporting Views

| View | Purpose |
| --- | --- |
| gold.vw_kpi_summary | Enterprise-wide financial and operational KPIs |
| gold.vw_monthly_expense | Monthly expense and reimbursement trends |
| gold.vw_department_month_budget | Departmental budget utilization and variance analysis |

### Gold Transformation Results

| Metric | Result |
| --- | --- |
| Gold load run ID | 1 |
| Silver source run ID | 1 |
| Total committed records | 533,566 |
| Validation checks | 64 |
| Passed | 64 |
| Failed | 0 |
| Execution duration | 87.618 seconds |
| Financial reconciliation | PASS |
| Transformation status | SUCCESS |

## Advanced SQL Business Analytics

Implemented advanced SQL analytics using the validated Gold dimensional warehouse.

### Analytical Techniques

- Common table expressions.
- Correlated and non-correlated subqueries.
- Window functions.
- Department and category rankings.
- Running totals.
- Rolling averages.
- Month-over-month growth.
- Year-over-year growth.
- Pareto analysis.
- Conditional aggregation.

### Business Analysis

- Enterprise financial performance.
- Departmental expenditure analysis.
- Vendor expenditure analysis.
- Reimbursement SLA performance.
- Outstanding reimbursement aging.
- Budget variance analysis.
- Employee policy compliance.
- Independent suspicious transaction screening.

### Performance Optimization

- Actual SQL execution plan analysis.
- SARGable query predicates.
- Logical read and execution time benchmarking.
- Evaluation of targeted covering indexes.
- Memory-conscious analytical processing.

Analytical outputs are reconciled against previously validated financial control totals.

Suspicious transaction candidates are identified through independent SQL rules and evaluated against synthetic labels after screening.

### Analytics Configuration

| Component | Value |
| --- | --- |
| Expense claims analyzed | 500,000 |
| Business analysis queries | 19 |
| Independent screening rules | 4 |
| Analytics validation checks | 31 (execution results pending confirmation) |

The reimbursement SLA exercise uses an illustrative 30-calendar-day target. Detection results, label coverage and query-performance measurements will be documented after local verification. The optional covering index is evaluated before retention.

## Excel Financial Reporting

Developed a refreshable Excel financial reporting
solution connected to the SQL Server Gold warehouse.

The workbook uses summarized reporting views
to minimize memory consumption while preserving
financial control totals.

### Key Features

- SQL Server and Power Query integration.
- Dynamic financial KPI calculations.
- SUMIFS, COUNTIFS and XLOOKUP.
- PivotTables and PivotCharts.
- Interactive slicers and dropdown filters.
- Departmental budget variance reporting.
- Reimbursement aging analysis.
- Conditional formatting.
- Excel-to-SQL financial reconciliation.

The reporting solution imports 374 summarized
records instead of the full 500,000-claim dataset.

## Power BI Semantic Model

Developed a Power BI semantic model connected
to the validated SQL Server Gold warehouse
using DirectQuery.

### Model Architecture

- Five dimension tables.
- Two fact tables.
- Seven active one-to-many relationships.
- Shared department and date dimensions.
- Single-direction filter propagation.
- Dedicated date dimension.
- Explicit fact table granularity.

### Foundational DAX Measures

Implemented 20 reusable DAX measures covering
financial performance, claim approval,
reimbursement efficiency, outstanding balances,
policy compliance and budget utilization.

### Data Validation

Power BI results are to be reconciled against
previously validated Python EDA reports
and SQL Server financial control totals. Final validation is pending confirmation.

### Performance Optimization

- DirectQuery connectivity.
- Memory-conscious model configuration.
- Reduced concurrent database queries.
- Query reduction.
- Power BI Performance Analyzer.
- Optimized dimensional relationships.

### Semantic Model

![Power BI Semantic Model](powerbi/screenshots/semantic_model.png)
## Advanced DAX Analytics

Implemented advanced analytical calculations
using the validated Power BI semantic model.

### DAX Techniques

- Row context and filter context.
- Context transition.
- Advanced filter manipulation.
- Iterator functions.
- Dynamic rankings.
- Percentage contribution.
- Conditional measures.

### Time Intelligence

- MTD, QTD and YTD expenditure.
- Month-over-month and year-over-year growth.
- Running totals.
- Rolling averages.

### Business Analytics

- Department and category rankings.
- Pareto analysis.
- Vendor expenditure concentration.
- Departmental budget performance.
- Reimbursement SLA compliance.
- Outstanding reimbursement aging.
- Expense policy compliance.

### Risk Screening

Independent receipt-based screening rules
are executed in SQL Server and analyzed
through Power BI DAX measures.

### Validation and Performance

Analytical calculations are reconciled
against validated Python and SQL results.

The model uses memory-conscious DirectQuery
configuration and performance benchmarking.

## Financial Reconciliation

The project reconciles financial values across Python, Bronze, Silver and Gold, with corresponding advanced SQL analytics validation controls.

| Financial metric | Validated amount (INR) |
| --- | --- |
| Total claimed expense | 1,438,093,279.91 |
| Total approved reimbursement | 1,259,573,008.32 |
| Total paid reimbursement | 1,258,508,635.20 |
| Outstanding reimbursement | 1,064,373.12 |
| Total budget | 1,252,038,018.44 |

The following financial reconciliation equation is enforced:

```text
Approved Amount = Paid Amount + Outstanding Amount
```

Expected reconciliation difference:

```text
0.00 INR
```

## Expense Policy and Anomaly Analysis

The dataset incorporates realistic policy violation and suspicious expense scenarios.

### Policy Compliance

| Metric | Count |
| --- | --- |
| Policy violations | 23,734 |
| Missing vendor references | 5,009 |
| Missing receipt references | 14,879 |

### Synthetic Anomaly Patterns

| Pattern | Count |
| --- | --- |
| Exact duplicate | 1,257 |
| Near duplicate | 464 |
| Cross-employee duplicate | 383 |
| Split expense | 396 |
| Total | 2,500 |

Synthetic anomaly labels are retained for analytical evaluation and investigation rather than automatically removing suspicious transactions.

## Performance Optimization

The project is designed to operate on an 8 GB RAM laptop using memory-conscious processing techniques.

### Python Optimization

- Batch-based synthetic data generation.
- Efficient numerical data types.
- Memory-conscious data processing.
- Controlled dataset size.

### SQL Server Optimization

- Configured SQL Server memory limits.
- Query-level parallelism optimization.
- Typed temporary tables.
- Temporary indexing.
- Sequential validation stages.
- Explicit column projections.
- Integer surrogate keys.
- Clustered primary keys.
- Minimal necessary indexes.
- Non-persisted computed columns.
- Yearly batch-based Gold fact loading.
- Lightweight analytical views.
- Minimal result-set processing.

### Execution Benchmarks

| Operation | Records | Execution duration | Status |
| --- | --- | --- | --- |
| Bronze ingestion | 1,003,158 | 265.040 seconds | SUCCESS |
| Bronze validation | 1,003,158 | 241.756 seconds | PASS |
| Silver transformation | 1,003,158 | 92.314 seconds | SUCCESS |
| Gold transformation | 533,566 | 87.618 seconds | SUCCESS |

## Automated Validation Summary

| Validation stage | Checks | Passed | Failed |
| --- | --- | --- | --- |
| Python source validation | 82 | 82 | 0 |
| Bronze SQL validation | 101 | 101 | 0 |
| Silver SQL validation | 79 | 79 | 0 |
| Gold SQL validation | 64 | 64 | 0 |
| Advanced SQL analytics validation | 31 | Pending confirmation | Pending confirmation |

A total of 326 automated validation checks have passed across the verified source and warehouse stages. An additional 31 analytics checks are awaiting result confirmation.

## Business Questions

- What is the total claimed expenditure?
- Which departments spend the most?
- What are the monthly and annual expense trends?
- Which expense categories contribute the most expenditure?
- What percentage of claims are approved or rejected?
- What is the average reimbursement turnaround time?
- How much approved reimbursement remains unpaid?
- Which departments exceed their allocated budgets?
- Which employees frequently violate expense policies?
- Which transactions exhibit suspicious duplicate patterns?
- Which vendors receive the highest expenditure?
- How do spending and reimbursement patterns change over time?
- Which departments experience the highest reimbursement delays?
- How does approved expenditure compare with planned budgets?
- Which business areas require further financial investigation?

## Project Structure

```text
ExpenseProject/
|
|-- data/
|   `-- final/
|
|-- python/
|
|-- sql/
|   |-- audit/
|   |-- silver/
|   |-- gold/
|   |-- analytics/
|   |-- performance/
|   `-- validation/
|
|-- reports/
|   `-- eda/
|
|-- docs/
|   |-- bronze_data_quality.md
|   |-- silver_layer.md
|   |-- gold_layer.md
|   `-- business_analytics.md
|
|-- .gitignore
|-- requirements.txt
`-- README.md
```

Generated datasets and the local Python virtual environment are excluded from version control.

## Project Status

| Milestone | Status |
| --- | --- |
| Project planning | Completed |
| Environment setup | Completed |
| Synthetic data generation | Completed |
| Python data quality validation | Completed |
| Exploratory data analysis | Completed |
| SQL database creation | Completed |
| Bronze layer ingestion | Completed |
| Bronze data quality validation | Completed |
| Silver layer transformation | Completed |
| Gold layer dimensional modeling | Completed |
| Advanced SQL business analytics | Completed |
| Excel reporting | Completed |
| Power BI semantic modeling | Pending validation |
| Advanced DAX analytics | Upcoming |
| Executive Power BI dashboard | Upcoming |
| Detailed analytical dashboards | Upcoming |
| Final business recommendations | Upcoming |

## Future Enhancements

- Incremental data ingestion and transformation.
- Slowly changing dimensions and historical attribute tracking.
- Automated pipeline scheduling.
- Advanced SQL query performance optimization.
- Enhanced anomaly screening and evaluation of rule coverage.
- Power BI drill-through and detailed financial analysis.
- Automated business reporting.

## Author

Shrushti Surwade

## Disclaimer

This project uses entirely synthetic data for educational, analytical and portfolio purposes.

Northwind Global is a fictional organization. Business findings represent simulated scenarios, and suspicious expense patterns are analytical investigation candidates rather than evidence of fraud.
