USE ExpenseAnalyticsDB;
GO
CREATE OR ALTER PROCEDURE audit.usp_validate_gold
AS
BEGIN
SET NOCOUNT ON;
CREATE TABLE #C(check_name nvarchar(150) PRIMARY KEY,expected_value decimal(38,4) NOT NULL,actual_value decimal(38,4) NULL);


INSERT #C SELECT N'gold_rows_dim_department',10,COUNT_BIG(*) FROM gold.dim_department OPTION(MAXDOP 1);

INSERT #C SELECT N'gold_rows_dim_category',9,COUNT_BIG(*) FROM gold.dim_category OPTION(MAXDOP 1);

INSERT #C SELECT N'gold_rows_dim_employee',30000,COUNT_BIG(*) FROM gold.dim_employee OPTION(MAXDOP 1);

INSERT #C SELECT N'gold_rows_dim_vendor',2001,COUNT_BIG(*) FROM gold.dim_vendor OPTION(MAXDOP 1);

INSERT #C SELECT N'gold_rows_dim_date',1186,COUNT_BIG(*) FROM gold.dim_date OPTION(MAXDOP 1);

INSERT #C SELECT N'gold_rows_fact_expense',500000,COUNT_BIG(*) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #C SELECT N'gold_rows_fact_budget',360,COUNT_BIG(*) FROM gold.fact_budget OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_departments',10,COUNT_BIG(*) FROM silver.departments OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_categories',9,COUNT_BIG(*) FROM silver.categories OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_employees',30000,COUNT_BIG(*) FROM silver.employees OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_vendors',2000,COUNT_BIG(*) FROM silver.vendors OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_dates',1186,COUNT_BIG(*) FROM silver.dates OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_budgets',360,COUNT_BIG(*) FROM silver.budgets OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_claims',500000,COUNT_BIG(*) FROM silver.claims OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_reimbursements',467093,COUNT_BIG(*) FROM silver.reimbursements OPTION(MAXDOP 1);

INSERT #C SELECT N'silver_rows_anomaly_labels',2500,COUNT_BIG(*) FROM silver.anomaly_labels OPTION(MAXDOP 1);

INSERT #C SELECT N'unknown_vendor_dimension',1,COUNT_BIG(*) FROM gold.dim_vendor WHERE vendor_id IS NULL OPTION(MAXDOP 1);

INSERT #C SELECT N'unknown_vendor_claims',5009,COUNT_BIG(*) FROM gold.fact_expense f JOIN gold.dim_vendor v ON f.vendor_key=v.vendor_key WHERE v.vendor_id IS NULL OPTION(MAXDOP 1);

INSERT #C SELECT N'missing_receipt',14879,COUNT_BIG(*) FROM gold.fact_expense WHERE receipt_no IS NULL OPTION(MAXDOP 1);

INSERT #C SELECT N'missing_claim_keys',0,COUNT_BIG(*) FROM silver.claims s WHERE NOT EXISTS(SELECT 1 FROM gold.fact_expense f WHERE f.claim_id=s.claim_id) OPTION(MAXDOP 1);

INSERT #C SELECT N'missing_budget_keys',0,COUNT_BIG(*) FROM silver.budgets b JOIN gold.dim_department d ON d.department_id=b.department_id JOIN gold.dim_date t ON t.calendar_date=b.budget_month WHERE NOT EXISTS(SELECT 1 FROM gold.fact_budget f WHERE f.department_key=d.department_key AND f.month_date_key=t.date_key AND f.budget_amount=b.budget_amount) OPTION(MAXDOP 1);

INSERT #C SELECT N'missing_department_keys',0,COUNT_BIG(*) FROM silver.departments s WHERE NOT EXISTS(SELECT 1 FROM gold.dim_department d WHERE d.department_id=s.department_id) OPTION(MAXDOP 1);

INSERT #C SELECT N'missing_category_keys',0,COUNT_BIG(*) FROM silver.categories s WHERE NOT EXISTS(SELECT 1 FROM gold.dim_category d WHERE d.category_id=s.category_id) OPTION(MAXDOP 1);

INSERT #C SELECT N'missing_employee_keys',0,COUNT_BIG(*) FROM silver.employees s WHERE NOT EXISTS(SELECT 1 FROM gold.dim_employee d WHERE d.employee_id=s.employee_id) OPTION(MAXDOP 1);

INSERT #C SELECT N'missing_vendor_keys',0,COUNT_BIG(*) FROM silver.vendors s WHERE NOT EXISTS(SELECT 1 FROM gold.dim_vendor d WHERE d.vendor_id=s.vendor_id) OPTION(MAXDOP 1);

