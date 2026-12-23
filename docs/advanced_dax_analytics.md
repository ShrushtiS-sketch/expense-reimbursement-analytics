# Advanced DAX Analytics

## Overview

Implemented advanced DAX calculations on the
validated Power BI DirectQuery semantic model.

## Analytical Techniques

- Row context and filter context.
- Context transition.
- CALCULATE and KEEPFILTERS.
- ALLSELECTED and REMOVEFILTERS.
- SUMX and AVERAGEX.
- Dynamic ranking using RANKX.
- TOPN analysis.
- Variables and conditional calculations.

## Time Intelligence

- Month-to-date expenditure.
- Quarter-to-date expenditure.
- Year-to-date expenditure.
- Month-over-month growth.
- Year-over-year growth.
- Running totals.
- Rolling three-month averages.

## Financial Analytics

- Department expenditure contribution.
- Category and department rankings.
- Pareto analysis.
- Vendor expenditure concentration.
- Budget utilization and variance.
- Department-month budget overspending.

## Reimbursement and Policy Analytics

- Reimbursement SLA compliance.
- Outstanding reimbursement aging.
- Approval performance.
- Expense policy compliance.

## Suspicious Transaction Screening

Implemented independent SQL-based receipt
matching rules and materialized the screening
results for efficient Power BI analysis.

The risk reporting fact uses shared dimensions
and supports distinct candidate counts.

Injected synthetic labels are not used to
generate the independent screening results.

Screening results represent investigation
candidates, not confirmed fraud.

## Validation

Advanced DAX results are reconciled against
validated Python EDA and SQL control totals.

Additional SQL checks validate reimbursement
aging, policy flags and risk screening metrics.

## Performance Optimization

- Memory-conscious DirectQuery configuration.
- Explicit aggregation measures.
- Controlled iterator granularity.
- SQL-based duplicate screening.
- Single-direction relationships.
- Performance Analyzer benchmarking.

## Reporting Limitations

Budget analysis is performed at department-month
granularity or higher.

Expense-period calculations use the original
expense date.

Reimbursement aging uses the fixed reporting
cutoff of March 31, 2026.

All data is synthetic.