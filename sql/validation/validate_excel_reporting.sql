USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;
DROP TABLE IF EXISTS #D,#K,#A,#Checks;
SELECT * INTO #D FROM gold.vw_excel_department_month OPTION(MAXDOP 1);
SELECT * INTO #K FROM gold.vw_excel_category OPTION(MAXDOP 1);
SELECT * INTO #A FROM gold.vw_excel_aging OPTION(MAXDOP 1);
CREATE TABLE #Checks(check_name nvarchar(150) PRIMARY KEY, expected_value decimal(38,4), actual_value decimal(38,4));
INSERT #Checks SELECT N'department_month_rows', 360, COUNT_BIG(*) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'category_rows', 9, COUNT_BIG(*) FROM #K OPTION(MAXDOP 1);
INSERT #Checks SELECT N'aging_rows', 5, COUNT_BIG(*) FROM #A OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_claims', 500000, SUM(claims) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_approved_claims', 467093, SUM(approved_claims) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_paid_claims', 466702, SUM(paid_claims) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_unpaid_claims', 391, SUM(unpaid_claims) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_policy_violations', 23734, SUM(policy_violations) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_paid_within_30', 421626, SUM(paid_within_30) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_claimed_inr', 1438093279.91, SUM(claimed_inr) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_approved_inr', 1259573008.32, SUM(approved_inr) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_paid_inr', 1258508635.20, SUM(paid_inr) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_outstanding_inr', 1064373.12, SUM(outstanding_inr) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_budget_inr', 1252038018.44, SUM(budget_inr) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'dept_variance_inr', 7534989.88, SUM(variance_inr) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'over_budget_periods', 179, COUNT_BIG(*) FROM #D WHERE variance_inr>0 OPTION(MAXDOP 1);
INSERT #Checks SELECT N'average_paid_turnaround', 19.0609, ROUND(CONVERT(decimal(19,6),SUM(total_paid_turnaround_days))/NULLIF(SUM(paid_claims),0),4) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'approval_rate_pct', 93.4186, ROUND(100.0*SUM(approved_claims)/NULLIF(SUM(claims),0),4) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'sla_rate_pct', 90.3416, ROUND(100.0*SUM(paid_within_30)/NULLIF(SUM(paid_claims),0),4) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'budget_utilization_pct', 100.6018, ROUND(100.0*CONVERT(decimal(19,4),SUM(approved_inr))/NULLIF(CONVERT(decimal(19,4),SUM(budget_inr)),0),4) FROM #D OPTION(MAXDOP 1);
INSERT #Checks SELECT N'category_claimed_inr', 1438093279.91, SUM(claimed_inr) FROM #K OPTION(MAXDOP 1);
INSERT #Checks SELECT N'category_claims', 500000, SUM(claims) FROM #K OPTION(MAXDOP 1);
INSERT #Checks SELECT N'aging_outstanding_inr', 1064373.12, SUM(outstanding_inr) FROM #A OPTION(MAXDOP 1);
INSERT #Checks SELECT N'aging_unpaid_claims', 391, SUM(unpaid_claims) FROM #A OPTION(MAXDOP 1);
INSERT #Checks SELECT N'invalid_outstanding_approval_dates', 0, COUNT_BIG(*) FROM gold.fact_expense WHERE reimbursement_status=N'Awaiting Payment' AND (approval_date IS NULL OR approval_date>'20260331') OPTION(MAXDOP 1);
INSERT #Checks SELECT N'duplicate_department_months', 0, COUNT_BIG(*) FROM (SELECT department_name,expense_month FROM #D GROUP BY department_name,expense_month HAVING COUNT_BIG(*)>1) x OPTION(MAXDOP 1);
SELECT COUNT(*) checks,SUM(CASE WHEN actual_value=expected_value THEN 1 ELSE 0 END) passed,
 SUM(CASE WHEN actual_value=expected_value THEN 0 ELSE 1 END) failed,
 CASE WHEN SUM(CASE WHEN actual_value=expected_value THEN 0 ELSE 1 END)=0 THEN 'PASS' ELSE 'FAIL' END result
FROM #Checks;
SELECT check_name,expected_value,actual_value,CASE WHEN expected_value=actual_value THEN 'PASS' ELSE 'FAIL' END status FROM #Checks ORDER BY check_name;
IF EXISTS(SELECT 1 FROM #Checks WHERE actual_value IS NULL OR actual_value<>expected_value)
 THROW 51401,'Excel reporting validation failed. Inspect mismatches.',1;
DROP TABLE #D,#K,#A,#Checks;
