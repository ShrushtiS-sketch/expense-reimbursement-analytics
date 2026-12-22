USE ExpenseAnalyticsDB;
GO
CREATE OR ALTER PROCEDURE audit.usp_validate_bronze_quality
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) = 2
    THROW 51080, 'Run with autocommit and no open transaction.', 1;
DECLARE @run bigint, @lock int, @checks int, @passed int, @failed int;
EXEC @lock = sys.sp_getapplock @Resource=N'bronze_quality_validation',
    @LockMode='Exclusive', @LockOwner='Session', @LockTimeout=0;
IF @lock < 0 THROW 51081, 'A quality validation is already running.', 1;
BEGIN TRY
INSERT audit.bronze_quality_runs(status) VALUES ('STARTED');
SET @run = CONVERT(bigint,SCOPE_IDENTITY());
CREATE TABLE #Checks (
    check_name nvarchar(150) NOT NULL PRIMARY KEY,
    expected_value decimal(38,4) NOT NULL,
    actual_value decimal(38,4) NULL
);
RAISERROR(N'Stage 1: ingestion and source counts',0,1) WITH NOWAIT;

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_departments', 10, COUNT_BIG(*) FROM bronze.departments OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_categories', 9, COUNT_BIG(*) FROM bronze.categories OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_employees', 30000, COUNT_BIG(*) FROM bronze.employees OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_vendors', 2000, COUNT_BIG(*) FROM bronze.vendors OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_dates', 1186, COUNT_BIG(*) FROM bronze.dates OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_budgets', 360, COUNT_BIG(*) FROM bronze.budgets OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_claims', 500000, COUNT_BIG(*) FROM bronze.claims OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_reimbursements', 467093, COUNT_BIG(*) FROM bronze.reimbursements OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'rows_anomaly_labels', 2500, COUNT_BIG(*) FROM bronze.anomaly_labels OPTION (MAXDOP 1);

DECLARE @load_run bigint = (SELECT MAX(run_id) FROM audit.bronze_load_runs WHERE status='SUCCESS');

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'successful_load_exists', 1, COUNT_BIG(*) FROM audit.bronze_load_runs WHERE run_id=@load_run OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'loaded_files', 21, COUNT_BIG(*) FROM audit.bronze_load_files WHERE run_id=@load_run OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'file_expected_rows', 1003158, SUM(CONVERT(bigint,expected_rows)) FROM audit.bronze_load_files WHERE run_id=@load_run OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'file_loaded_rows', 1003158, SUM(CONVERT(bigint,loaded_rows)) FROM audit.bronze_load_files WHERE run_id=@load_run OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'file_row_mismatches', 0, COUNT_BIG(*) FROM audit.bronze_load_files WHERE run_id=@load_run AND (expected_rows IS NULL OR loaded_rows IS NULL OR loaded_rows<>expected_rows) OPTION (MAXDOP 1);

IF EXISTS(SELECT 1 FROM #Checks WHERE actual_value IS NULL OR actual_value<>expected_value)
    GOTO FinishChecks;
RAISERROR(N'Stage 2: materialize narrow typed work tables',0,1) WITH NOWAIT;

SELECT NULLIF(LTRIM(RTRIM([department_id])),N'') AS [department_id],
       NULLIF(LTRIM(RTRIM([department_name])),N'') AS [department_name],
       NULLIF(LTRIM(RTRIM([business_unit])),N'') AS [business_unit]
INTO #D FROM bronze.departments OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_D ON #D ([department_id]) WITH (MAXDOP=1);

SELECT NULLIF(LTRIM(RTRIM([category_id])),N'') AS [category_id],
       NULLIF(LTRIM(RTRIM([category_name])),N'') AS [category_name],
       TRY_CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM([policy_limit])),N'')) AS [policy_limit]
INTO #K FROM bronze.categories OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_K ON #K ([category_id]) WITH (MAXDOP=1);

