# Enterprise Expense & Reimbursement Analytics System

## Project Overview

An end-to-end enterprise data analytics project designed
to simulate an employee expense and reimbursement
management system.

The project integrates Python-based data engineering,
SQL Server data warehousing, financial analytics,
Excel reporting and interactive Power BI dashboards
to support data-driven financial decision-making.

## Executive Dashboard

![Executive Power BI Dashboard](powerbi/screenshots/executive_overview.png)

## Business Scenario

Northwind Global is a fictional multinational
organization operating across multiple departments
and geographical locations.

The finance department requires a centralized analytics
solution to monitor employee expenditure, evaluate
reimbursement efficiency, track departmental budgets,
identify policy violations and investigate suspicious
expense patterns.

## Dataset Configuration

| Parameter | Value |
|---|---|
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
|---|---|
| Python | Synthetic data generation and validation |
| NumPy | Numerical processing |
| Pandas | Data manipulation and exploratory analysis |
| Matplotlib | Data visualization |
| SQL Server | Data warehousing and business analytics |
| SQL Server Management Studio | Database development |
| Microsoft Excel | Financial reporting |
| Power Query | Data connectivity and preparation |
| Power BI | Interactive business intelligence |
| DAX | Advanced analytical calculations |
| Git and GitHub | Version control and documentation |
| VS Code | Development environment |

## End-to-End Data Architecture

The project follows the Medallion Architecture.

```mermaid
flowchart TD
    A[Python Synthetic Data Generation]
    B[Python Data Quality Validation]
    C[V2 CSV Dataset]
    D[Bronze Layer - Raw Ingestion]
    E[Bronze Data Quality Validation]
    F[Silver Layer - Cleaning and Transformation]
    G[Silver Validation]
    H[Gold Layer - Dimensional Warehouse]
    I[Advanced SQL Business Analytics]
    J[Excel Financial Reporting]
    K[Power BI Semantic Model]
    L[Advanced DAX Analytics]
    M[Interactive Power BI Dashboards]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
    H --> J
    H --> K
    K --> L
    L --> M
```

### Architecture Layers

| Layer | Responsibility |
|---|---|
| Bronze | Raw data ingestion, source preservation and validation |
| Silver | Data cleaning, standardization and relational integrity |
| Gold | Dimensional modeling, financial analytics and reporting |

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

Developed a reproducible Python-based synthetic data
generation pipeline with:

- Fixed random seed for reproducibility.
- Batch-based CSV generation.
- Realistic employee expense and reimbursement patterns.
- Departmental monthly budgets.
- Multi-currency expense transactions.
- Expense policy violation scenarios.
- Missing-value scenarios.
- Injected suspicious expense patterns.
- Dataset manifest for generated file tracking.

The pipeline generates 500,000 expense claims
and over one million total source records.

## Python Data Quality Validation

Implemented automated source data validation using Python.

| Metric | Result |
|---|---:|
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

Performed exploratory data analysis using Python
to identify spending patterns, reimbursement delays,
departmental budget performance and policy violations.

### Key Financial Metrics

| Metric | Result |
|---|---:|
| Total claimed expense | ₹143.81 crore |
| Approved reimbursement | ₹125.96 crore |
| Paid reimbursement | ₹125.85 crore |
| Outstanding reimbursement | ₹10.64 lakh |
| Total departmental budget | ₹125.20 crore |
| Net budget overspend | ₹75.35 lakh |
| Budget utilization | 100.60% |

### Key Operational Metrics

| Metric | Result |
|---|---:|
| Total claims | 500,000 |
| Approved claims | 467,093 |
| Rejected claims | 31,883 |
| Pending claims | 1,024 |
| Paid reimbursements | 466,702 |
| Awaiting payment | 391 |
| Approval rate | 93.42% |
| Rejection rate | 6.38% |
| Policy violations | 23,734 |
| Policy violation rate | 4.75% |
| Average approval time | 8.81 days |
| Average paid turnaround | 19.06 days |
| Median paid turnaround | 13 days |
| 95th percentile paid turnaround | 55 days |
| Department-months over budget | 179 |
| Injected anomaly labels | 2,500 |

### Annual Expense Trends

| Year | Claimed expenditure | Year-over-year growth |
|---|---:|---:|
| 2023 | ₹41.86 crore | N/A |
| 2024 | ₹47.83 crore | 14.26% |
| 2025 | ₹54.12 crore | 13.15% |

