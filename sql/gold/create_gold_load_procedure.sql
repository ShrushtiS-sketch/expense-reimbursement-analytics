USE ExpenseAnalyticsDB;
GO
CREATE OR ALTER PROCEDURE gold.usp_load_gold
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF @@TRANCOUNT<>0 OR (@@OPTIONS & 2)=2 THROW 51200,'Use autocommit with no open transaction.',1;
DECLARE @lock int,@run bigint,@silver bigint,@stage nvarchar(100)=N'preflight',
        @blocked bit=1,@rows bigint=0,@checks int=0,@passed int=0,@failed int=0;
DECLARE @result TABLE(check_name nvarchar(150) PRIMARY KEY,expected_value decimal(38,4) NOT NULL,actual_value decimal(38,4) NULL,status varchar(4) NOT NULL);
EXEC @lock=sys.sp_getapplock @Resource=N'bronze_quality_validation',@LockMode='Exclusive',@LockOwner='Session',@LockTimeout=0;
IF @lock<0 THROW 51201,'Another quality or layer load is running.',1;
BEGIN TRY
SELECT TOP(1) @silver=run_id FROM audit.silver_load_runs WHERE status='SUCCESS' ORDER BY run_id DESC;
INSERT audit.gold_load_runs(silver_load_run_id,status,last_stage) VALUES(@silver,'STARTED',@stage);
SET @run=CONVERT(bigint,SCOPE_IDENTITY());
IF @silver IS NULL OR NOT EXISTS(SELECT 1 FROM audit.silver_load_runs WHERE run_id=@silver AND checks=79 AND passed=79 AND failed=0 AND committed_rows=1003158)
    THROW 51202,'A successful full Silver validation is required.',1;
BEGIN TRANSACTION;
IF EXISTS(SELECT 1 FROM gold.dim_department)
 OR EXISTS(SELECT 1 FROM gold.dim_category)
 OR EXISTS(SELECT 1 FROM gold.dim_employee)
 OR EXISTS(SELECT 1 FROM gold.dim_vendor)
 OR EXISTS(SELECT 1 FROM gold.dim_date)
 OR EXISTS(SELECT 1 FROM gold.fact_expense)
 OR EXISTS(SELECT 1 FROM gold.fact_budget)
    THROW 51203,'Gold already contains data. Initial reload blocked.',1;
SET @blocked=0;
SET @stage=N'load_dim_department';
RAISERROR(N'Loading gold.dim_department',0,1) WITH NOWAIT;
INSERT gold.dim_department(department_id,department_name,business_unit) SELECT department_id,department_name,business_unit FROM silver.departments OPTION(MAXDOP 1);
IF @@ROWCOUNT<>10 THROW 51204,'Unexpected dim_department row count.',1;
SET @rows=@rows+10;
SET @stage=N'load_dim_category';
RAISERROR(N'Loading gold.dim_category',0,1) WITH NOWAIT;
INSERT gold.dim_category(category_id,category_name,policy_limit) SELECT category_id,category_name,policy_limit FROM silver.categories OPTION(MAXDOP 1);
IF @@ROWCOUNT<>9 THROW 51204,'Unexpected dim_category row count.',1;
SET @rows=@rows+9;
SET @stage=N'load_dim_employee';
RAISERROR(N'Loading gold.dim_employee',0,1) WITH NOWAIT;
INSERT gold.dim_employee(employee_id,employee_name,location,grade,country,hire_date,manager_id,is_manager) SELECT employee_id,employee_name,location,grade,country,hire_date,manager_id,is_manager FROM silver.employees OPTION(MAXDOP 1);
IF @@ROWCOUNT<>30000 THROW 51204,'Unexpected dim_employee row count.',1;
SET @rows=@rows+30000;
SET @stage=N'load_dim_vendor';
RAISERROR(N'Loading gold.dim_vendor',0,1) WITH NOWAIT;
INSERT gold.dim_vendor(vendor_id,vendor_name,city)
SELECT vendor_id,vendor_name,city FROM silver.vendors
UNION ALL SELECT NULL,N'Unknown / not recorded',NULL OPTION(MAXDOP 1);
IF @@ROWCOUNT<>2001 THROW 51204,'Unexpected dim_vendor row count.',1;
SET @rows=@rows+2001;
SET @stage=N'load_dim_date';
RAISERROR(N'Loading gold.dim_date',0,1) WITH NOWAIT;
INSERT gold.dim_date(date_key,calendar_date,[year],[quarter],[month],month_name,day_name,month_start,is_weekend,is_holiday,is_holiday_india,is_holiday_singapore,is_holiday_united_kingdom,is_holiday_united_arab_emirates)
SELECT YEAR([date])*10000+MONTH([date])*100+DAY([date]),[date],[year],[quarter],[month],month_name,day_name,DATEFROMPARTS([year],[month],1),is_weekend,is_holiday,is_holiday_india,is_holiday_singapore,is_holiday_united_kingdom,is_holiday_united_arab_emirates
FROM silver.dates OPTION(MAXDOP 1);
IF @@ROWCOUNT<>1186 THROW 51204,'Unexpected dim_date row count.',1;
SET @rows=@rows+1186;

SET @stage=N'load_fact_expense';
DECLARE @unknown int=(SELECT vendor_key FROM gold.dim_vendor WHERE vendor_id IS NULL),
        @year int=2023,@expense_rows bigint=0,@batch_rows int;