SELECT NULLIF(LTRIM(RTRIM([employee_id])),N'') AS [employee_id],
       NULLIF(LTRIM(RTRIM([department_id])),N'') AS [department_id],
       TRY_CONVERT(date,NULLIF(LTRIM(RTRIM([hire_date])),N''),23) AS [hire_date],
       NULLIF(LTRIM(RTRIM([employee_name])),N'') AS [employee_name],
       NULLIF(LTRIM(RTRIM([location])),N'') AS [location],
       NULLIF(LTRIM(RTRIM([grade])),N'') AS [grade],
       NULLIF(LTRIM(RTRIM([manager_id])),N'') AS [manager_id],
       NULLIF(LTRIM(RTRIM([country])),N'') AS [country],
       CASE LOWER(NULLIF(LTRIM(RTRIM([is_manager])),N'')) WHEN N'true' THEN 1 WHEN N'false' THEN 0 WHEN N'1' THEN 1 WHEN N'0' THEN 0 END AS [is_manager]
INTO #E FROM bronze.employees OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_E ON #E ([employee_id]) WITH (MAXDOP=1);

SELECT NULLIF(LTRIM(RTRIM([vendor_id])),N'') AS [vendor_id],
       NULLIF(LTRIM(RTRIM([category_id])),N'') AS [category_id],
       NULLIF(LTRIM(RTRIM([vendor_name])),N'') AS [vendor_name],
       NULLIF(LTRIM(RTRIM([city])),N'') AS [city]
INTO #V FROM bronze.vendors OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_V ON #V ([vendor_id]) WITH (MAXDOP=1);

SELECT TRY_CONVERT(date,NULLIF(LTRIM(RTRIM([date])),N''),23) AS [date],
       TRY_CONVERT(int,NULLIF(LTRIM(RTRIM([year])),N'')) AS [year],
       TRY_CONVERT(int,NULLIF(LTRIM(RTRIM([month])),N'')) AS [month]
INTO #T FROM bronze.dates OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_T ON #T ([date]) WITH (MAXDOP=1);

SELECT NULLIF(LTRIM(RTRIM([department_id])),N'') AS [department_id],
       TRY_CONVERT(int,NULLIF(LTRIM(RTRIM([year])),N'')) AS [year],
       TRY_CONVERT(int,NULLIF(LTRIM(RTRIM([month])),N'')) AS [month],
       TRY_CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM([budget_amount])),N'')) AS [budget_amount]
INTO #B FROM bronze.budgets OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_B ON #B (department_id, [year], [month]) WITH (MAXDOP=1);

SELECT NULLIF(LTRIM(RTRIM([claim_id])),N'') AS [claim_id],
       NULLIF(LTRIM(RTRIM([employee_id])),N'') AS [employee_id],
       NULLIF(LTRIM(RTRIM([category_id])),N'') AS [category_id],
       NULLIF(LTRIM(RTRIM([vendor_id])),N'') AS [vendor_id],
       TRY_CONVERT(date,NULLIF(LTRIM(RTRIM([expense_date])),N''),23) AS [expense_date],
       TRY_CONVERT(date,NULLIF(LTRIM(RTRIM([submission_date])),N''),23) AS [submission_date],
       TRY_CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM([amount])),N'')) AS [amount],
       NULLIF(LTRIM(RTRIM([payment_method])),N'') AS [payment_method],
       NULLIF(LTRIM(RTRIM([receipt_no])),N'') AS [receipt_no],
       NULLIF(LTRIM(RTRIM([original_currency])),N'') AS [original_currency],
       TRY_CONVERT(decimal(19,6),NULLIF(LTRIM(RTRIM([exchange_rate])),N'')) AS [exchange_rate],
       TRY_CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM([original_amount])),N'')) AS [original_amount],
       CASE LOWER(NULLIF(LTRIM(RTRIM([over_limit])),N'')) WHEN N'true' THEN 1 WHEN N'false' THEN 0 WHEN N'1' THEN 1 WHEN N'0' THEN 0 END AS [over_limit],
       CASE LOWER(NULLIF(LTRIM(RTRIM([late_submission])),N'')) WHEN N'true' THEN 1 WHEN N'false' THEN 0 WHEN N'1' THEN 1 WHEN N'0' THEN 0 END AS [late_submission],
       CASE LOWER(NULLIF(LTRIM(RTRIM([missing_required_receipt])),N'')) WHEN N'true' THEN 1 WHEN N'false' THEN 0 WHEN N'1' THEN 1 WHEN N'0' THEN 0 END AS [missing_required_receipt],
       CASE LOWER(NULLIF(LTRIM(RTRIM([policy_violation])),N'')) WHEN N'true' THEN 1 WHEN N'false' THEN 0 WHEN N'1' THEN 1 WHEN N'0' THEN 0 END AS [policy_violation],
       NULLIF(LTRIM(RTRIM([status])),N'') AS [status],
       TRY_CONVERT(date,NULLIF(LTRIM(RTRIM([decision_date])),N''),23) AS [decision_date],
       NULLIF(LTRIM(RTRIM([rejection_reason])),N'') AS [rejection_reason],
       CASE WHEN NULLIF(LTRIM(RTRIM([decision_date])),N'') IS NULL THEN 0 ELSE 1 END AS [decision_date_present]
