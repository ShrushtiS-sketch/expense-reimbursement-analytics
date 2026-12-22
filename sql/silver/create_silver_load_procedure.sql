USE ExpenseAnalyticsDB;
GO
CREATE OR ALTER PROCEDURE silver.usp_load_silver
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF @@TRANCOUNT<>0 OR (@@OPTIONS & 2)=2
    THROW 51100,'Use autocommit with no open transaction.',1;
DECLARE @lock int, @run bigint, @quality bigint, @quality_status varchar(10),
        @quality_finished datetime2(3), @load_finished datetime2(3),
        @stage nvarchar(100)=N'preflight', @rows bigint=0,
        @checks int=0, @passed int=0, @failed int=0,
        @blocked bit=1;
DECLARE @result TABLE (
    check_name nvarchar(150) PRIMARY KEY,
    expected_value decimal(38,4) NOT NULL,
    actual_value decimal(38,4) NULL,
    status varchar(4) NOT NULL
);
EXEC @lock=sys.sp_getapplock @Resource=N'bronze_quality_validation',
    @LockMode='Exclusive',@LockOwner='Session',@LockTimeout=0;
IF @lock<0 THROW 51101,'Another quality validation or Silver load is running.',1;
BEGIN TRY
SELECT TOP(1) @quality=run_id,@quality_status=status,@quality_finished=finished_at_utc
FROM audit.bronze_quality_runs ORDER BY run_id DESC;
SELECT @load_finished=MAX(finished_at_utc) FROM audit.bronze_load_runs WHERE status='SUCCESS';
INSERT audit.silver_load_runs(bronze_quality_run_id,status,last_stage)
VALUES(@quality,'STARTED',@stage);
SET @run=CONVERT(bigint,SCOPE_IDENTITY());
IF @quality IS NULL OR @quality_status<>'PASS' OR @quality_finished IS NULL
    OR @load_finished IS NULL OR @quality_finished<@load_finished
    OR NOT EXISTS (SELECT 1 FROM audit.bronze_quality_runs WHERE run_id=@quality AND checks=101 AND passed=101 AND failed=0)
    THROW 51102,'A current successful 101-check Bronze validation is required.',1;
BEGIN TRANSACTION;
-- Full snapshot load only. No truncation, deletes, or implicit refresh.
IF EXISTS (SELECT 1 FROM silver.departments)
 OR EXISTS (SELECT 1 FROM silver.categories)
 OR EXISTS (SELECT 1 FROM silver.employees)
 OR EXISTS (SELECT 1 FROM silver.vendors)
 OR EXISTS (SELECT 1 FROM silver.dates)
 OR EXISTS (SELECT 1 FROM silver.budgets)
 OR EXISTS (SELECT 1 FROM silver.claims)
 OR EXISTS (SELECT 1 FROM silver.reimbursements)
 OR EXISTS (SELECT 1 FROM silver.anomaly_labels)
    THROW 51103,'Silver already contains records. Reload blocked to protect existing data.',1;
SET @blocked=0;


SET @stage=N'load_departments';
RAISERROR(N'Loading silver.departments',0,1) WITH NOWAIT;
INSERT silver.departments ([department_id], [department_name], [business_unit])
SELECT
    NULLIF(LTRIM(RTRIM(b.[department_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[department_name])),N''),
    NULLIF(LTRIM(RTRIM(b.[business_unit])),N'')
FROM bronze.departments b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 10
    THROW 51104,'Unexpected row count while loading departments.',1;
SET @rows=@rows+10;

SET @stage=N'load_categories';
RAISERROR(N'Loading silver.categories',0,1) WITH NOWAIT;
INSERT silver.categories ([category_id], [category_name], [policy_limit])
SELECT
    NULLIF(LTRIM(RTRIM(b.[category_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[category_name])),N''),
    CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM(b.[policy_limit])),N''))
FROM bronze.categories b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 9
    THROW 51104,'Unexpected row count while loading categories.',1;
SET @rows=@rows+9;

