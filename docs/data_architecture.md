# Data Architecture

## Overview

The Enterprise Expense & Reimbursement Analytics
System follows a Medallion Architecture implemented
in Microsoft SQL Server.

## End-to-End Pipeline

```mermaid
flowchart TD
    A[Python V2 Data Generation] --> B[CSV Dataset]
    B --> C[Python Data Quality Validation]
    C --> D[Bronze Raw Ingestion]
    D --> E[Bronze Data Quality Validation]
    E --> F[Silver Cleaning and Transformation]
    F --> G[Gold Dimensional Warehouse]
    G --> H[Advanced SQL Analytics]
    G --> I[Excel Financial Reporting]
    G --> J[Power BI Semantic Model]
    J --> K[Executive Dashboard]
    D -.-> L[Audit Logging]
    E -.-> L
    F -.-> L
    G -.-> L
```

## Bronze Layer

- Raw CSV ingestion
- Source-to-target reconciliation
- Metadata-driven loading
- Persistent audit logging
- Duplicate load prevention

## Silver Layer

- Explicit data types
- Data cleaning and standardization
- Business rule transformations
- Referential integrity
- Constraint enforcement

## Gold Layer

- Dimensional modeling
- Expense and budget fact tables
- Conformed dimensions
- Financial control totals
- Analytical reporting

## Reporting Layer

The validated Gold warehouse supports advanced SQL
analytics, Excel reporting and an interactive
Power BI executive dashboard.
