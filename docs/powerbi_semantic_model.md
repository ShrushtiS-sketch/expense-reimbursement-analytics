# Power BI Semantic Model

## Overview

The Power BI semantic model connects directly
to the validated SQL Server Gold warehouse
using DirectQuery connectivity.

## Data Source

- Database: ExpenseAnalyticsDB
- Source schema: gold
- Dataset version: V2
- Expense claims: 500,000
- Budget records: 360
- Total Gold records: 533,566

## Connectivity Mode

DirectQuery is used to execute analytical
queries against the SQL Server warehouse.

## Dimensional Model

### Dimension Tables

- DimEmployee
- DimDepartment
- DimCategory
- DimVendor
- DimDate

### Fact Tables

- FactExpense
- FactBudget

The model contains seven active relationships
with single-direction filtering.

## Fact Granularity

FactExpense contains one record per claim.

FactBudget contains one record per department
per month.

Budget analysis is performed at department,
month, quarter and annual levels.

## DAX Measures

Implemented 20 foundational measures covering:

- Claim volume
- Claim approval performance
- Financial expenditure
- Reimbursement performance
- Outstanding reimbursements
- Policy compliance
- SLA compliance
- Departmental budget performance
- Financial reconciliation

## Data Validation

Power BI results are reconciled against
validated Python EDA and SQL warehouse results.

Financial reconciliation confirms that:

Approved amount = Paid amount + Outstanding amount

## Performance Optimization

- DirectQuery connectivity
- Single-direction relationships
- Integer surrogate keys
- Limited concurrent database requests
- Reduced background previews
- Query reduction settings
- Explicit DAX measures
- Power BI Performance Analyzer

## Model Diagram

![Semantic Model](../powerbi/screenshots/semantic_model.png)

## Validation Results

![Model Validation](../powerbi/screenshots/model_validation.png)

## Limitations

Budget data is available at department-month
granularity and is not allocated to individual
employees, vendors or expense categories.

Expense dates represent original expense periods.

The reporting cutoff is March 31, 2026.

All project data is synthetic.