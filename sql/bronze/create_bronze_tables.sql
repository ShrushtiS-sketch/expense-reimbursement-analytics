-- Create nine empty V2 Bronze staging tables. No data is modified.
USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'ExpenseAnalyticsDB'
    THROW 51000, 'Wrong database. Stop execution.', 1;

IF SCHEMA_ID(N'bronze') IS NULL
    THROW 51001, 'Run database/schema setup first.', 1;

-- Refuse to continue on an older populated warehouse.
IF EXISTS (
    SELECT 1
    FROM sys.tables AS t
    JOIN sys.schemas AS s ON s.schema_id = t.schema_id
    JOIN sys.partitions AS p ON p.object_id = t.object_id
    WHERE s.name IN (N'bronze', N'silver', N'gold')
      AND p.index_id IN (0, 1) AND p.rows > 0
)
    THROW 51002, 'Existing warehouse data detected. Inspect and preserve it; do not reload.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'bronze.departments', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[departments] (
            [department_id] NVARCHAR(100) NULL,
            [department_name] NVARCHAR(100) NULL,
            [business_unit] NVARCHAR(100) NULL
        );
    END;

    IF OBJECT_ID(N'bronze.categories', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[categories] (
            [category_id] NVARCHAR(100) NULL,
            [category_name] NVARCHAR(100) NULL,
            [policy_limit] NVARCHAR(100) NULL
        );
    END;

    IF OBJECT_ID(N'bronze.employees', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[employees] (
            [employee_id] NVARCHAR(100) NULL,
            [employee_name] NVARCHAR(100) NULL,
            [department_id] NVARCHAR(100) NULL,
            [location] NVARCHAR(100) NULL,
            [grade] NVARCHAR(100) NULL,
            [manager_id] NVARCHAR(100) NULL,
            [hire_date] NVARCHAR(100) NULL,
            [country] NVARCHAR(100) NULL,
            [is_manager] NVARCHAR(100) NULL
        );
    END;

    IF OBJECT_ID(N'bronze.vendors', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[vendors] (
            [vendor_id] NVARCHAR(100) NULL,
            [vendor_name] NVARCHAR(100) NULL,
            [category_id] NVARCHAR(100) NULL,
            [city] NVARCHAR(100) NULL
        );
    END;

    IF OBJECT_ID(N'bronze.dates', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[dates] (
            [date] NVARCHAR(100) NULL,
            [year] NVARCHAR(100) NULL,
            [quarter] NVARCHAR(100) NULL,
            [month] NVARCHAR(100) NULL,
            [month_name] NVARCHAR(100) NULL,
            [day_name] NVARCHAR(100) NULL,
            [is_weekend] NVARCHAR(100) NULL,
            [is_holiday] NVARCHAR(100) NULL,
            [is_holiday_india] NVARCHAR(100) NULL,
            [is_holiday_singapore] NVARCHAR(100) NULL,
            [is_holiday_united_kingdom] NVARCHAR(100) NULL,
            [is_holiday_united_arab_emirates] NVARCHAR(100) NULL
        );
    END;

    IF OBJECT_ID(N'bronze.budgets', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[budgets] (
            [department_id] NVARCHAR(100) NULL,
            [year] NVARCHAR(100) NULL,
            [month] NVARCHAR(100) NULL,
            [budget_amount] NVARCHAR(100) NULL
        );
    END;

    IF OBJECT_ID(N'bronze.claims', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[claims] (
            [claim_id] NVARCHAR(100) NULL,
            [employee_id] NVARCHAR(100) NULL,
            [category_id] NVARCHAR(100) NULL,
            [vendor_id] NVARCHAR(100) NULL,
            [expense_date] NVARCHAR(100) NULL,
            [submission_date] NVARCHAR(100) NULL,
            [amount] NVARCHAR(100) NULL,
            [payment_method] NVARCHAR(100) NULL,
            [receipt_no] NVARCHAR(100) NULL,
            [original_currency] NVARCHAR(100) NULL,
            [exchange_rate] NVARCHAR(100) NULL,
            [original_amount] NVARCHAR(100) NULL,
            [over_limit] NVARCHAR(100) NULL,
            [late_submission] NVARCHAR(100) NULL,
            [missing_required_receipt] NVARCHAR(100) NULL,
            [policy_violation] NVARCHAR(100) NULL,
            [status] NVARCHAR(100) NULL,
            [decision_date] NVARCHAR(100) NULL,
            [rejection_reason] NVARCHAR(100) NULL
        );
    END;

    IF OBJECT_ID(N'bronze.reimbursements', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[reimbursements] (
            [reimbursement_id] NVARCHAR(100) NULL,
            [claim_id] NVARCHAR(100) NULL,
            [approval_date] NVARCHAR(100) NULL,
            [payment_date] NVARCHAR(100) NULL,
            [paid_amount] NVARCHAR(100) NULL,
            [reimbursement_status] NVARCHAR(100) NULL,
            [approved_amount] NVARCHAR(100) NULL
        );
    END;

    IF OBJECT_ID(N'bronze.anomaly_labels', N'U') IS NULL
    BEGIN
        CREATE TABLE bronze.[anomaly_labels] (
            [source_claim_id] NVARCHAR(100) NULL,
            [claim_id] NVARCHAR(100) NULL,
            [pattern] NVARCHAR(100) NULL
        );
    END;

    COMMIT TRANSACTION;
    PRINT 'Bronze table creation completed. Run structure validation.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