WHILE @year<=2025
BEGIN
    RAISERROR(N'Loading gold.fact_expense year %d',0,1,@year) WITH NOWAIT;
    INSERT gold.fact_expense(
        claim_id,employee_key,department_key,category_key,vendor_key,expense_date_key,
        submission_date,decision_date,approval_date,payment_date,claim_status,reimbursement_id,reimbursement_status,
        claimed_amount,approved_amount,paid_amount,outstanding_amount,
        original_currency,original_amount,exchange_rate,payment_method,receipt_no,rejection_reason,
        over_limit,late_submission,missing_required_receipt,policy_violation,
        submission_lag_days,approval_days,payment_lag_days,paid_turnaround_days,synthetic_anomaly_pattern,anomaly_source_claim_id)
    SELECT c.claim_id,e.employee_key,d.department_key,k.category_key,
        CASE WHEN c.vendor_id IS NULL THEN @unknown ELSE v.vendor_key END,t.date_key,
        c.submission_date,c.decision_date,r.approval_date,r.payment_date,c.status,r.reimbursement_id,r.reimbursement_status,
        c.amount,COALESCE(r.approved_amount,0),COALESCE(r.paid_amount,0),COALESCE(r.outstanding_amount,0),
        c.original_currency,c.original_amount,c.exchange_rate,c.payment_method,c.receipt_no,c.rejection_reason,
        c.over_limit,c.late_submission,c.missing_required_receipt,c.policy_violation,
        c.submission_lag_days,c.approval_days,r.payment_lag_days,
        CASE WHEN r.reimbursement_status=N'Paid' THEN DATEDIFF(day,c.submission_date,r.payment_date) END,
        a.pattern,a.source_claim_id
    FROM silver.claims c
    JOIN silver.employees se ON se.employee_id=c.employee_id
    JOIN gold.dim_employee e ON e.employee_id=c.employee_id
    JOIN gold.dim_department d ON d.department_id=se.department_id
    JOIN gold.dim_category k ON k.category_id=c.category_id
    JOIN gold.dim_date t ON t.calendar_date=c.expense_date
    LEFT JOIN gold.dim_vendor v ON v.vendor_id=c.vendor_id
    LEFT JOIN silver.reimbursements r ON r.claim_id=c.claim_id
    LEFT JOIN silver.anomaly_labels a ON a.claim_id=c.claim_id
    WHERE c.expense_date>=DATEFROMPARTS(@year,1,1) AND c.expense_date<DATEFROMPARTS(@year+1,1,1)
    OPTION(MAXDOP 1,RECOMPILE);
    SET @batch_rows=@@ROWCOUNT;
    SET @expense_rows=@expense_rows+@batch_rows;
    SET @year=@year+1;
END;
IF @expense_rows<>500000 THROW 51204,'Unexpected fact_expense row count.',1;
SET @rows=@rows+@expense_rows;
SET @stage=N'load_fact_budget';
RAISERROR(N'Loading gold.fact_budget',0,1) WITH NOWAIT;
INSERT gold.fact_budget(department_key,month_date_key,budget_amount)
SELECT d.department_key,t.date_key,b.budget_amount
FROM silver.budgets b JOIN gold.dim_department d ON d.department_id=b.department_id
JOIN gold.dim_date t ON t.calendar_date=b.budget_month OPTION(MAXDOP 1);
IF @@ROWCOUNT<>360 THROW 51204,'Unexpected fact_budget row count.',1;
SET @rows=@rows+360;

SET @stage=N'validate_gold';
RAISERROR(N'Validating Gold and reconciling Python controls',0,1) WITH NOWAIT;
INSERT @result(check_name,expected_value,actual_value,status) EXEC audit.usp_validate_gold;
SELECT @checks=COUNT(*),@passed=COALESCE(SUM(CASE WHEN status='PASS' THEN 1 ELSE 0 END),0),
       @failed=COALESCE(SUM(CASE WHEN status='FAIL' THEN 1 ELSE 0 END),0) FROM @result;
IF @checks<>64 OR @failed<>0 OR @rows<>533566
    THROW 51205,'Gold validation failed; transaction will be rolled back.',1;
INSERT audit.gold_load_checks(run_id,check_name,expected_value,actual_value,status)
SELECT @run,check_name,expected_value,actual_value,status FROM @result;
UPDATE audit.gold_load_runs SET status='SUCCESS',finished_at_utc=SYSUTCDATETIME(),last_stage=N'complete',
    committed_rows=@rows,checks=@checks,passed=@passed,failed=@failed WHERE run_id=@run;
COMMIT;
EXEC sys.sp_releaseapplock @Resource=N'bronze_quality_validation',@LockOwner='Session';
END TRY
BEGIN CATCH
DECLARE @err int=ERROR_NUMBER(),@msg nvarchar(2048)=LEFT(ERROR_MESSAGE(),2048);
IF XACT_STATE()<>0 ROLLBACK;
IF @run IS NOT NULL
BEGIN
    INSERT audit.gold_load_checks(run_id,check_name,expected_value,actual_value,status)
    SELECT @run,check_name,expected_value,actual_value,status FROM @result;
    UPDATE audit.gold_load_runs SET status=CASE WHEN @blocked=1 THEN 'BLOCKED' ELSE 'FAILED' END,
        finished_at_utc=SYSUTCDATETIME(),last_stage=@stage,committed_rows=0,checks=@checks,
        passed=@passed,failed=@failed,error_number=@err,error_message=@msg WHERE run_id=@run;
END;
EXEC sys.sp_releaseapplock @Resource=N'bronze_quality_validation',@LockOwner='Session';
THROW;
END CATCH;
SELECT run_id,silver_load_run_id,status,committed_rows,checks,passed,failed,
    DATEDIFF_BIG(millisecond,started_at_utc,finished_at_utc)/1000.0 duration_seconds
FROM audit.gold_load_runs WHERE run_id=@run;
END;
GO