INSERT #C SELECT N'missing_date_keys',0,COUNT_BIG(*) FROM silver.dates s WHERE NOT EXISTS(SELECT 1 FROM gold.dim_date d WHERE d.calendar_date=s.[date]) OPTION(MAXDOP 1);

INSERT #C SELECT N'claim_values_differ',0,COUNT_BIG(*) FROM silver.claims c JOIN gold.fact_expense f ON f.claim_id=c.claim_id WHERE f.claimed_amount<>c.amount OR f.claim_status<>c.status OR f.policy_violation<>c.policy_violation OPTION(MAXDOP 1);

INSERT #C SELECT N'reimbursement_values_differ',0,COUNT_BIG(*) FROM silver.reimbursements r LEFT JOIN gold.fact_expense f ON f.claim_id=r.claim_id WHERE f.claim_id IS NULL OR f.reimbursement_id IS NULL OR f.reimbursement_id<>r.reimbursement_id OR f.approved_amount<>r.approved_amount OR f.paid_amount<>COALESCE(r.paid_amount,0) OR f.outstanding_amount<>r.outstanding_amount OR f.reimbursement_status IS NULL OR f.reimbursement_status<>r.reimbursement_status OPTION(MAXDOP 1);

INSERT #C SELECT N'anomaly_values_differ',0,COUNT_BIG(*) FROM silver.anomaly_labels a LEFT JOIN gold.fact_expense f ON f.claim_id=a.claim_id WHERE f.claim_id IS NULL OR f.synthetic_anomaly_pattern IS NULL OR f.synthetic_anomaly_pattern<>a.pattern OR f.anomaly_source_claim_id IS NULL OR f.anomaly_source_claim_id<>a.source_claim_id OPTION(MAXDOP 1);

INSERT #C SELECT N'fact_grain_duplicate_reimbursements',0,COUNT_BIG(*) FROM (SELECT reimbursement_id FROM gold.fact_expense WHERE reimbursement_id IS NOT NULL GROUP BY reimbursement_id HAVING COUNT_BIG(*)>1) x OPTION(MAXDOP 1);

INSERT #C SELECT N'budget_not_month_start',0,COUNT_BIG(*) FROM gold.fact_budget b JOIN gold.dim_date d ON d.date_key=b.month_date_key WHERE DAY(d.calendar_date)<>1 OPTION(MAXDOP 1);

INSERT #C SELECT N'trusted_gold_foreign_keys',7,COUNT_BIG(*) FROM sys.foreign_keys WHERE SCHEMA_NAME(schema_id)=N'gold' AND is_disabled=0 AND is_not_trusted=0 OPTION(MAXDOP 1);

INSERT #C SELECT N'gold_primary_keys',7,COUNT_BIG(*) FROM sys.key_constraints WHERE SCHEMA_NAME(schema_id)=N'gold' AND type='PK' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_approved',467093,COUNT_BIG(*) FROM gold.fact_expense WHERE claim_status=N'Approved' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_rejected',31883,COUNT_BIG(*) FROM gold.fact_expense WHERE claim_status=N'Rejected' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_pending',1024,COUNT_BIG(*) FROM gold.fact_expense WHERE claim_status=N'Pending' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_paid',466702,COUNT_BIG(*) FROM gold.fact_expense WHERE reimbursement_status=N'Paid' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_awaiting_payment',391,COUNT_BIG(*) FROM gold.fact_expense WHERE reimbursement_status=N'Awaiting Payment' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_policy_violations',23734,COUNT_BIG(*) FROM gold.fact_expense WHERE policy_violation=1 OPTION(MAXDOP 1);

INSERT #C SELECT N'python_anomaly_labels',2500,COUNT_BIG(*) FROM gold.fact_expense WHERE synthetic_anomaly_pattern IS NOT NULL OPTION(MAXDOP 1);

INSERT #C SELECT N'python_paid_over_30_days',45076,COUNT_BIG(*) FROM gold.fact_expense WHERE paid_turnaround_days>30 OPTION(MAXDOP 1);

INSERT #C SELECT N'python_anomaly_exact_duplicate',1257,COUNT_BIG(*) FROM gold.fact_expense WHERE synthetic_anomaly_pattern=N'Exact duplicate' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_anomaly_near_duplicate',464,COUNT_BIG(*) FROM gold.fact_expense WHERE synthetic_anomaly_pattern=N'Near duplicate' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_anomaly_cross_employee_duplicate',383,COUNT_BIG(*) FROM gold.fact_expense WHERE synthetic_anomaly_pattern=N'Cross-employee duplicate' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_anomaly_split_expense',396,COUNT_BIG(*) FROM gold.fact_expense WHERE synthetic_anomaly_pattern=N'Split expense' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_claimed_inr',1438093279.91,SUM(claimed_amount) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #C SELECT N'python_approved_inr',1259573008.32,SUM(approved_amount) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #C SELECT N'python_paid_inr',1258508635.20,SUM(paid_amount) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #C SELECT N'python_outstanding_inr',1064373.12,SUM(outstanding_amount) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #C SELECT N'approved_minus_paid_outstanding',0,CONVERT(decimal(19,2),SUM(approved_amount))-CONVERT(decimal(19,2),SUM(paid_amount))-CONVERT(decimal(19,2),SUM(outstanding_amount)) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #C SELECT N'python_budget_inr',1252038018.44,SUM(budget_amount) FROM gold.fact_budget OPTION(MAXDOP 1);

