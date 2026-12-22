USE ExpenseAnalyticsDB;
GO
CREATE OR ALTER PROCEDURE audit.usp_validate_silver
AS
BEGIN
SET NOCOUNT ON;
CREATE TABLE #Checks (
    check_name nvarchar(150) PRIMARY KEY,
    expected_value decimal(38,4) NOT NULL,
    actual_value decimal(38,4) NULL
);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_departments', 10, COUNT_BIG(*) FROM bronze.departments OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_departments', 10, COUNT_BIG(*) FROM silver.departments OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_departments', 0, (SELECT COUNT_BIG(*) FROM bronze.departments)-(SELECT COUNT_BIG(*) FROM silver.departments) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_categories', 9, COUNT_BIG(*) FROM bronze.categories OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_categories', 9, COUNT_BIG(*) FROM silver.categories OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_categories', 0, (SELECT COUNT_BIG(*) FROM bronze.categories)-(SELECT COUNT_BIG(*) FROM silver.categories) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_employees', 30000, COUNT_BIG(*) FROM bronze.employees OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_employees', 30000, COUNT_BIG(*) FROM silver.employees OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_employees', 0, (SELECT COUNT_BIG(*) FROM bronze.employees)-(SELECT COUNT_BIG(*) FROM silver.employees) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_vendors', 2000, COUNT_BIG(*) FROM bronze.vendors OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_vendors', 2000, COUNT_BIG(*) FROM silver.vendors OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_vendors', 0, (SELECT COUNT_BIG(*) FROM bronze.vendors)-(SELECT COUNT_BIG(*) FROM silver.vendors) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_dates', 1186, COUNT_BIG(*) FROM bronze.dates OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_dates', 1186, COUNT_BIG(*) FROM silver.dates OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_dates', 0, (SELECT COUNT_BIG(*) FROM bronze.dates)-(SELECT COUNT_BIG(*) FROM silver.dates) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_budgets', 360, COUNT_BIG(*) FROM bronze.budgets OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_budgets', 360, COUNT_BIG(*) FROM silver.budgets OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_budgets', 0, (SELECT COUNT_BIG(*) FROM bronze.budgets)-(SELECT COUNT_BIG(*) FROM silver.budgets) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_claims', 500000, COUNT_BIG(*) FROM bronze.claims OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_claims', 500000, COUNT_BIG(*) FROM silver.claims OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_claims', 0, (SELECT COUNT_BIG(*) FROM bronze.claims)-(SELECT COUNT_BIG(*) FROM silver.claims) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_reimbursements', 467093, COUNT_BIG(*) FROM bronze.reimbursements OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_reimbursements', 467093, COUNT_BIG(*) FROM silver.reimbursements OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_reimbursements', 0, (SELECT COUNT_BIG(*) FROM bronze.reimbursements)-(SELECT COUNT_BIG(*) FROM silver.reimbursements) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'bronze_rows_anomaly_labels', 2500, COUNT_BIG(*) FROM bronze.anomaly_labels OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'silver_rows_anomaly_labels', 2500, COUNT_BIG(*) FROM silver.anomaly_labels OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'row_difference_anomaly_labels', 0, (SELECT COUNT_BIG(*) FROM bronze.anomaly_labels)-(SELECT COUNT_BIG(*) FROM silver.anomaly_labels) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_departments', 0, COUNT_BIG(*) FROM bronze.departments b WHERE NOT EXISTS (SELECT 1 FROM silver.departments s WHERE s.[department_id]=NULLIF(LTRIM(RTRIM(b.[department_id])),N'')) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_categories', 0, COUNT_BIG(*) FROM bronze.categories b WHERE NOT EXISTS (SELECT 1 FROM silver.categories s WHERE s.[category_id]=NULLIF(LTRIM(RTRIM(b.[category_id])),N'')) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_employees', 0, COUNT_BIG(*) FROM bronze.employees b WHERE NOT EXISTS (SELECT 1 FROM silver.employees s WHERE s.[employee_id]=NULLIF(LTRIM(RTRIM(b.[employee_id])),N'')) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_vendors', 0, COUNT_BIG(*) FROM bronze.vendors b WHERE NOT EXISTS (SELECT 1 FROM silver.vendors s WHERE s.[vendor_id]=NULLIF(LTRIM(RTRIM(b.[vendor_id])),N'')) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_dates', 0, COUNT_BIG(*) FROM bronze.dates b WHERE NOT EXISTS (SELECT 1 FROM silver.dates s WHERE s.[date]=CONVERT(date,NULLIF(LTRIM(RTRIM(b.[date])),N''))) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_budgets', 0, COUNT_BIG(*) FROM bronze.budgets b WHERE NOT EXISTS (SELECT 1 FROM silver.budgets s WHERE s.[department_id]=NULLIF(LTRIM(RTRIM(b.[department_id])),N'') AND s.[year]=CONVERT(smallint,NULLIF(LTRIM(RTRIM(b.[year])),N'')) AND s.[month]=CONVERT(tinyint,NULLIF(LTRIM(RTRIM(b.[month])),N''))) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_claims', 0, COUNT_BIG(*) FROM bronze.claims b WHERE NOT EXISTS (SELECT 1 FROM silver.claims s WHERE s.[claim_id]=NULLIF(LTRIM(RTRIM(b.[claim_id])),N'')) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_reimbursements', 0, COUNT_BIG(*) FROM bronze.reimbursements b WHERE NOT EXISTS (SELECT 1 FROM silver.reimbursements s WHERE s.[reimbursement_id]=NULLIF(LTRIM(RTRIM(b.[reimbursement_id])),N'')) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'missing_source_key_anomaly_labels', 0, COUNT_BIG(*) FROM bronze.anomaly_labels b WHERE NOT EXISTS (SELECT 1 FROM silver.anomaly_labels s WHERE s.[claim_id]=NULLIF(LTRIM(RTRIM(b.[claim_id])),N'')) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'trusted_foreign_keys', 12, COUNT_BIG(*) FROM sys.foreign_keys WHERE SCHEMA_NAME(schema_id)=N'silver' AND is_disabled=0 AND is_not_trusted=0 AND name IN (N'FK_silver_employees_department_id',N'FK_silver_employees_manager_id',N'FK_silver_vendors_category_id',N'FK_silver_budgets_department_id',N'FK_silver_claims_employee_id',N'FK_silver_claims_category_id',N'FK_silver_claims_vendor_id',N'FK_silver_claims_expense_date',N'FK_silver_claims_submission_date',N'FK_silver_reimbursements_claim_id',N'FK_silver_anomaly_labels_source_claim_id',N'FK_silver_anomaly_labels_claim_id') OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'trusted_check_constraints', 16, COUNT_BIG(*) FROM sys.check_constraints WHERE SCHEMA_NAME(schema_id)=N'silver' AND is_disabled=0 AND is_not_trusted=0 AND name IN (N'CK_silver_categories_positive_limit',N'CK_silver_dates_calendar_parts',N'CK_silver_budgets_month_domain',N'CK_silver_budgets_positive_budget',N'CK_silver_claims_positive_amounts',N'CK_silver_claims_submission_order',N'CK_silver_claims_status_domain',N'CK_silver_claims_decision_consistency',N'CK_silver_claims_rejection_consistency',N'CK_silver_claims_policy_flag',N'CK_silver_claims_late_flag',N'CK_silver_claims_receipt_flag',N'CK_silver_reimbursements_approved_positive',N'CK_silver_reimbursements_payment_consistency',N'CK_silver_anomaly_labels_pattern_domain',N'CK_silver_anomaly_labels_distinct_claims') OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'primary_keys', 9, COUNT_BIG(*) FROM sys.key_constraints WHERE SCHEMA_NAME(schema_id)=N'silver' AND type='PK' AND name IN (N'PK_silver_departments',N'PK_silver_categories',N'PK_silver_employees',N'PK_silver_vendors',N'PK_silver_dates',N'PK_silver_budgets',N'PK_silver_claims',N'PK_silver_reimbursements',N'PK_silver_anomaly_labels') OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'unique_reimbursement_claim', 1, COUNT_BIG(*) FROM sys.key_constraints WHERE SCHEMA_NAME(schema_id)=N'silver' AND type='UQ' AND name=N'UQ_silver_reimbursements_claim' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_approved', 467093, COUNT_BIG(*) FROM silver.claims WHERE status=N'Approved' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_rejected', 31883, COUNT_BIG(*) FROM silver.claims WHERE status=N'Rejected' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_pending', 1024, COUNT_BIG(*) FROM silver.claims WHERE status=N'Pending' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_policy_violations', 23734, COUNT_BIG(*) FROM silver.claims WHERE policy_violation=1 OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_missing_vendor', 5009, COUNT_BIG(*) FROM silver.claims WHERE vendor_id IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_missing_receipt', 14879, COUNT_BIG(*) FROM silver.claims WHERE receipt_no IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_paid', 466702, COUNT_BIG(*) FROM silver.reimbursements WHERE reimbursement_status=N'Paid' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_awaiting_payment', 391, COUNT_BIG(*) FROM silver.reimbursements WHERE reimbursement_status=N'Awaiting Payment' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_anomaly_exact_duplicate', 1257, COUNT_BIG(*) FROM silver.anomaly_labels WHERE pattern=N'Exact duplicate' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_anomaly_near_duplicate', 464, COUNT_BIG(*) FROM silver.anomaly_labels WHERE pattern=N'Near duplicate' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_anomaly_cross_employee_duplicate', 383, COUNT_BIG(*) FROM silver.anomaly_labels WHERE pattern=N'Cross-employee duplicate' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_anomaly_split_expense', 396, COUNT_BIG(*) FROM silver.anomaly_labels WHERE pattern=N'Split expense' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_claimed_inr', 1438093279.91, SUM(amount) FROM silver.claims OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_approved_inr', 1259573008.32, SUM(approved_amount) FROM silver.reimbursements OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_paid_inr', 1258508635.20, SUM(paid_amount) FROM silver.reimbursements WHERE reimbursement_status=N'Paid' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_outstanding_inr', 1064373.12, SUM(outstanding_amount) FROM silver.reimbursements OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'approved_minus_paid_outstanding', 0, CONVERT(decimal(19,2),SUM(approved_amount))-CONVERT(decimal(19,2),SUM(COALESCE(paid_amount,0)))-CONVERT(decimal(19,2),SUM(outstanding_amount)) FROM silver.reimbursements OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_approval_rate_pct', 93.4186, ROUND(100.0*SUM(CONVERT(bigint,CASE WHEN status=N'Approved' THEN 1 ELSE 0 END))/NULLIF(COUNT_BIG(*),0),4) FROM silver.claims OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_violation_rate_pct', 4.7468, ROUND(100.0*SUM(CONVERT(bigint,policy_violation))/NULLIF(COUNT_BIG(*),0),4) FROM silver.claims OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_avg_approval_days', 8.8091, ROUND(AVG(CONVERT(decimal(19,6),approval_days)),4) FROM silver.claims WHERE status=N'Approved' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_avg_paid_turnaround_days', 19.0609, ROUND(AVG(CONVERT(decimal(19,6),DATEDIFF(day,c.submission_date,r.payment_date))),4) FROM silver.reimbursements r JOIN silver.claims c ON c.claim_id=r.claim_id WHERE r.reimbursement_status=N'Paid' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_paid_over_30_days', 45076, COUNT_BIG(*) FROM silver.reimbursements r JOIN silver.claims c ON c.claim_id=r.claim_id WHERE r.reimbursement_status=N'Paid' AND DATEDIFF(day,c.submission_date,r.payment_date)>30 OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_budget_inr', 1252038018.44, SUM(budget_amount) FROM silver.budgets OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_budget_utilization_pct', 100.6018, ROUND(100.0*CONVERT(decimal(19,4),(SELECT SUM(approved_amount) FROM silver.reimbursements))/NULLIF(CONVERT(decimal(19,4),(SELECT SUM(budget_amount) FROM silver.budgets)),0),4) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_months', 36, COUNT_BIG(*) FROM (SELECT expense_month FROM silver.claims GROUP BY expense_month) x OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_claimed_2023', 418613864.37, SUM(amount) FROM silver.claims WHERE expense_date>='20230101' AND expense_date<'20240101' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_claimed_2024', 478296498.37, SUM(amount) FROM silver.claims WHERE expense_date>='20240101' AND expense_date<'20250101' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_claimed_2025', 541182917.17, SUM(amount) FROM silver.claims WHERE expense_date>='20250101' AND expense_date<'20260101' OPTION (MAXDOP 1);