SET @stage=N'load_employees';
RAISERROR(N'Loading silver.employees',0,1) WITH NOWAIT;
INSERT silver.employees ([employee_id], [employee_name], [department_id], [location], [grade], [manager_id], [hire_date], [country], [is_manager])
SELECT
    NULLIF(LTRIM(RTRIM(b.[employee_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[employee_name])),N''),
    NULLIF(LTRIM(RTRIM(b.[department_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[location])),N''),
    NULLIF(LTRIM(RTRIM(b.[grade])),N''),
    NULLIF(LTRIM(RTRIM(b.[manager_id])),N''),
    CONVERT(date,NULLIF(LTRIM(RTRIM(b.[hire_date])),N''),23),
    NULLIF(LTRIM(RTRIM(b.[country])),N''),
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[is_manager])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END
FROM bronze.employees b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 30000
    THROW 51104,'Unexpected row count while loading employees.',1;
SET @rows=@rows+30000;

SET @stage=N'load_vendors';
RAISERROR(N'Loading silver.vendors',0,1) WITH NOWAIT;
INSERT silver.vendors ([vendor_id], [vendor_name], [category_id], [city])
SELECT
    NULLIF(LTRIM(RTRIM(b.[vendor_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[vendor_name])),N''),
    NULLIF(LTRIM(RTRIM(b.[category_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[city])),N'')
FROM bronze.vendors b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 2000
    THROW 51104,'Unexpected row count while loading vendors.',1;
SET @rows=@rows+2000;

SET @stage=N'load_dates';
RAISERROR(N'Loading silver.dates',0,1) WITH NOWAIT;
INSERT silver.dates ([date], [year], [quarter], [month], [month_name], [day_name], [is_weekend], [is_holiday], [is_holiday_india], [is_holiday_singapore], [is_holiday_united_kingdom], [is_holiday_united_arab_emirates])
SELECT
    CONVERT(date,NULLIF(LTRIM(RTRIM(b.[date])),N''),23),
    CONVERT(smallint,NULLIF(LTRIM(RTRIM(b.[year])),N'')),
    DATEPART(quarter,CONVERT(date,NULLIF(LTRIM(RTRIM(b.[date])),N''),23)),
    CONVERT(tinyint,NULLIF(LTRIM(RTRIM(b.[month])),N'')),
    NULLIF(LTRIM(RTRIM(b.[month_name])),N''),
    NULLIF(LTRIM(RTRIM(b.[day_name])),N''),
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[is_weekend])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[is_holiday])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[is_holiday_india])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[is_holiday_singapore])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[is_holiday_united_kingdom])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[is_holiday_united_arab_emirates])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END
FROM bronze.dates b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 1186
    THROW 51104,'Unexpected row count while loading dates.',1;
SET @rows=@rows+1186;

SET @stage=N'load_budgets';
RAISERROR(N'Loading silver.budgets',0,1) WITH NOWAIT;
INSERT silver.budgets ([department_id], [year], [month], [budget_amount])
SELECT
    NULLIF(LTRIM(RTRIM(b.[department_id])),N''),
    CONVERT(smallint,NULLIF(LTRIM(RTRIM(b.[year])),N'')),
    CONVERT(tinyint,NULLIF(LTRIM(RTRIM(b.[month])),N'')),
    CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM(b.[budget_amount])),N''))
FROM bronze.budgets b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 360
    THROW 51104,'Unexpected row count while loading budgets.',1;
SET @rows=@rows+360;

SET @stage=N'load_claims';
RAISERROR(N'Loading silver.claims',0,1) WITH NOWAIT;
INSERT silver.claims ([claim_id], [employee_id], [category_id], [vendor_id], [expense_date], [submission_date], [amount], [payment_method], [receipt_no], [original_currency], [exchange_rate], [original_amount], [over_limit], [late_submission], [missing_required_receipt], [policy_violation], [status], [decision_date], [rejection_reason])
SELECT
    NULLIF(LTRIM(RTRIM(b.[claim_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[employee_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[category_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[vendor_id])),N''),
    CONVERT(date,NULLIF(LTRIM(RTRIM(b.[expense_date])),N''),23),
    CONVERT(date,NULLIF(LTRIM(RTRIM(b.[submission_date])),N''),23),
    CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM(b.[amount])),N'')),
    NULLIF(LTRIM(RTRIM(b.[payment_method])),N''),
    NULLIF(LTRIM(RTRIM(b.[receipt_no])),N''),
    NULLIF(LTRIM(RTRIM(b.[original_currency])),N''),
    CONVERT(decimal(19,6),NULLIF(LTRIM(RTRIM(b.[exchange_rate])),N'')),
    CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM(b.[original_amount])),N'')),
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[over_limit])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[late_submission])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[missing_required_receipt])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    CASE LOWER(NULLIF(LTRIM(RTRIM(b.[policy_violation])),N'')) WHEN N'true' THEN CONVERT(bit,1) WHEN N'false' THEN CONVERT(bit,0) WHEN N'1' THEN CONVERT(bit,1) WHEN N'0' THEN CONVERT(bit,0) END,
    NULLIF(LTRIM(RTRIM(b.[status])),N''),
    CONVERT(date,NULLIF(LTRIM(RTRIM(b.[decision_date])),N''),23),
    NULLIF(LTRIM(RTRIM(b.[rejection_reason])),N'')