INSERT #C SELECT N'python_budget_utilization_pct',100.6018,ROUND(100.0*CONVERT(decimal(19,4),(SELECT SUM(approved_amount) FROM gold.fact_expense))/NULLIF(CONVERT(decimal(19,4),(SELECT SUM(budget_amount) FROM gold.fact_budget)),0),4) OPTION(MAXDOP 1);

INSERT #C SELECT N'python_approval_rate_pct',93.4186,ROUND(100.0*SUM(CONVERT(bigint,CASE WHEN claim_status=N'Approved' THEN 1 ELSE 0 END))/NULLIF(COUNT_BIG(*),0),4) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #C SELECT N'python_violation_rate_pct',4.7468,ROUND(100.0*SUM(CONVERT(bigint,policy_violation))/NULLIF(COUNT_BIG(*),0),4) FROM gold.fact_expense OPTION(MAXDOP 1);

INSERT #C SELECT N'python_avg_approval_days',8.8091,ROUND(AVG(CONVERT(decimal(19,6),approval_days)),4) FROM gold.fact_expense WHERE claim_status=N'Approved' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_avg_paid_turnaround_days',19.0609,ROUND(AVG(CONVERT(decimal(19,6),paid_turnaround_days)),4) FROM gold.fact_expense WHERE reimbursement_status=N'Paid' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_claimed_2023',418613864.37,SUM(f.claimed_amount) FROM gold.fact_expense f JOIN gold.dim_date d ON f.expense_date_key=d.date_key WHERE d.[year]=2023 OPTION(MAXDOP 1);

INSERT #C SELECT N'python_claimed_2024',478296498.37,SUM(f.claimed_amount) FROM gold.fact_expense f JOIN gold.dim_date d ON f.expense_date_key=d.date_key WHERE d.[year]=2024 OPTION(MAXDOP 1);

INSERT #C SELECT N'python_claimed_2025',541182917.17,SUM(f.claimed_amount) FROM gold.fact_expense f JOIN gold.dim_date d ON f.expense_date_key=d.date_key WHERE d.[year]=2025 OPTION(MAXDOP 1);

INSERT #C SELECT N'python_sales_claimed',504098398.09,SUM(f.claimed_amount) FROM gold.fact_expense f JOIN gold.dim_department d ON f.department_key=d.department_key WHERE d.department_name=N'Sales' OPTION(MAXDOP 1);

INSERT #C SELECT N'python_airfare_claimed',496163885.70,SUM(f.claimed_amount) FROM gold.fact_expense f JOIN gold.dim_category c ON f.category_key=c.category_key WHERE c.category_name=N'Airfare' OPTION(MAXDOP 1);

SELECT f.department_key,d.month_start,SUM(f.approved_amount) AS approved_amount
INTO #M FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key
GROUP BY f.department_key,d.month_start OPTION(MAXDOP 1);

INSERT #C SELECT N'python_department_months_over_budget',179,COUNT_BIG(*) FROM gold.fact_budget b JOIN gold.dim_date d ON d.date_key=b.month_date_key LEFT JOIN #M m ON m.department_key=b.department_key AND m.month_start=d.calendar_date WHERE COALESCE(m.approved_amount,0)>b.budget_amount OPTION(MAXDOP 1);

INSERT #C SELECT N'approved_budget_attribution_difference',0,CONVERT(decimal(19,2),(SELECT SUM(approved_amount) FROM gold.fact_expense))-CONVERT(decimal(19,2),SUM(m.approved_amount)) FROM #M m JOIN gold.dim_date d ON d.calendar_date=m.month_start JOIN gold.fact_budget b ON b.department_key=m.department_key AND b.month_date_key=d.date_key OPTION(MAXDOP 1);

INSERT #C SELECT N'python_months',36,COUNT_BIG(*) FROM (SELECT month_start FROM #M GROUP BY month_start) x OPTION(MAXDOP 1);

SELECT check_name,expected_value,actual_value,CONVERT(varchar(4),CASE WHEN actual_value=expected_value THEN 'PASS' ELSE 'FAIL' END) status
FROM #C ORDER BY check_name;
END;
GO