### Key Exploratory Findings

- Sales is the highest-spending department.
- Airfare is the highest-spending expense category.
- December 2025 is the peak expenditure month.
- Claimed expenditure increased throughout the
  three-year analysis period.
- Reimbursement delays remain an operational concern.
- Department-level budget overruns are more widespread
  than the enterprise-wide budget variance suggests.

## Bronze Layer Ingestion

Implemented an automated SQL Server ingestion pipeline
for loading validated CSV files into the Bronze layer.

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
|---|---:|
| CSV files loaded | 21 |
| Bronze tables | 9 |
| Total records loaded | 1,003,158 |
| Row count mismatches | 0 |
| Execution duration | 265.04 seconds |
| Throughput | 3,784.96 rows/second |
| Ingestion status | SUCCESS |

## Bronze Data Quality Validation

Implemented an automated SQL Server data quality
validation framework for the Bronze layer.

The framework validates:

- Source data completeness.
- Required fields and data types.
- Primary key uniqueness.
- Referential integrity.
- Expense policy compliance.
- Reimbursement consistency.
- Financial control totals.
- Synthetic anomaly label consistency.

Validation executions and individual check outcomes
are recorded in persistent audit tables.

SQL results are reconciled against the previously
validated Python exploratory data analysis reports.

### Bronze Validation Results

| Metric | Result |
|---|---:|
| Total validation checks | 101 |
| Passed | 101 |
| Failed | 0 |
| Success rate | 100% |
| Execution duration | 241.756 seconds |
| Financial reconciliation | PASS |
| Validation status | PASS |

## Silver Layer Transformation

Implemented an automated Bronze-to-Silver transformation
pipeline in SQL Server.

The Silver layer preserves all 1,003,158 source records
across nine structured relational tables.

### Key Features

- Explicit SQL data type conversion.
- Text normalization and whitespace removal.
- NULL handling and missing-value preservation.
- Primary and foreign key constraints.
- Composite primary keys.
- Business-rule check constraints.
- Derived analytical columns.
- Transaction-based data transformation.
- Duplicate-load prevention.
- Persistent audit logging.
- Automated post-transformation validation.
- Financial reconciliation with Python EDA.

### Silver Table Configuration

| Table | Records |
|---|---:|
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
|---|---:|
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
|---|---:|
| Total committed records | 1,003,158 |
| Validation checks | 79 |
| Passed | 79 |
| Failed | 0 |
| Success rate | 100% |
| Execution duration | 92.314 seconds |
| Financial reconciliation | PASS |
| Transformation status | SUCCESS |

## Gold Layer Dimensional Warehouse

Designed a dimensional data warehouse using a fact
constellation model with shared dimensions.

The Gold layer provides an analytical foundation
for SQL business analytics, Excel reporting
and Power BI dashboards.

### Dimensional Model

```mermaid
flowchart TD
    A[DimEmployee]
    B[DimDepartment]
    C[DimCategory]
    D[DimVendor]
    E[DimDate]
    F[FactExpense]
    G[FactBudget]

    A --> F
    B --> F
    C --> F
    D --> F
    E --> F
    B --> G
    E --> G
```

### Dimension Tables

| Table | Records |
|---|---:|
| dim_department | 10 |
| dim_category | 9 |
| dim_employee | 30,000 |
| dim_vendor | 2,001 |
| dim_date | 1,186 |

The vendor dimension includes an unknown member
to preserve claims with missing vendor information.

### Fact Tables

| Fact table | Grain | Records |
|---|---|---:|
| fact_expense | One row per expense claim | 500,000 |
| fact_budget | One row per department per month | 360 |

### Gold Warehouse Configuration

| Component | Result |
|---|---:|
| Dimension tables | 5 |
| Core fact tables | 2 |
| Core Gold tables | 7 |
| Primary keys | 7 |
| Foreign keys | 7 |
| Core Gold records | 533,566 |
| Original analytical views | 3 |
| Automated validation checks | 64 |

Additional reporting views and risk-screening
objects extend the original Gold warehouse.

### Key Features

- Star-schema-based dimensional modeling.
- Integer surrogate keys.
- Natural key preservation.
- Conformed date and department dimensions.
- Explicit fact-table granularity.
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
|---|---|
| gold.vw_kpi_summary | Enterprise financial and operational KPIs |
| gold.vw_monthly_expense | Monthly expense and reimbursement trends |
| gold.vw_department_month_budget | Departmental budget utilization and variance |