INTO #C FROM bronze.claims OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_C ON #C ([claim_id]) WITH (MAXDOP=1);

SELECT NULLIF(LTRIM(RTRIM([reimbursement_id])),N'') AS [reimbursement_id],
       NULLIF(LTRIM(RTRIM([claim_id])),N'') AS [claim_id],
       TRY_CONVERT(date,NULLIF(LTRIM(RTRIM([approval_date])),N''),23) AS [approval_date],
       TRY_CONVERT(date,NULLIF(LTRIM(RTRIM([payment_date])),N''),23) AS [payment_date],
       TRY_CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM([paid_amount])),N'')) AS [paid_amount],
       NULLIF(LTRIM(RTRIM([reimbursement_status])),N'') AS [reimbursement_status],
       TRY_CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM([approved_amount])),N'')) AS [approved_amount],
       CASE WHEN NULLIF(LTRIM(RTRIM([payment_date])),N'') IS NULL THEN 0 ELSE 1 END AS [payment_date_present],
       CASE WHEN NULLIF(LTRIM(RTRIM([paid_amount])),N'') IS NULL THEN 0 ELSE 1 END AS [paid_amount_present]
INTO #R FROM bronze.reimbursements OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_R ON #R ([claim_id]) WITH (MAXDOP=1);

SELECT NULLIF(LTRIM(RTRIM([claim_id])),N'') AS [claim_id],
       NULLIF(LTRIM(RTRIM([source_claim_id])),N'') AS [source_claim_id],
       NULLIF(LTRIM(RTRIM([pattern])),N'') AS [pattern]
INTO #A FROM bronze.anomaly_labels OPTION(MAXDOP 1);

CREATE CLUSTERED INDEX IX_A ON #A ([claim_id]) WITH (MAXDOP=1);