FROM bronze.claims b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 500000
    THROW 51104,'Unexpected row count while loading claims.',1;
SET @rows=@rows+500000;

SET @stage=N'load_reimbursements';
RAISERROR(N'Loading silver.reimbursements',0,1) WITH NOWAIT;
INSERT silver.reimbursements ([reimbursement_id], [claim_id], [approval_date], [payment_date], [paid_amount], [reimbursement_status], [approved_amount])
SELECT
    NULLIF(LTRIM(RTRIM(b.[reimbursement_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[claim_id])),N''),
    CONVERT(date,NULLIF(LTRIM(RTRIM(b.[approval_date])),N''),23),
    CONVERT(date,NULLIF(LTRIM(RTRIM(b.[payment_date])),N''),23),
    CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM(b.[paid_amount])),N'')),
    NULLIF(LTRIM(RTRIM(b.[reimbursement_status])),N''),
    CONVERT(decimal(19,2),NULLIF(LTRIM(RTRIM(b.[approved_amount])),N''))
FROM bronze.reimbursements b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 467093
    THROW 51104,'Unexpected row count while loading reimbursements.',1;
SET @rows=@rows+467093;

SET @stage=N'load_anomaly_labels';
RAISERROR(N'Loading silver.anomaly_labels',0,1) WITH NOWAIT;
INSERT silver.anomaly_labels ([source_claim_id], [claim_id], [pattern])
SELECT
    NULLIF(LTRIM(RTRIM(b.[source_claim_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[claim_id])),N''),
    NULLIF(LTRIM(RTRIM(b.[pattern])),N'')
FROM bronze.anomaly_labels b
OPTION(MAXDOP 1);
IF @@ROWCOUNT <> 2500
    THROW 51104,'Unexpected row count while loading anomaly_labels.',1;
SET @rows=@rows+2500;


SET @stage=N'validate_silver';
RAISERROR(N'Validating Silver and reconciling Python controls',0,1) WITH NOWAIT;
INSERT @result (check_name,expected_value,actual_value,status)
EXEC audit.usp_validate_silver;
SELECT @checks=COUNT(*),
       @passed=COALESCE(SUM(CASE WHEN status='PASS' THEN 1 ELSE 0 END),0),
       @failed=COALESCE(SUM(CASE WHEN status='FAIL' THEN 1 ELSE 0 END),0)
FROM @result;
IF @checks<>79 OR @failed<>0 OR @rows<>1003158
    THROW 51105,'Silver reconciliation failed; the load will be rolled back.',1;

INSERT audit.silver_load_checks(run_id,check_name,expected_value,actual_value,status)
SELECT @run,check_name,expected_value,actual_value,status FROM @result;
UPDATE audit.silver_load_runs
SET status='SUCCESS',last_stage=N'complete',finished_at_utc=SYSUTCDATETIME(),
    committed_rows=@rows,checks=@checks,passed=@passed,failed=@failed
WHERE run_id=@run;
COMMIT;
EXEC sys.sp_releaseapplock @Resource=N'bronze_quality_validation',@LockOwner='Session';
END TRY
BEGIN CATCH
DECLARE @error_number int=ERROR_NUMBER(),@error_message nvarchar(2048)=LEFT(ERROR_MESSAGE(),2048);
IF XACT_STATE()<>0 ROLLBACK;
IF @run IS NOT NULL
BEGIN
    -- Table variable retains completed validation outcomes across rollback.
    INSERT audit.silver_load_checks(run_id,check_name,expected_value,actual_value,status)
    SELECT @run,check_name,expected_value,actual_value,status FROM @result;
    UPDATE audit.silver_load_runs
    SET status=CASE WHEN @blocked=1 THEN 'BLOCKED' ELSE 'FAILED' END,
        last_stage=@stage,finished_at_utc=SYSUTCDATETIME(),committed_rows=0,
        checks=@checks,passed=@passed,failed=@failed,
        error_number=@error_number,error_message=@error_message
    WHERE run_id=@run;
END;
EXEC sys.sp_releaseapplock @Resource=N'bronze_quality_validation',@LockOwner='Session';
THROW;
END CATCH;
SELECT run_id,bronze_quality_run_id,status,committed_rows,checks,passed,failed,
       DATEDIFF_BIG(millisecond,started_at_utc,finished_at_utc)/1000.0 AS duration_seconds
FROM audit.silver_load_runs WHERE run_id=@run;
END;
GO