### Gold Transformation Results

| Metric | Result |
|---|---:|
| Total committed records | 533,566 |
| Validation checks | 64 |
| Passed | 64 |
| Failed | 0 |
| Execution duration | 87.618 seconds |
| Financial reconciliation | PASS |
| Transformation status | SUCCESS |

## Advanced SQL Business Analytics

Implemented advanced SQL analytics using
the validated Gold dimensional warehouse.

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

### Analytics Configuration

| Component | Value |
|---|---:|
| Expense claims analyzed | 500,000 |
| Business analysis queries | 19 |
| Independent SQL screening rules | 4 |
| Analytics validation checks | 31 |

Suspicious transaction candidates are identified
through independent SQL screening rules.

Synthetic anomaly labels are retained separately
for analytical evaluation.

## Excel Financial Reporting

Developed a refreshable Microsoft Excel financial
reporting solution connected to the SQL Server
Gold warehouse through Power Query.

### Reporting Features

- Automated SQL Server data connectivity.
- Department-month financial reporting.
- Annual expense analysis.
- Category-level expenditure analysis.
- Outstanding reimbursement aging.
- Interactive year and department filters.
- PivotTables and PivotCharts.
- KPI calculations using Excel formulas.
- Financial reconciliation controls.
- Refreshable analytical reports.

### Reporting Views

| View | Purpose |
|---|---|
| gold.vw_excel_department_month | Departmental financial and budget analysis |
| gold.vw_excel_category | Expense category analysis |
| gold.vw_excel_aging | Outstanding reimbursement aging |

### Reporting Granularity

| Reporting dataset | Records |
|---|---:|
| Department-month analysis | 360 |
| Category analysis | 9 |
| Aging analysis | 5 |
| Total imported reporting records | 374 |

Aggregated SQL reporting views reduce Excel memory
consumption by avoiding the unnecessary import
of all 500,000 individual expense claims.

### Excel Workbook

[Expense Financial Dashboard](excel/expense_financial_dashboard.xlsx)

## Power BI Semantic Model

Developed a Power BI semantic model connected
to the validated SQL Server Gold warehouse
using DirectQuery.

### Core Model Architecture

- Five dimension tables.
- Two core fact tables.
- Seven active one-to-many relationships.
- Shared department and date dimensions.
- Single-direction filter propagation.
- Dedicated date dimension.
- Explicit fact-table granularity.
- Hidden technical surrogate keys.

### Connectivity Mode

DirectQuery is used to execute analytical queries
against the underlying SQL Server warehouse.

This approach reduces imported model-data memory
requirements and enables database-backed reporting.

### Foundational DAX Measures

Implemented 20 reusable foundational DAX measures
covering:

- Claim volume.
- Claim approval performance.
- Claimed and approved expenditure.
- Paid reimbursements.
- Outstanding financial balances.
- Reimbursement efficiency.
- SLA compliance.
- Expense policy compliance.
- Budget utilization.
- Financial reconciliation.

### Semantic Model Preview

![Power BI Semantic Model](powerbi/screenshots/semantic_model.png)

## Advanced DAX Analytics

Implemented advanced analytical calculations
using the Power BI semantic model.

### DAX Techniques

- Row context and filter context.
- Context transition.
- CALCULATE and KEEPFILTERS.
- ALL, ALLSELECTED and REMOVEFILTERS.
- SUMX and AVERAGEX.
- Dynamic ranking using RANKX.
- TOPN analysis.
- Variables and conditional expressions.
- Percentage contribution.
- Dynamic financial presentation measures.

### Time Intelligence

- Month-to-date expenditure.
- Quarter-to-date expenditure.
- Year-to-date expenditure.
- Month-over-month growth.
- Year-over-year growth.
- Running totals.
- Rolling three-month averages.

### Business Analytics

- Department and category rankings.
- Pareto expenditure analysis.
- Vendor expenditure concentration.
- Departmental budget performance.
- Reimbursement SLA compliance.
- Outstanding reimbursement aging.
- Expense policy compliance.
- Financial reconciliation.

### Budget Scope Protection

Budget calculations are evaluated at the appropriate
department-month reporting granularity.

Guarded DAX measures prevent misleading comparisons
when filters operate at unsupported employee,
vendor, category or daily-date levels.

## Independent Transaction Risk Screening