SELECT e.department_id,c.expense_month,SUM(r.approved_amount) approved_total
INTO #MonthlyApproved
FROM silver.reimbursements r JOIN silver.claims c ON c.claim_id=r.claim_id
JOIN silver.employees e ON e.employee_id=c.employee_id
GROUP BY e.department_id,c.expense_month OPTION(MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_department_months_over_budget', 179, COUNT_BIG(*) FROM silver.budgets b LEFT JOIN #MonthlyApproved m ON m.department_id=b.department_id AND m.expense_month=b.budget_month WHERE COALESCE(m.approved_total,0)>b.budget_amount OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'approved_budget_attribution_difference', 0, CONVERT(decimal(19,2),(SELECT SUM(approved_amount) FROM silver.reimbursements))-CONVERT(decimal(19,2),SUM(approved_total)) FROM #MonthlyApproved OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_sales_claimed', 504098398.09, SUM(c.amount) FROM silver.claims c JOIN silver.employees e ON e.employee_id=c.employee_id JOIN silver.departments d ON d.department_id=e.department_id WHERE d.department_name=N'Sales' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_airfare_claimed', 496163885.70, SUM(c.amount) FROM silver.claims c JOIN silver.categories k ON k.category_id=c.category_id WHERE k.category_name=N'Airfare' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'reimbursement_claim_consistency', 0, COUNT_BIG(*) FROM silver.reimbursements r JOIN silver.claims c ON c.claim_id=r.claim_id WHERE c.status<>N'Approved' OR c.decision_date IS NULL OR r.approval_date<>c.decision_date OR r.approved_amount>c.amount OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'approved_without_reimbursement', 0, COUNT_BIG(*) FROM silver.claims c WHERE c.status=N'Approved' AND NOT EXISTS (SELECT 1 FROM silver.reimbursements r WHERE r.claim_id=c.claim_id) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'expense_before_hire', 0, COUNT_BIG(*) FROM silver.claims c JOIN silver.employees e ON e.employee_id=c.employee_id WHERE c.expense_date<e.hire_date OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'policy_limit_flag_consistency', 0, COUNT_BIG(*) FROM silver.claims c JOIN silver.categories k ON k.category_id=c.category_id WHERE c.over_limit<>CASE WHEN c.amount>k.policy_limit THEN 1 ELSE 0 END OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'expense_date_range', 0, COUNT_BIG(*) FROM silver.claims WHERE expense_date<'20230101' OR expense_date>'20251231' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'paid_after_cutoff', 0, COUNT_BIG(*) FROM silver.reimbursements WHERE payment_date>'20260331' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'decision_after_cutoff', 0, COUNT_BIG(*) FROM silver.claims WHERE decision_date>'20260331' OPTION (MAXDOP 1);

SELECT check_name,expected_value,actual_value,
       CONVERT(varchar(4),CASE WHEN actual_value=expected_value THEN 'PASS' ELSE 'FAIL' END) AS status
FROM #Checks ORDER BY check_name;
END;
GO
