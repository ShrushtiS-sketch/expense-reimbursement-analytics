USE ExpenseAnalyticsDB;
GO
-- Department-month grain, including zero-activity months from budget.
CREATE OR ALTER VIEW gold.vw_excel_department_month
AS
WITH e AS (
 SELECT f.department_key,d.month_start,
    COUNT_BIG(*) AS claims,
    SUM(CONVERT(bigint,CASE WHEN f.claim_status=N'Approved' THEN 1 ELSE 0 END)) AS approved_claims,
    SUM(CONVERT(bigint,CASE WHEN f.reimbursement_status=N'Paid' THEN 1 ELSE 0 END)) AS paid_claims,
    SUM(CONVERT(bigint,CASE WHEN f.reimbursement_status=N'Awaiting Payment' THEN 1 ELSE 0 END)) AS unpaid_claims,
    SUM(CONVERT(bigint,f.policy_violation)) AS policy_violations,
    SUM(CONVERT(bigint,CASE WHEN f.reimbursement_status=N'Paid' AND f.paid_turnaround_days<=30 THEN 1 ELSE 0 END)) AS paid_within_30,
    SUM(CONVERT(bigint,CASE WHEN f.reimbursement_status=N'Paid' THEN COALESCE(f.paid_turnaround_days,0) ELSE 0 END)) AS total_paid_turnaround_days,
    SUM(f.claimed_amount) AS claimed_inr, SUM(f.approved_amount) AS approved_inr,
    SUM(f.paid_amount) AS paid_inr,SUM(f.outstanding_amount) AS outstanding_inr
 FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key
 GROUP BY f.department_key,d.month_start
)
SELECT dep.department_name, t.calendar_date AS expense_month, YEAR(t.calendar_date) AS expense_year,
    MONTH(t.calendar_date) AS month_number,
    COALESCE(e.claims,0) AS claims,COALESCE(e.approved_claims,0) AS approved_claims,
    COALESCE(e.paid_claims,0) AS paid_claims,COALESCE(e.unpaid_claims,0) AS unpaid_claims,
    COALESCE(e.policy_violations,0) AS policy_violations,COALESCE(e.paid_within_30,0) AS paid_within_30,
    COALESCE(e.total_paid_turnaround_days,0) AS total_paid_turnaround_days,
    CONVERT(decimal(19,2),COALESCE(e.claimed_inr,0)) AS claimed_inr,
    CONVERT(decimal(19,2),COALESCE(e.approved_inr,0)) AS approved_inr,
    CONVERT(decimal(19,2),COALESCE(e.paid_inr,0)) AS paid_inr,
    CONVERT(decimal(19,2),COALESCE(e.outstanding_inr,0)) AS outstanding_inr,
    b.budget_amount AS budget_inr,
    CONVERT(decimal(19,2),COALESCE(e.approved_inr,0))-b.budget_amount AS variance_inr
FROM gold.fact_budget b JOIN gold.dim_department dep ON dep.department_key=b.department_key
JOIN gold.dim_date t ON t.date_key=b.month_date_key
LEFT JOIN e ON e.department_key=b.department_key AND e.month_start=t.calendar_date;
GO
-- Enterprise snapshot, intentionally separate from department/year slicers.
CREATE OR ALTER VIEW gold.vw_excel_category
AS
SELECT c.category_name,COUNT_BIG(f.claim_id) AS claims,
 CONVERT(decimal(19,2),COALESCE(SUM(f.claimed_amount),0)) AS claimed_inr,
 CONVERT(decimal(19,2),COALESCE(SUM(f.approved_amount),0)) AS approved_inr,
 COALESCE(SUM(CONVERT(bigint,f.policy_violation)),0) AS policy_violations
FROM gold.dim_category c LEFT JOIN gold.fact_expense f ON f.category_key=c.category_key
GROUP BY c.category_key,c.category_name;
GO
-- Historical cutoff 2026-03-31; five age buckets, even when empty.
-- Invalid/null approval dates are explicitly checked in validation.
CREATE OR ALTER VIEW gold.vw_excel_aging
AS
WITH a AS (
 SELECT DATEDIFF(day,approval_date,CONVERT(date,'20260331')) AS age_days,outstanding_amount
 FROM gold.fact_expense WHERE reimbursement_status=N'Awaiting Payment'
), g AS (
 SELECT CASE WHEN age_days<=7 THEN 1 WHEN age_days<=15 THEN 2 WHEN age_days<=30 THEN 3
        WHEN age_days<=60 THEN 4 ELSE 5 END AS bucket_order,
        COUNT_BIG(*) AS unpaid_claims,SUM(outstanding_amount) AS outstanding_inr
 FROM a WHERE age_days>=0 GROUP BY CASE WHEN age_days<=7 THEN 1 WHEN age_days<=15 THEN 2
 WHEN age_days<=30 THEN 3 WHEN age_days<=60 THEN 4 ELSE 5 END
)
SELECT b.bucket_order,b.age_bucket,COALESCE(g.unpaid_claims,0) AS unpaid_claims,
 CONVERT(decimal(19,2),COALESCE(g.outstanding_inr,0)) AS outstanding_inr
FROM (VALUES(1,N'0-7 days'),(2,N'8-15 days'),(3,N'16-30 days'),(4,N'31-60 days'),(5,N'61+ days')) b(bucket_order,age_bucket)
LEFT JOIN g ON g.bucket_order=b.bucket_order;
GO