The analytics solution incorporates independent
SQL-based suspicious transaction screening.

### SQL Screening Rules

- Exact duplicate expense matching.
- Near-duplicate expense matching.
- Cross-employee receipt matching.
- Split expense identification.

The Power BI risk-reporting design uses a materialized
SQL reporting fact for receipt-based screening results.

### Power BI Risk Measures

- Total risk-rule matches.
- Distinct suspicious candidate claims.
- Suspicious candidate rate.

Distinct candidate counts prevent double-counting
claims that satisfy multiple screening rules.

The screening process does not use injected synthetic
anomaly labels to generate independent candidates.

Flagged transactions represent investigation candidates
rather than confirmed fraudulent activity.

## Executive Power BI Dashboard

Developed a professional interactive executive
financial analytics dashboard using the validated
Power BI semantic model.

### Dashboard Features

- Portrait-oriented financial dashboard.
- Custom dark navy and teal theme.
- Executive financial KPI cards.
- Dynamic supporting KPI reference labels.
- Annual expenditure trend with shaded area.
- Interactive year and department slicers.
- Reset filters functionality.
- Reimbursement SLA progress bar.
- Departmental budget performance progress bar.
- Consistent typography and rounded visual panels.
- Controlled report interactions.

### Dashboard Design System

| Design element | Specification |
|---|---|
| Page layout | Portrait |
| Canvas dimensions | 1280 × 1640 px |
| Page background | #102632 |
| Visual background | #1C3947 |
| Primary accent | #42C6B0 |
| Warning color | #F0BC65 |
| SLA breach color | #BB7463 |
| Primary text | #F8FAFC |
| Secondary text | #ADC1CC |
| Font | Segoe UI |

### Executive Financial KPI Cards

| KPI | Result |
|---|---:|
| Claimed expenditure | ₹143.81 crore |
| Approved reimbursement | ₹125.96 crore |
| Outstanding reimbursement | ₹10.64 lakh |
| Budget utilization | 100.60% |

The KPI cards contain dynamic supporting labels for:

- Claim volume.
- Approval rate.
- Awaiting-payment count.
- Financial budget variance.

### Annual Expenditure Visualization

An interactive shaded line chart demonstrates
annual expenditure trends from 2023 to 2025.

The chart includes:

- Chronologically sorted years.
- Dynamic financial values.
- Circular markers.
- Numerical data labels.
- Transparent teal shaded area.

### Reimbursement SLA Panel

| Metric | Result |
|---|---:|
| SLA compliance rate | 90.34% |
| SLA breach rate | 9.66% |
| Paid within SLA | 421,626 |
| Paid beyond SLA | 45,076 |
| Total paid reimbursements | 466,702 |

The panel includes a dynamic progress bar showing
reimbursements completed within and beyond
the illustrative 30-day SLA threshold.

### Budget Performance Panel

| Metric | Result |
|---|---:|
| Department-months over budget | 179 |
| Department-months at or below budget | 181 |
| Total department-months | 360 |
| Over-budget percentage | 49.72% |
| At-or-below-budget percentage | 50.28% |

The budget panel uses a dynamic percentage-based
progress bar to communicate departmental
budget performance.

### Dashboard Preview

![Executive Overview](powerbi/screenshots/executive_overview.png)

### Power BI Report File

[Expense Analytics Report](powerbi/expense_analytics_dashboard.pbix)

The DirectQuery report requires access to a compatible
SQL Server database for interactive analysis.

## Financial Reconciliation

The project reconciles financial values across
Python, Bronze, Silver, Gold and reporting layers.

### Validated Financial Control Totals

| Financial metric | Amount (INR) |
|---|---:|
| Total claimed expense | 1,438,093,279.91 |
| Total approved reimbursement | 1,259,573,008.32 |
| Total paid reimbursement | 1,258,508,635.20 |
| Outstanding reimbursement | 1,064,373.12 |
| Total budget | 1,252,038,018.44 |
| Net budget variance | 7,534,989.88 |

The following financial reconciliation equation
is enforced:

```text
Approved Amount = Paid Amount + Outstanding Amount
```

Expected reconciliation difference:

```text
0.00 INR
```

## Expense Policy and Anomaly Analysis

The dataset incorporates realistic policy violation
and suspicious expense scenarios.

### Policy Compliance

| Metric | Count |
|---|---:|
| Policy violations | 23,734 |
| Missing vendor references | 5,009 |
| Missing receipt references | 14,879 |

