# Executive Power BI Dashboard

## Overview

The Executive Overview dashboard provides a centralized
view of enterprise expenditure, reimbursement performance,
budget utilization and financial trends for Northwind Global.

The dashboard is connected to the validated SQL Server
Gold warehouse through Power BI DirectQuery.

## Dataset Configuration

| Parameter | Value |
|---|---|
| Dataset version | V2 |
| Expense claims | 500,000 |
| Employees | 30,000 |
| Departments | 10 |
| Vendors | 2,000 |
| Expense categories | 9 |
| Expense period | January 2023 – December 2025 |
| Reporting cutoff | March 31, 2026 |
| Reporting currency | INR |
| Connectivity mode | DirectQuery |

## Business Objectives

- Monitor enterprise financial expenditure.
- Track approved and outstanding reimbursements.
- Evaluate reimbursement SLA performance.
- Monitor departmental budget utilization.
- Identify annual expenditure trends.
- Support financial and operational decision-making.

## Dashboard Design

The dashboard uses a professional portrait-oriented
layout with a dark navy and teal financial reporting theme.

### Design Specifications

| Property | Value |
|---|---|
| Canvas width | 1280 px |
| Canvas height | 1640 px |
| Main background | #102632 |
| Visual background | #1C3947 |
| Primary accent | #42C6B0 |
| Warning color | #F0BC65 |
| SLA breach color | #BB7463 |
| Primary text | #F8FAFC |
| Secondary text | #ADC1CC |
| Font | Segoe UI |

The design uses consistent typography, rounded corners,
aligned KPI cards and minimal visual clutter.

## Executive KPI Cards

| KPI | Result |
|---|---:|
| Claimed expenditure | ₹143.81 crore |
| Approved reimbursement | ₹125.96 crore |
| Outstanding reimbursement | ₹10.64 lakh |
| Budget utilization | 100.60% |
| Total claims | 500,000 |
| Approval rate | 93.42% |
| Awaiting payment | 391 |
| Net budget overspend | ₹75.35 lakh |

Supporting KPI labels are generated using dynamic DAX
measures and respond to report filter selections.

## Annual Expenditure Analysis

An interactive shaded line chart displays annual claimed
expenditure with chronological sorting, circular markers
and numerical data labels.

| Year | Claimed expenditure | YoY growth |
|---|---:|---:|
| 2023 | ₹41.86 crore | N/A |
| 2024 | ₹47.83 crore | 14.26% |
| 2025 | ₹54.12 crore | 13.15% |

Annual expenditure increased consistently throughout
the analysis period.

## Reimbursement SLA Performance

The reimbursement panel evaluates payment turnaround
against an illustrative 30-day service-level threshold.

| Metric | Result |
|---|---:|
| SLA compliance | 90.34% |
| SLA breach rate | 9.66% |
| Paid within SLA | 421,626 |
| Paid beyond SLA | 45,076 |
| Total paid reimbursements | 466,702 |

A dynamic percentage-based progress bar visualizes
the proportion of payments completed within and beyond
the SLA threshold.

## Departmental Budget Performance

The budget performance panel evaluates approved expenditure
against departmental monthly budget allocations.

| Metric | Result |
|---|---:|
| Total planned budget | ₹125.20 crore |
| Approved expenditure | ₹125.96 crore |
| Budget utilization | 100.60% |
| Over-budget department-months | 179 |
| At-or-below-budget department-months | 181 |
| Total department-months | 360 |
| Over-budget percentage | 49.72% |

A dynamic progress bar compares over-budget and
at-or-below-budget department-months.

Budget analysis respects the department-month
granularity of the warehouse budget fact.

## Interactive Features

- Year dropdown slicer.
- Department dropdown slicer.
- Reset filters button.
- Dynamic KPI calculations.
- Dynamic supporting reference labels.
- Interactive annual expenditure chart.
- Dynamic SLA and budget progress bars.
- Controlled visual interactions.

## DAX Implementation

The dashboard reuses previously validated foundational
and advanced DAX measures.

Additional presentation measures support:

- Financial display in Indian crores and lakhs.
- Dynamic supporting KPI descriptions.
- Budget performance indicators.
- SLA compliance and breach labels.
- Annual expenditure visualization.

Numeric financial measures remain separate from
formatted text-based presentation measures.

## Key Business Insights

1. Claimed expenditure increased from ₹41.86 crore
   in 2023 to ₹54.12 crore in 2025.

2. The organization approved 93.42% of submitted claims.

3. Approved expenditure exceeded the planned enterprise
   budget by approximately ₹75.35 lakh.

4. Nearly half of departmental monthly budgets
   were exceeded.

5. More than 45,000 paid reimbursements exceeded
   the illustrative 30-day SLA threshold.

6. A total of 391 approved reimbursements remained
   awaiting payment at the reporting cutoff.

## Performance Optimization

The dashboard is designed for an 8 GB RAM laptop.

Performance-conscious techniques include:

- SQL Server DirectQuery connectivity.
- Aggregated analytical measures.
- Existing dimensional warehouse relationships.
- Limited visual complexity.
- Controlled concurrent database queries.
- Native Power BI visuals.
- Controlled visual interactions.
- Memory-conscious SQL Server configuration.

Power BI Performance Analyzer can be used to evaluate
visual execution times and identify query bottlenecks.

## Data Validation

Dashboard calculations are reconciled against the
previously validated Python EDA and SQL Server
financial control totals.

Financial reconciliation:

Approved reimbursement = Paid reimbursement
                         + Outstanding reimbursement

Additional validation covers:

- Annual expenditure totals.
- Claim counts and approval rates.
- Budget utilization.
- Outstanding reimbursement amounts.
- SLA compliance.
- Year and department filter behavior.

## Dashboard Preview

![Executive Power BI Dashboard](../powerbi/screenshots/executive_overview.png)

## Project Files

- `powerbi/expense_analytics.pbix`
- `powerbi/themes/northwind_finance.json`
- `powerbi/dax/core_measures.dax`
- `powerbi/dax/advanced_measures.dax`
- `powerbi/dax/executive_measures.dax`
- `powerbi/dax/executive_layout_measures.dax`
- `powerbi/dax/validate_executive_measures.dax`

## Reporting Limitations

- Budget data is available at department-month granularity.
- Financial periods represent original expense dates.
- Outstanding reimbursements are evaluated using the
  fixed reporting cutoff of March 31, 2026.
- The DirectQuery report requires access to a compatible
  SQL Server database.

## Disclaimer

All data is synthetic and is used exclusively for
educational and portfolio development purposes.

