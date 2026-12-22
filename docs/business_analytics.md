# Advanced SQL business analytics

Source: validated V2 Gold warehouse (500,000 claims; 360 budget rows).

## Run order (SSMS)

1. sql/analytics/financial_performance.sql
2. sql/analytics/time_series.sql
3. sql/analytics/reimbursement_and_budget.sql
4. sql/analytics/policy_compliance.sql
5. sql/analytics/suspicious_transactions.sql
6. sql/validation/validate_business_analytics.sql
7. sql/performance/benchmark_expense_queries.sql
8. Optional: sql/performance/optional_expense_index.sql; repeat benchmark.

Use one query window at a time. Scripts read Gold without modifying its data;
only the optional index script changes schema. Temporary candidate flags are
session-local. Use the whole detection script in one session. No cache clearing.

## KPI definitions

- Claimed expenditure: SUM(claimed_amount).
- Approved reimbursement: SUM(approved_amount); unpaid approved amounts are
  outstanding. Budget comparison uses approved amounts at original expense month.
- SLA: illustrative 30 calendar days from submission to payment, for paid
  reimbursements only. This is not a stated corporate policy.
- Aging: calendar days from approval to reporting cutoff 2026-03-31 for unpaid
  approved reimbursements. Not based on today's date.
- Employee compliance rankings use a minimum of 20 claims; frequent violation
  screening uses an illustrative threshold of 3 violations.
- Year/month trend uses original expense dates. Rolling average is returned
  only for complete three-month windows; prior-period percentages are NULL
  when unavailable or denominator is zero.

## Independent anomaly rules

Exact duplicate: same employee, known vendor, category, original expense date,
amount and nonmissing receipt (two or more). Near duplicate: adjacent claims in
employee/vendor/category ordered by date and claim ID, within 0-3 days and
5% of previous amount; differs in date or amount. Cross-employee receipt reuse:
same known vendor, date and nonmissing receipt, multiple employees.
Split expense: same employee/category/day, at least two claims individually
within category limit but aggregate above limit. All statuses are screened.

The near rule compares adjacent rows only, not every possible pair. Split
expenses can occur legitimately. Rules may overlap; report unique claims
separately from per-rule counts. Labels are used only after detection as
partial synthetic ground truth. Unlabeled candidates are not necessarily false
positives, and injected labels are not proof of fraud. No recovery/savings
estimate is implied by candidate amounts.

## Expected verified controls

Expected 31/31 read-only analytics checks. Fixed controls include
500,000 claims; 467,093 approved; 466,702 paid; 391 awaiting payment;
45,076 paid above 30 days; 421,626 paid within 30 days; 23,734 violations;
2,500 injected labels; 179 over-budget department-months;
INR 7,534,989.88 net overspend; INR 1,064,373.12 outstanding.
Candidate counts, per-bucket totals, rankings beyond known leaders and
execution timings must be measured locally. No SQL Server engine was
available in the package generation environment.

## Benchmark

Record A and B result equivalence and logical reads/CPU/elapsed time in
Messages. Use actual plans. Optional covering index for B uses department_key,
expense_date_key and includes claimed/approved amounts. Rerun same file; compare
B before/after using similar conditions. Index seeks are not guaranteed;
compare actual reads and plan rather than assuming improvement. Retain or
remove test index based on evidence and storage/maintenance cost.

## Results (fill after execution)

- Analytics validation:
- Detection counts by rule:
- Unique candidates:
- Injected labels covered:
- SLA within 30 days:
- Highest departmental budget variances:
- Benchmark before/after logical reads:
- Benchmark before/after elapsed time:
- Index decision:
- Business recommendations:
