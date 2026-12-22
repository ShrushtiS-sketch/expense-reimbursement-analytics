USE ExpenseAnalyticsDB;
GO
CREATE OR ALTER VIEW gold.vw_kpi_summary
AS
WITH e AS (
    SELECT COUNT_BIG(*) total_claims,
      SUM(CONVERT(bigint,CASE WHEN claim_status=N'Approved' THEN 1 ELSE 0 END)) approved_claims,
      SUM(CONVERT(bigint,policy_violation)) policy_violations,
      SUM(claimed_amount) claimed_inr,SUM(approved_amount) approved_inr,
      SUM(paid_amount) paid_inr,SUM(outstanding_amount) outstanding_inr,
      AVG(CONVERT(decimal(19,6),approval_days)) avg_approval_days,
      AVG(CONVERT(decimal(19,6),paid_turnaround_days)) avg_paid_turnaround_days
    FROM gold.fact_expense
), b AS (SELECT SUM(budget_amount) budget_inr FROM gold.fact_budget)
SELECT e.*,b.budget_inr,
    ROUND(100.0*approved_claims/NULLIF(total_claims,0),4) approval_rate_pct,
    ROUND(100.0*policy_violations/NULLIF(total_claims,0),4) violation_rate_pct,
    ROUND(100.0*CONVERT(decimal(19,4),approved_inr)/NULLIF(CONVERT(decimal(19,4),budget_inr),0),4) budget_utilization_pct
FROM e CROSS JOIN b;
GO
CREATE OR ALTER VIEW gold.vw_monthly_expense
AS
SELECT d.month_start,COUNT_BIG(*) total_claims,SUM(f.claimed_amount) claimed_inr,
    SUM(f.approved_amount) approved_inr,SUM(f.paid_amount) paid_inr,
    SUM(f.outstanding_amount) outstanding_inr,SUM(CONVERT(bigint,f.policy_violation)) policy_violations
FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key
GROUP BY d.month_start;
GO
CREATE OR ALTER VIEW gold.vw_department_month_budget
AS
WITH e AS (
  SELECT f.department_key,d.month_start,SUM(f.approved_amount) approved_amount,
         SUM(f.claimed_amount) claimed_amount
  FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key
  GROUP BY f.department_key,d.month_start
)
SELECT b.department_key,dep.department_name,t.calendar_date AS budget_month,b.budget_amount,
    COALESCE(e.approved_amount,0) approved_amount,COALESCE(e.claimed_amount,0) claimed_amount,
    CONVERT(decimal(19,2),COALESCE(e.approved_amount,0))-b.budget_amount AS amount_over_budget,
    ROUND(100.0*CONVERT(decimal(19,4),COALESCE(e.approved_amount,0))/NULLIF(CONVERT(decimal(19,4),b.budget_amount),0),4) utilization_pct,
    CASE WHEN COALESCE(e.approved_amount,0)>b.budget_amount THEN 1 ELSE 0 END AS over_budget
FROM gold.fact_budget b JOIN gold.dim_department dep ON dep.department_key=b.department_key
JOIN gold.dim_date t ON t.date_key=b.month_date_key
LEFT JOIN e ON e.department_key=b.department_key AND e.month_start=t.calendar_date;
GO
