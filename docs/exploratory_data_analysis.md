
# Exploratory Data Analysis

## Objective

Explore expense patterns, departmental expenditure,
budget utilization, reimbursement efficiency and
policy compliance across the synthetic dataset.

## Dataset

- Company: Northwind Global (fictional)
- Expense claims: 500,000
- Total source records: 1,003,158
- Analysis period: 2023-2025
- Reporting date: 2026-03-31
- Reporting currency: INR

## Methodology

- Batch-wise CSV ingestion
- Dimension table mapping
- Grouped aggregation
- Financial calculations using integer paise
- Descriptive statistics
- Year-over-year growth calculations
- Budget utilization analysis
- Reimbursement turnaround analysis
- IQR outlier screening
- Pearson correlation analysis
- Matplotlib and Seaborn visualizations

## Key Findings

1. Total claimed expenditure was approximately
   INR 143.81 crore.

2. Approved reimbursement commitments were
   approximately INR 125.96 crore.

3. Outstanding reimbursements totaled approximately
   INR 10.64 lakh.

4. Sales was the highest expenditure department,
   with claimed expenditure of INR 50.41 crore.

5. Airfare was the highest expenditure category.

6. Annual claimed expenditure increased by
   14.26% in 2024 and 13.15% in 2025.

7. Overall budget utilization was 100.60%.

8. Finance recorded the highest departmental
   budget utilization of 105.41%.

9. The average paid reimbursement turnaround
   time was 19.06 days.

10. Hotel recorded the highest category-specific
    policy violation rate of approximately 7.79%.

## Business Recommendations

- Review travel spending and vendor contracts.
- Investigate departments exceeding planned budgets.
- Monitor outstanding reimbursements and payment delays.
- Review expense categories with high violation rates.
- Use category-specific thresholds for outlier detection.

## KPI Definitions

Budget utilization is calculated using approved
reimbursement amounts attributed to the original
expense month.

Paid reimbursement turnaround is calculated from
submission date to payment date for paid records.

## Validation

All 11 EDA reconciliation checks must pass.

## Limitations

All data and business patterns are synthetic.
Statistical outliers do not represent confirmed fraud.
Correlation does not establish causation.

## Execution

python python/explore_expenses.py

## Outputs

All generated analytical reports and visualizations
are stored in reports/eda/.