### Synthetic Anomaly Patterns

| Pattern | Count |
|---|---:|
| Exact duplicate | 1,257 |
| Near duplicate | 464 |
| Cross-employee duplicate | 383 |
| Split expense | 396 |
| Total | 2,500 |

Synthetic anomaly labels are retained for analytical
evaluation instead of automatically removing
suspicious transactions.

## Key Business Insights

### 1. Increasing Enterprise Expenditure

Claimed expenditure increased from ₹41.86 crore
in 2023 to ₹54.12 crore in 2025.

Annual expenditure growth was 14.26% in 2024
and 13.15% in 2025.

### 2. Departmental Spending Concentration

Sales is the highest-spending department,
with claimed expenditure of approximately
₹50.41 crore.

It accounts for approximately 35.05%
of enterprise claimed expenditure.

### 3. Expense Category Concentration

Airfare is the highest-spending expense category,
with claimed expenditure of approximately
₹49.62 crore.

### 4. Budget Overspending

Enterprise budget utilization is approximately
100.60%, with approved expenditure exceeding
the planned budget by ₹75.35 lakh.

A total of 179 out of 360 department-months
exceeded their allocated budgets.

### 5. Reimbursement Delays

Although average paid reimbursement turnaround
is 19.06 days, approximately 9.66% of paid claims
exceeded the illustrative 30-day SLA.

### 6. Outstanding Financial Obligations

A total of 391 approved reimbursements remain
awaiting payment, representing an outstanding
financial obligation of ₹10.64 lakh.

### 7. Expense Policy Compliance

A total of 23,734 claims violate at least one
expense policy, representing approximately
4.75% of total claims.

## Performance Optimization

The project is designed to operate on an
8 GB RAM laptop using memory-conscious techniques.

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
- Yearly batch-based Gold fact loading.
- Lightweight analytical views.
- Materialized risk-screening results.

### Excel Optimization

- Aggregated reporting datasets.
- Power Query connectivity.
- Reduced imported row volume.
- Refreshable source-backed reports.
- Efficient worksheet formulas.

### Power BI Optimization

- DirectQuery connectivity.
- Single-direction relationships.
- Limited concurrent database queries.
- Disabled unnecessary background previews.
- Dedicated date dimension.
- Explicit DAX aggregation measures.
- Controlled iterator granularity.
- Native Power BI visualizations.
- Controlled visual interactions.
- Performance Analyzer diagnostics.

### Execution Benchmarks

| Operation | Records | Duration | Status |
|---|---:|---:|---|
| Bronze ingestion | 1,003,158 | 265.040 seconds | SUCCESS |
| Bronze validation | 1,003,158 | 241.756 seconds | PASS |
| Silver transformation | 1,003,158 | 92.314 seconds | SUCCESS |
| Gold transformation | 533,566 | 87.618 seconds | SUCCESS |

## Automated Validation Framework

### Verified Source and Warehouse Validation

| Validation stage | Checks | Passed | Failed |
|---|---:|---:|---:|
| Python source validation | 82 | 82 | 0 |
| Bronze SQL validation | 101 | 101 | 0 |
| Silver SQL validation | 79 | 79 | 0 |
| Gold SQL validation | 64 | 64 | 0 |
| Total | 326 | 326 | 0 |

### Additional Reporting Validation Suites

| Validation suite | Configured checks |
|---|---:|
| Advanced SQL analytics | 31 |
| Excel SQL reporting | 26 |
| Excel worksheet controls | 15 |
| Power BI foundational DAX | 20 |
| Advanced DAX analytics | 20 |
| Executive dashboard measures | 8 |

Additional validation suites support reconciliation
between SQL Server, Excel and Power BI.

Execution results should be documented alongside
their corresponding validation outputs.

## Business Questions

