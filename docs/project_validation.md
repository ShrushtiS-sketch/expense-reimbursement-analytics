# End-to-End Project Validation

## Overview

The Enterprise Expense & Reimbursement Analytics
System uses a validated synthetic V2 dataset
containing 500,000 expense claims.

The project follows a Bronze, Silver and Gold
Medallion Architecture implemented in SQL Server.

## Dataset Configuration

- Expense claims: 500,000
- Employees: 30,000
- Vendors: 2,000
- Departments: 10
- Expense categories: 9
- Source database records: 1,003,158
- Reporting cutoff: March 31, 2026
- Reporting currency: INR

## Data Quality Validation

The validation framework includes:

- Python source data quality checks.
- Bronze ingestion reconciliation.
- Bronze SQL data quality validation.
- Silver transformation validation.
- Gold warehouse reconciliation.
- Cross-platform financial reconciliation.

## Financial Control Totals

| Metric | Validated baseline |
|---|---:|
| Total claims | 500,000 |
| Approved claims | 467,093 |
| Paid reimbursements | 466,702 |
| Awaiting payment | 391 |
| Claimed amount | ₹1,438,093,279.91 |
| Approved amount | ₹1,259,573,008.32 |
| Paid amount | ₹1,258,508,635.20 |
| Outstanding amount | ₹1,064,373.12 |
| Budget amount | ₹1,252,038,018.44 |
| Budget utilization | 100.60% |
| SLA compliance | 90.34% |

## Financial Reconciliation

Approved reimbursement amounts must reconcile
with paid and outstanding reimbursement amounts.

Expected reconciliation difference: ₹0.00.

## Performance Optimization

The project was developed for an 8 GB RAM laptop.

Optimization techniques include:

- Batch-based Python processing.
- Efficient SQL data types.
- Targeted indexing.
- Query-level parallelism control.
- SQL execution plan analysis.
- Logical read and execution time benchmarking.
- Power BI DirectQuery.
- Reusable DAX measures.
- Reduced unnecessary data duplication.

## Performance Benchmarks

Pending measured SQL and Power BI results.

## Reporting Deliverables

- Advanced SQL business analytics.
- Excel financial reporting dashboard.
- Power BI executive overview dashboard.

## Final Validation Status

Pending final execution and reconciliation.

## Limitations

The dataset is entirely synthetic.

The reporting cutoff is fixed at March 31, 2026.

The Power BI dashboard uses a local SQL Server
DirectQuery connection.

Suspicious transaction candidates are analytical
indicators and do not establish fraud.
