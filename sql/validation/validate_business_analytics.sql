USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;


DROP TABLE IF EXISTS #Checks;
CREATE TABLE #Checks(check_name nvarchar(150) PRIMARY KEY,expected_value decimal(38,4) NOT NULL,actual_value decimal(38,4) NULL);
INSERT #Checks SELECT N'claims',500000,COUNT_BIG(*) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #Checks SELECT N'approved_claims',467093,COUNT_BIG(*) FROM gold.fact_expense WHERE claim_status=N'Approved' OPTION(MAXDOP 1);

INSERT #Checks SELECT N'rejected_claims',31883,COUNT_BIG(*) FROM gold.fact_expense WHERE claim_status=N'Rejected' OPTION(MAXDOP 1);

INSERT #Checks SELECT N'pending_claims',1024,COUNT_BIG(*) FROM gold.fact_expense WHERE claim_status=N'Pending' OPTION(MAXDOP 1);

INSERT #Checks SELECT N'paid',466702,COUNT_BIG(*) FROM gold.fact_expense WHERE reimbursement_status=N'Paid' OPTION(MAXDOP 1);

INSERT #Checks SELECT N'awaiting_payment',391,COUNT_BIG(*) FROM gold.fact_expense WHERE reimbursement_status=N'Awaiting Payment' OPTION(MAXDOP 1);

INSERT #Checks SELECT N'violations',23734,COUNT_BIG(*) FROM gold.fact_expense WHERE policy_violation=1 OPTION(MAXDOP 1);

INSERT #Checks SELECT N'paid_beyond_30',45076,COUNT_BIG(*) FROM gold.fact_expense WHERE reimbursement_status=N'Paid' AND paid_turnaround_days>30 OPTION(MAXDOP 1);

INSERT #Checks SELECT N'paid_within_30',421626,COUNT_BIG(*) FROM gold.fact_expense WHERE reimbursement_status=N'Paid' AND paid_turnaround_days<=30 OPTION(MAXDOP 1);

INSERT #Checks SELECT N'injected_labels',2500,COUNT_BIG(*) FROM gold.fact_expense WHERE synthetic_anomaly_pattern IS NOT NULL OPTION(MAXDOP 1);

INSERT #Checks SELECT N'missing_receipts',14879,COUNT_BIG(*) FROM gold.fact_expense WHERE receipt_no IS NULL OPTION(MAXDOP 1);

INSERT #Checks SELECT N'claimed_inr',1438093279.91,SUM(claimed_amount) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #Checks SELECT N'approved_inr',1259573008.32,SUM(approved_amount) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #Checks SELECT N'paid_inr',1258508635.20,SUM(paid_amount) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #Checks SELECT N'outstanding_inr',1064373.12,SUM(outstanding_amount) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #Checks SELECT N'approved_reconciliation',0,CONVERT(decimal(19,2),SUM(approved_amount))-CONVERT(decimal(19,2),SUM(paid_amount))-CONVERT(decimal(19,2),SUM(outstanding_amount)) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #Checks SELECT N'budget_inr',1252038018.44,SUM(budget_amount) FROM gold.fact_budget OPTION(MAXDOP 1);

INSERT #Checks SELECT N'budget_variance_inr',7534989.88,SUM(amount_over_budget) FROM gold.vw_department_month_budget OPTION(MAXDOP 1);

INSERT #Checks SELECT N'department_months',360,COUNT_BIG(*) FROM gold.vw_department_month_budget OPTION(MAXDOP 1);

INSERT #Checks SELECT N'over_budget_months',179,COUNT_BIG(*) FROM gold.vw_department_month_budget WHERE over_budget=1 OPTION(MAXDOP 1);

INSERT #Checks SELECT N'months',36,COUNT_BIG(*) FROM gold.vw_monthly_expense OPTION(MAXDOP 1);

INSERT #Checks SELECT N'monthly_claimed_reconciliation',0,CONVERT(decimal(19,2),SUM(claimed_inr))-CONVERT(decimal(19,2),(SELECT SUM(claimed_amount) FROM gold.fact_expense)) FROM gold.vw_monthly_expense OPTION(MAXDOP 1);

INSERT #Checks SELECT N'avg_paid_turnaround',19.0609,ROUND(AVG(CONVERT(decimal(19,6),paid_turnaround_days)),4) FROM gold.fact_expense WHERE reimbursement_status=N'Paid' OPTION(MAXDOP 1);

INSERT #Checks SELECT N'budget_utilization_pct',100.6018,budget_utilization_pct FROM gold.vw_kpi_summary OPTION(MAXDOP 1);

INSERT #Checks SELECT N'approval_rate_pct',93.4186,approval_rate_pct FROM gold.vw_kpi_summary OPTION(MAXDOP 1);

INSERT #Checks SELECT N'policy_violation_pct',4.7468,violation_rate_pct FROM gold.vw_kpi_summary OPTION(MAXDOP 1);

INSERT #Checks SELECT N'claimed_2023',418613864.37,SUM(f.claimed_amount) FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key WHERE d.[year]=2023 OPTION(MAXDOP 1);

INSERT #Checks SELECT N'claimed_2024',478296498.37,SUM(f.claimed_amount) FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key WHERE d.[year]=2024 OPTION(MAXDOP 1);

INSERT #Checks SELECT N'claimed_2025',541182917.17,SUM(f.claimed_amount) FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key WHERE d.[year]=2025 OPTION(MAXDOP 1);

INSERT #Checks SELECT N'unknown_vendor_claims',5009,COUNT_BIG(*) FROM gold.fact_expense f JOIN gold.dim_vendor v ON v.vendor_key=f.vendor_key WHERE v.vendor_id IS NULL OPTION(MAXDOP 1);

INSERT #Checks SELECT N'negative_outstanding_ages',0,COUNT_BIG(*) FROM gold.fact_expense WHERE reimbursement_status=N'Awaiting Payment' AND (approval_date IS NULL OR approval_date>'20260331') OPTION(MAXDOP 1);
SELECT COUNT(*) AS checks,SUM(CASE WHEN actual_value=expected_value THEN 1 ELSE 0 END) AS passed,
 SUM(CASE WHEN actual_value=expected_value THEN 0 ELSE 1 END) AS failed,
 CASE WHEN SUM(CASE WHEN actual_value=expected_value THEN 0 ELSE 1 END)=0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM #Checks;
SELECT check_name,expected_value,actual_value,CASE WHEN actual_value=expected_value THEN 'PASS' ELSE 'FAIL' END AS status
FROM #Checks ORDER BY check_name;
IF EXISTS(SELECT 1 FROM #Checks WHERE actual_value IS NULL OR actual_value<>expected_value)
BEGIN
 DROP TABLE #Checks;
 THROW 51301,'Business analytics validation failed. Review mismatches.',1;
END;
DROP TABLE #Checks;