1. What is the total claimed expenditure?
2. Which departments spend the most?
3. What are the monthly and annual expenditure trends?
4. Which categories contribute the most expenditure?
5. What percentage of claims are approved or rejected?
6. What is the average reimbursement turnaround time?
7. How much approved reimbursement remains unpaid?
8. Which departments exceed their allocated budgets?
9. Which employees frequently violate expense policies?
10. Which transactions exhibit suspicious duplicate patterns?
11. Which vendors receive the highest expenditure?
12. How do reimbursement patterns change over time?
13. Which departments experience the highest delays?
14. How does approved expenditure compare with budgets?
15. Which business areas require financial investigation?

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
|   |-- reporting/
|   `-- validation/
|
|-- reports/
|   |-- data_quality_checks.csv
|   |-- data_quality_summary.json
|   |-- data_quality_overview.png
|   `-- eda/
|
|-- excel/
|   |-- expense_financial_dashboard.xlsx
|   `-- power_query/
|
|-- powerbi/
|   |-- expense_analytics.pbix
|   |
|   |-- dax/
|   |   |-- core_measures.dax
|   |   |-- advanced_measures.dax
|   |   |-- risk_measures.dax
|   |   |-- executive_measures.dax
|   |   |-- executive_layout_measures.dax
|   |   |-- validate_core_measures.dax
|   |   |-- validate_advanced_measures.dax
|   |   `-- validate_executive_measures.dax
|   |
|   |-- themes/
|   |   `-- northwind_finance.json
|   |
|   `-- screenshots/
|       |-- semantic_model.png
|       `-- executive_overview.png
|
|-- docs/
|   |-- bronze_data_quality.md
|   |-- silver_layer.md
|   |-- gold_layer.md
|   |-- business_analytics.md
|   |-- excel_reporting.md
|   |-- powerbi_semantic_model.md
|   |-- advanced_dax_analytics.md
|   `-- executive_dashboard.md
|
|-- .gitignore
|-- requirements.txt
`-- README.md
```

Generated datasets and the local Python virtual
environment are excluded from version control.

## Technical Documentation

| Documentation | Description |
|---|---|
| [Bronze Data Quality](docs/bronze_data_quality.md) | Automated Bronze validation framework |
| [Silver Layer](docs/silver_layer.md) | Data transformation and constraints |
| [Gold Layer](docs/gold_layer.md) | Dimensional warehouse architecture |
| [SQL Business Analytics](docs/business_analytics.md) | Advanced SQL analytical techniques |
| [Excel Reporting](docs/excel_reporting.md) | Refreshable Excel financial reporting |
| [Power BI Semantic Model](docs/powerbi_semantic_model.md) | DirectQuery and dimensional relationships |
| [Advanced DAX Analytics](docs/advanced_dax_analytics.md) | Analytical measures and calculations |
| [Executive Dashboard](docs/executive_dashboard.md) | Executive dashboard design and reporting |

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
| Silver layer transformation | Completed |
| Gold layer dimensional modeling | Completed |
| Advanced SQL business analytics | Completed |
| Excel financial reporting | Completed |
| Power BI semantic modeling | Completed |
| Foundational DAX development | Completed |
| Advanced DAX analytics | Completed |
| Executive Power BI dashboard | Completed |
| Department and budget dashboard | Upcoming |
| Reimbursement and SLA dashboard | Upcoming |
| Policy compliance and risk dashboard | Upcoming |
| Vendor and employee dashboard | Upcoming |
| Report navigation and drill-through | Upcoming |
| Final testing and documentation | Upcoming |
| Final business recommendations | Upcoming |

## Upcoming Dashboard Development

The remaining Power BI report pages will provide
more detailed financial and operational analysis.

### Department and Budget Analysis

- Actual versus planned expenditure.
- Departmental budget variance.
- Budget utilization heatmaps.
- Department rankings.
- Monthly overspending trends.

### Reimbursement and SLA Analysis

- Approval and payment turnaround.
- SLA compliance and breach analysis.
- Outstanding reimbursement aging.
- Departmental reimbursement performance.

### Policy Compliance and Risk Analysis

- Expense policy violation trends.
- Employee compliance analysis.
- Independent suspicious transaction candidates.
- Duplicate receipt screening.

### Vendor and Employee Analysis

- Vendor expenditure rankings.
- Vendor concentration analysis.
- Employee expenditure patterns.
- Departmental spending behavior.

## Future Enhancements

- Incremental data ingestion and transformation.
- Slowly changing dimensions.
- Historical attribute tracking.
- Automated pipeline scheduling.
- Advanced SQL query performance optimization.
- Enhanced anomaly detection and rule evaluation.
- Power BI drill-through functionality.
- Dynamic report tooltips.
- Automated business reporting.



## Disclaimer

This project uses entirely synthetic data for
educational, analytical and portfolio purposes.

Northwind Global is a fictional organization.
Business findings represent simulated scenarios.

Suspicious expense patterns are analytical
investigation candidates and do not constitute
evidence of fraudulent activity.