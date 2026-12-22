USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;


-- Q10. Illustrative SLA: paid within 30 calendar days of submission.
-- This is an analysis threshold, not a documented company SLA.
SELECT COUNT_BIG(*) AS paid_count,
 SUM(CONVERT(bigint,CASE WHEN paid_turnaround_days<=30 THEN 1 ELSE 0 END)) AS within_30_days,
 SUM(CONVERT(bigint,CASE WHEN paid_turnaround_days>30 THEN 1 ELSE 0 END)) AS beyond_30_days,
 ROUND(100.0*SUM(CONVERT(bigint,CASE WHEN paid_turnaround_days<=30 THEN 1 ELSE 0 END))/NULLIF(COUNT_BIG(*),0),4) AS within_30_pct,
 ROUND(AVG(CONVERT(decimal(19,6),paid_turnaround_days)),4) AS average_turnaround_days
FROM gold.fact_expense WHERE reimbursement_status=N'Paid' OPTION(MAXDOP 1);

-- Q11. Department-level SLA, excluding unpaid claims from denominator.
SELECT d.department_name,COUNT_BIG(*) AS paid_count,
 ROUND(AVG(CONVERT(decimal(19,6),f.paid_turnaround_days)),4) AS avg_days,
 SUM(CONVERT(bigint,CASE WHEN f.paid_turnaround_days>30 THEN 1 ELSE 0 END)) AS delayed_paid,
 ROUND(100.0*SUM(CONVERT(bigint,CASE WHEN f.paid_turnaround_days>30 THEN 1 ELSE 0 END))/NULLIF(COUNT_BIG(*),0),4) AS delayed_paid_pct
FROM gold.fact_expense f JOIN gold.dim_department d ON d.department_key=f.department_key
WHERE f.reimbursement_status=N'Paid' GROUP BY d.department_name
ORDER BY delayed_paid_pct DESC,d.department_name OPTION(MAXDOP 1);

-- Q12. Outstanding aging at the source reporting cutoff, from approval date.
DECLARE @as_of date='20260331';
;WITH a AS (
 SELECT outstanding_amount,DATEDIFF(day,approval_date,@as_of) AS age_days
 FROM gold.fact_expense WHERE reimbursement_status=N'Awaiting Payment'
), b AS (
 SELECT outstanding_amount,CASE WHEN age_days<0 THEN 0 WHEN age_days<=7 THEN 1
 WHEN age_days<=15 THEN 2 WHEN age_days<=30 THEN 3 WHEN age_days<=60 THEN 4 ELSE 5 END AS bucket
 FROM a
)
SELECT CASE bucket WHEN 0 THEN N'Invalid future approval' WHEN 1 THEN N'0-7 days'
 WHEN 2 THEN N'8-15 days' WHEN 3 THEN N'16-30 days' WHEN 4 THEN N'31-60 days' ELSE N'61+ days' END AS age_bucket,
 COUNT_BIG(*) AS unpaid_claims,SUM(outstanding_amount) AS outstanding_inr
FROM b GROUP BY bucket ORDER BY bucket OPTION(MAXDOP 1);

-- Q13. Budget comparison at department/month grain.
SELECT department_name,budget_month,budget_amount,approved_amount,amount_over_budget,utilization_pct
FROM gold.vw_department_month_budget
WHERE over_budget=1 ORDER BY amount_over_budget DESC,department_name,budget_month OPTION(MAXDOP 1);

-- Q14. Department budget performance. Positive variance = overspend.
;WITH b AS (
 SELECT department_name,CONVERT(decimal(19,2),SUM(budget_amount)) AS budget_inr,
 CONVERT(decimal(19,2),SUM(approved_amount)) AS approved_inr,
 SUM(CONVERT(bigint,over_budget)) AS over_budget_months
 FROM gold.vw_department_month_budget GROUP BY department_name
)
SELECT *,approved_inr-budget_inr AS variance_inr,
 ROUND(100.0*approved_inr/NULLIF(budget_inr,0),4) AS utilization_pct
FROM b ORDER BY variance_inr DESC,department_name OPTION(MAXDOP 1);

-- Q15. Budget reconciliation and overspend frequency.
SELECT COUNT_BIG(*) AS department_months,SUM(CONVERT(bigint,over_budget)) AS over_budget_months,
 SUM(budget_amount) AS budget_inr,SUM(approved_amount) AS approved_inr,
 SUM(amount_over_budget) AS net_variance_inr
FROM gold.vw_department_month_budget OPTION(MAXDOP 1);