RAISERROR(N'Stage 3: required values and keys',0,1) WITH NOWAIT;

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_departments', 0, COUNT_BIG(*) FROM #D WHERE [department_id] IS NULL OR [department_name] IS NULL OR [business_unit] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_departments', 0, COUNT_BIG(*) FROM (SELECT department_id FROM #D GROUP BY department_id HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_categories', 0, COUNT_BIG(*) FROM #K WHERE [category_id] IS NULL OR [category_name] IS NULL OR [policy_limit] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_categories', 0, COUNT_BIG(*) FROM (SELECT category_id FROM #K GROUP BY category_id HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_employees', 0, COUNT_BIG(*) FROM #E WHERE [employee_id] IS NULL OR [department_id] IS NULL OR [hire_date] IS NULL OR [employee_name] IS NULL OR [location] IS NULL OR [grade] IS NULL OR [country] IS NULL OR [is_manager] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_employees', 0, COUNT_BIG(*) FROM (SELECT employee_id FROM #E GROUP BY employee_id HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_vendors', 0, COUNT_BIG(*) FROM #V WHERE [vendor_id] IS NULL OR [category_id] IS NULL OR [vendor_name] IS NULL OR [city] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_vendors', 0, COUNT_BIG(*) FROM (SELECT vendor_id FROM #V GROUP BY vendor_id HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_dates', 0, COUNT_BIG(*) FROM #T WHERE [date] IS NULL OR [year] IS NULL OR [month] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_dates', 0, COUNT_BIG(*) FROM (SELECT [date] FROM #T GROUP BY [date] HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_budgets', 0, COUNT_BIG(*) FROM #B WHERE [department_id] IS NULL OR [year] IS NULL OR [month] IS NULL OR [budget_amount] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_budgets', 0, COUNT_BIG(*) FROM (SELECT department_id, [year], [month] FROM #B GROUP BY department_id, [year], [month] HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_claims', 0, COUNT_BIG(*) FROM #C WHERE [claim_id] IS NULL OR [employee_id] IS NULL OR [category_id] IS NULL OR [expense_date] IS NULL OR [submission_date] IS NULL OR [amount] IS NULL OR [payment_method] IS NULL OR [original_currency] IS NULL OR [exchange_rate] IS NULL OR [original_amount] IS NULL OR [over_limit] IS NULL OR [late_submission] IS NULL OR [missing_required_receipt] IS NULL OR [policy_violation] IS NULL OR [status] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_claims', 0, COUNT_BIG(*) FROM (SELECT claim_id FROM #C GROUP BY claim_id HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_reimbursements', 0, COUNT_BIG(*) FROM #R WHERE [reimbursement_id] IS NULL OR [claim_id] IS NULL OR [approval_date] IS NULL OR [reimbursement_status] IS NULL OR [approved_amount] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_reimbursements', 0, COUNT_BIG(*) FROM (SELECT claim_id FROM #R GROUP BY claim_id HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'required_anomaly_labels', 0, COUNT_BIG(*) FROM #A WHERE [claim_id] IS NULL OR [source_claim_id] IS NULL OR [pattern] IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_key_anomaly_labels', 0, COUNT_BIG(*) FROM (SELECT claim_id FROM #A GROUP BY claim_id HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'duplicate_reimbursement_id', 0, COUNT_BIG(*) FROM (SELECT reimbursement_id FROM #R GROUP BY reimbursement_id HAVING COUNT_BIG(*) > 1) d OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'invalid_optional_decision_date', 0, COUNT_BIG(*) FROM #C WHERE decision_date_present=1 AND decision_date IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'invalid_optional_payment_date', 0, COUNT_BIG(*) FROM #R WHERE payment_date_present=1 AND payment_date IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'invalid_optional_paid_amount', 0, COUNT_BIG(*) FROM #R WHERE paid_amount_present=1 AND paid_amount IS NULL OPTION (MAXDOP 1);

IF EXISTS(SELECT 1 FROM #Checks WHERE actual_value IS NULL OR actual_value<>expected_value)
    GOTO FinishChecks;
RAISERROR(N'Stage 4: references and business rules',0,1) WITH NOWAIT;

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_employee_department', 0, COUNT_BIG(*) FROM #E a WHERE NOT EXISTS (SELECT 1 FROM #D b WHERE a.[department_id]=b.[department_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_employee_manager', 0, COUNT_BIG(*) FROM #E a WHERE a.[manager_id] IS NOT NULL AND NOT EXISTS (SELECT 1 FROM #E b WHERE a.[manager_id]=b.[employee_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_vendor_category', 0, COUNT_BIG(*) FROM #V a WHERE NOT EXISTS (SELECT 1 FROM #K b WHERE a.[category_id]=b.[category_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_budget_department', 0, COUNT_BIG(*) FROM #B a WHERE NOT EXISTS (SELECT 1 FROM #D b WHERE a.[department_id]=b.[department_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_claim_employee', 0, COUNT_BIG(*) FROM #C a WHERE NOT EXISTS (SELECT 1 FROM #E b WHERE a.[employee_id]=b.[employee_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_claim_category', 0, COUNT_BIG(*) FROM #C a WHERE NOT EXISTS (SELECT 1 FROM #K b WHERE a.[category_id]=b.[category_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_claim_vendor', 0, COUNT_BIG(*) FROM #C a WHERE a.[vendor_id] IS NOT NULL AND NOT EXISTS (SELECT 1 FROM #V b WHERE a.[vendor_id]=b.[vendor_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_expense_calendar', 0, COUNT_BIG(*) FROM #C a WHERE NOT EXISTS (SELECT 1 FROM #T b WHERE a.[expense_date]=b.[date]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_submission_calendar', 0, COUNT_BIG(*) FROM #C a WHERE NOT EXISTS (SELECT 1 FROM #T b WHERE a.[submission_date]=b.[date]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_reimbursement_claim', 0, COUNT_BIG(*) FROM #R a WHERE NOT EXISTS (SELECT 1 FROM #C b WHERE a.[claim_id]=b.[claim_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_anomaly_claim', 0, COUNT_BIG(*) FROM #A a WHERE NOT EXISTS (SELECT 1 FROM #C b WHERE a.[claim_id]=b.[claim_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'orphan_anomaly_source', 0, COUNT_BIG(*) FROM #A a WHERE NOT EXISTS (SELECT 1 FROM #C b WHERE a.[source_claim_id]=b.[claim_id]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'category_nonpositive_limit', 0, COUNT_BIG(*) FROM #K WHERE policy_limit<=0 OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_nonpositive_amount', 0, COUNT_BIG(*) FROM #C WHERE amount<=0 OR original_amount<=0 OR exchange_rate<=0 OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_expense_range', 0, COUNT_BIG(*) FROM #C WHERE expense_date<'20230101' OR expense_date>'20251231' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_submission_before_expense', 0, COUNT_BIG(*) FROM #C WHERE submission_date<expense_date OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_status_domain', 0, COUNT_BIG(*) FROM #C WHERE status NOT IN ('Approved','Rejected','Pending') OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_decision_consistency', 0, COUNT_BIG(*) FROM #C WHERE (status='Pending' AND decision_date IS NOT NULL) OR (status IN ('Approved','Rejected') AND (decision_date IS NULL OR decision_date<submission_date OR decision_date>'20260331')) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_rejection_reason_consistency', 0, COUNT_BIG(*) FROM #C WHERE (status='Rejected' AND rejection_reason IS NULL) OR (status<>'Rejected' AND rejection_reason IS NOT NULL) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_late_flag', 0, COUNT_BIG(*) FROM #C WHERE late_submission <> CASE WHEN DATEDIFF(day,expense_date,submission_date)>60 THEN 1 ELSE 0 END OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_receipt_flag', 0, COUNT_BIG(*) FROM #C WHERE missing_required_receipt <> CASE WHEN receipt_no IS NULL AND amount>1000 THEN 1 ELSE 0 END OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_policy_flag', 0, COUNT_BIG(*) FROM #C WHERE policy_violation <> CASE WHEN over_limit=1 OR late_submission=1 OR missing_required_receipt=1 THEN 1 ELSE 0 END OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'claim_limit_flag', 0, COUNT_BIG(*) FROM #C c JOIN #K k ON c.category_id=k.category_id WHERE c.over_limit<>CASE WHEN c.amount>k.policy_limit THEN 1 ELSE 0 END OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'expense_before_hire', 0, COUNT_BIG(*) FROM #C c JOIN #E e ON c.employee_id=e.employee_id WHERE c.expense_date<e.hire_date OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'reimbursement_status_domain', 0, COUNT_BIG(*) FROM #R WHERE reimbursement_status NOT IN ('Paid','Awaiting Payment') OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'reimbursement_amount_invalid', 0, COUNT_BIG(*) FROM #R WHERE approved_amount<=0 OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'paid_consistency', 0, COUNT_BIG(*) FROM #R WHERE reimbursement_status='Paid' AND (payment_date IS NULL OR paid_amount IS NULL OR payment_date<approval_date OR payment_date>'20260331' OR paid_amount<>approved_amount) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'awaiting_consistency', 0, COUNT_BIG(*) FROM #R WHERE reimbursement_status='Awaiting Payment' AND (payment_date IS NOT NULL OR paid_amount IS NOT NULL) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'reimbursement_claim_consistency', 0, COUNT_BIG(*) FROM #R r JOIN #C c ON r.claim_id=c.claim_id WHERE c.status<>'Approved' OR r.approval_date<>c.decision_date OR r.approved_amount>c.amount OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'approved_without_reimbursement', 0, COUNT_BIG(*) FROM #C c WHERE c.status='Approved' AND NOT EXISTS(SELECT 1 FROM #R r WHERE r.claim_id=c.claim_id) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'budget_domain', 0, COUNT_BIG(*) FROM #B WHERE [year] NOT BETWEEN 2023 AND 2025 OR [month] NOT BETWEEN 1 AND 12 OR budget_amount<=0 OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'calendar_domain', 0, COUNT_BIG(*) FROM #T WHERE [date]<'20230101' OR [date]>'20260331' OR [year]<>YEAR([date]) OR [month]<>MONTH([date]) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'anomaly_label_domain', 0, COUNT_BIG(*) FROM #A WHERE pattern NOT IN ('Exact duplicate','Near duplicate','Cross-employee duplicate','Split expense') OR claim_id=source_claim_id OPTION (MAXDOP 1);

RAISERROR(N'Stage 5: reconcile Python EDA control totals',0,1) WITH NOWAIT;

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_approved', 467093, COUNT_BIG(*) FROM #C WHERE status='Approved' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_rejected', 31883, COUNT_BIG(*) FROM #C WHERE status='Rejected' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_pending', 1024, COUNT_BIG(*) FROM #C WHERE status='Pending' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_policy_violations', 23734, COUNT_BIG(*) FROM #C WHERE policy_violation=1 OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_missing_vendor', 5009, COUNT_BIG(*) FROM #C WHERE vendor_id IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_missing_receipt', 14879, COUNT_BIG(*) FROM #C WHERE receipt_no IS NULL OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_paid', 466702, COUNT_BIG(*) FROM #R WHERE reimbursement_status='Paid' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_awaiting_payment', 391, COUNT_BIG(*) FROM #R WHERE reimbursement_status='Awaiting Payment' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_anomaly_exact_duplicate', 1257, COUNT_BIG(*) FROM #A WHERE pattern=N'Exact duplicate' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_anomaly_near_duplicate', 464, COUNT_BIG(*) FROM #A WHERE pattern=N'Near duplicate' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_anomaly_cross_employee_duplicate', 383, COUNT_BIG(*) FROM #A WHERE pattern=N'Cross-employee duplicate' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_anomaly_split_expense', 396, COUNT_BIG(*) FROM #A WHERE pattern=N'Split expense' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_claimed_inr', 1438093279.91, SUM(amount) FROM #C OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_approved_inr', 1259573008.32, SUM(approved_amount) FROM #R OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_paid_inr', 1258508635.20, SUM(paid_amount) FROM #R WHERE reimbursement_status='Paid' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_outstanding_inr', 1064373.12, SUM(approved_amount) FROM #R WHERE reimbursement_status='Awaiting Payment' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'approved_minus_paid_and_outstanding', 0, SUM(approved_amount)-SUM(CASE WHEN reimbursement_status='Paid' THEN COALESCE(paid_amount,0) ELSE approved_amount END) FROM #R OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_approval_rate_pct', 93.4186, ROUND(100.0*SUM(CONVERT(bigint,CASE WHEN status='Approved' THEN 1 ELSE 0 END))/NULLIF(COUNT_BIG(*),0),4) FROM #C OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_violation_rate_pct', 4.7468, ROUND(100.0*SUM(CONVERT(bigint,policy_violation))/NULLIF(COUNT_BIG(*),0),4) FROM #C OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_avg_approval_days', 8.8091, ROUND(AVG(CONVERT(decimal(19,6),DATEDIFF(day,submission_date,decision_date))),4) FROM #C WHERE status='Approved' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_avg_paid_turnaround_days', 19.0609, ROUND(AVG(CONVERT(decimal(19,6),DATEDIFF(day,c.submission_date,r.payment_date))),4) FROM #R r JOIN #C c ON r.claim_id=c.claim_id WHERE r.reimbursement_status='Paid' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_paid_over_30_days', 45076, COUNT_BIG(*) FROM #R r JOIN #C c ON r.claim_id=c.claim_id WHERE r.reimbursement_status='Paid' AND DATEDIFF(day,c.submission_date,r.payment_date)>30 OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_budget_inr', 1252038018.44, SUM(budget_amount) FROM #B OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_budget_utilization_pct', 100.6018, ROUND(100.0 * CONVERT(decimal(19,4),(SELECT SUM(approved_amount) FROM #R)) / NULLIF(CONVERT(decimal(19,4),(SELECT SUM(budget_amount) FROM #B)),0),4) OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_months', 36, COUNT_BIG(*) FROM (SELECT YEAR(expense_date) y, MONTH(expense_date) m FROM #C GROUP BY YEAR(expense_date),MONTH(expense_date)) g OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_claimed_2023', 418613864.37, SUM(amount) FROM #C WHERE expense_date>='20230101' AND expense_date<'20240101' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_claimed_2024', 478296498.37, SUM(amount) FROM #C WHERE expense_date>='20240101' AND expense_date<'20250101' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_claimed_2025', 541182917.17, SUM(amount) FROM #C WHERE expense_date>='20250101' AND expense_date<'20260101' OPTION (MAXDOP 1);

SELECT e.department_id, YEAR(c.expense_date) AS y, MONTH(c.expense_date) AS m,
       SUM(r.approved_amount) AS approved_total
INTO #MonthlyApproved
FROM #R r JOIN #C c ON r.claim_id=c.claim_id
JOIN #E e ON c.employee_id=e.employee_id
GROUP BY e.department_id,YEAR(c.expense_date),MONTH(c.expense_date)
OPTION(MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_department_months_over_budget', 179, COUNT_BIG(*) FROM #B b LEFT JOIN #MonthlyApproved m ON b.department_id=m.department_id AND b.[year]=m.y AND b.[month]=m.m WHERE COALESCE(m.approved_total,0)>b.budget_amount OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'approved_budget_attribution_difference', 0, (SELECT SUM(approved_amount) FROM #R) - SUM(approved_total) FROM #MonthlyApproved OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_sales_claimed', 504098398.09, SUM(c.amount) FROM #C c JOIN #E e ON c.employee_id=e.employee_id JOIN #D d ON e.department_id=d.department_id WHERE d.department_name='Sales' OPTION (MAXDOP 1);

INSERT #Checks (check_name,expected_value,actual_value)
SELECT N'python_airfare_claimed', 496163885.70, SUM(c.amount) FROM #C c JOIN #K k ON c.category_id=k.category_id WHERE k.category_name='Airfare' OPTION (MAXDOP 1);

FinishChecks:
SELECT @checks=COUNT(*),
       @passed=SUM(CASE WHEN actual_value=expected_value THEN 1 ELSE 0 END)
FROM #Checks;
SET @failed=@checks-@passed;
BEGIN TRANSACTION;
INSERT audit.bronze_quality_checks(run_id,check_name,expected_value,actual_value,status)
SELECT @run,check_name,expected_value,actual_value,
       CASE WHEN actual_value=expected_value THEN 'PASS' ELSE 'FAIL' END
FROM #Checks;
UPDATE audit.bronze_quality_runs
SET status=CASE WHEN @failed=0 THEN 'PASS' ELSE 'FAIL' END,
    finished_at_utc=SYSUTCDATETIME(),checks=@checks,passed=@passed,failed=@failed
WHERE run_id=@run;
COMMIT;
EXEC sys.sp_releaseapplock @Resource=N'bronze_quality_validation',@LockOwner='Session';
END TRY
BEGIN CATCH
IF XACT_STATE()<>0 ROLLBACK;
IF @run IS NOT NULL
    UPDATE audit.bronze_quality_runs SET status='ERROR',
        finished_at_utc=SYSUTCDATETIME(),error_message=LEFT(ERROR_MESSAGE(),2048)
    WHERE run_id=@run;
EXEC sys.sp_releaseapplock @Resource=N'bronze_quality_validation',@LockOwner='Session';
THROW;
END CATCH;
SELECT run_id,status,checks,passed,failed,
       DATEDIFF_BIG(millisecond,started_at_utc,finished_at_utc)/1000.0 AS duration_seconds
FROM audit.bronze_quality_runs WHERE run_id=@run;
SELECT check_name,expected_value,actual_value,status
FROM audit.bronze_quality_checks WHERE run_id=@run ORDER BY status,check_name;
IF @failed>0 THROW 51082, 'Bronze quality checks failed. Inspect the audit results before Silver.',1;
END;
GO
