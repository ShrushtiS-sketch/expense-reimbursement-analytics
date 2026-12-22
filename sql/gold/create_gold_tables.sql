USE ExpenseAnalyticsDB;
GO
IF SCHEMA_ID(N'gold') IS NULL EXEC(N'CREATE SCHEMA gold');
GO

IF OBJECT_ID(N'gold.dim_department',N'U') IS NULL
CREATE TABLE gold.dim_department(
    department_key int IDENTITY(1,1) PRIMARY KEY CLUSTERED,
    department_id nvarchar(100) NOT NULL UNIQUE,
    department_name nvarchar(100) NOT NULL,
    business_unit nvarchar(100) NOT NULL
);
GO

IF OBJECT_ID(N'gold.dim_category',N'U') IS NULL
CREATE TABLE gold.dim_category(
    category_key int IDENTITY(1,1) PRIMARY KEY CLUSTERED,
    category_id nvarchar(100) NOT NULL UNIQUE,
    category_name nvarchar(100) NOT NULL,
    policy_limit decimal(19,2) NOT NULL
);
GO

IF OBJECT_ID(N'gold.dim_employee',N'U') IS NULL
CREATE TABLE gold.dim_employee(
    employee_key int IDENTITY(1,1) PRIMARY KEY CLUSTERED,
    employee_id nvarchar(100) NOT NULL UNIQUE,
    employee_name nvarchar(100) NOT NULL,
    location nvarchar(100) NOT NULL,
    grade nvarchar(100) NOT NULL,
    country nvarchar(100) NOT NULL,
    hire_date date NOT NULL,
    manager_id nvarchar(100) NULL,
    is_manager bit NOT NULL
);
GO

IF OBJECT_ID(N'gold.dim_vendor',N'U') IS NULL
CREATE TABLE gold.dim_vendor(
    vendor_key int IDENTITY(1,1) PRIMARY KEY CLUSTERED,
    vendor_id nvarchar(100) NULL UNIQUE,
    vendor_name nvarchar(100) NOT NULL,
    city nvarchar(100) NULL
);
GO


IF OBJECT_ID(N'gold.dim_date',N'U') IS NULL
CREATE TABLE gold.dim_date(
    date_key int PRIMARY KEY CLUSTERED,
    calendar_date date NOT NULL UNIQUE,
    [year] smallint NOT NULL,
    [quarter] tinyint NOT NULL,
    [month] tinyint NOT NULL,
    month_name nvarchar(100) NOT NULL,
    day_name nvarchar(100) NOT NULL,
    month_start date NOT NULL,
    is_weekend bit NOT NULL,
    is_holiday bit NOT NULL,
    is_holiday_india bit NOT NULL,
    is_holiday_singapore bit NOT NULL,
    is_holiday_united_kingdom bit NOT NULL,
    is_holiday_united_arab_emirates bit NOT NULL
);
GO
IF OBJECT_ID(N'gold.fact_expense',N'U') IS NULL
CREATE TABLE gold.fact_expense(
    claim_id nvarchar(100) NOT NULL PRIMARY KEY CLUSTERED,
    employee_key int NOT NULL REFERENCES gold.dim_employee(employee_key),
    department_key int NOT NULL REFERENCES gold.dim_department(department_key),
    category_key int NOT NULL REFERENCES gold.dim_category(category_key),
    vendor_key int NOT NULL REFERENCES gold.dim_vendor(vendor_key),
    expense_date_key int NOT NULL REFERENCES gold.dim_date(date_key),
    submission_date date NOT NULL,
    decision_date date NULL,
    approval_date date NULL,
    payment_date date NULL,
    claim_status nvarchar(100) NOT NULL,
    reimbursement_id nvarchar(100) NULL,
    reimbursement_status nvarchar(100) NULL,
    claimed_amount decimal(19,2) NOT NULL CHECK(claimed_amount>0),
    approved_amount decimal(19,2) NOT NULL CHECK(approved_amount>=0),
    paid_amount decimal(19,2) NOT NULL CHECK(paid_amount>=0),
    outstanding_amount decimal(19,2) NOT NULL CHECK(outstanding_amount>=0),
    original_currency nvarchar(100) NOT NULL,
    original_amount decimal(19,2) NOT NULL,
    exchange_rate decimal(19,6) NOT NULL,
    payment_method nvarchar(100) NOT NULL,
    receipt_no nvarchar(100) NULL,
    rejection_reason nvarchar(100) NULL,
    over_limit bit NOT NULL,
    late_submission bit NOT NULL,
    missing_required_receipt bit NOT NULL,
    policy_violation bit NOT NULL,
    submission_lag_days int NOT NULL,
    approval_days int NULL,
    payment_lag_days int NULL,
    paid_turnaround_days int NULL,
    synthetic_anomaly_pattern nvarchar(100) NULL,
    anomaly_source_claim_id nvarchar(100) NULL,
    CONSTRAINT CK_gold_expense_amounts CHECK(approved_amount<=claimed_amount
      AND approved_amount=paid_amount+outstanding_amount),
    CONSTRAINT CK_gold_expense_status CHECK(
      (claim_status=N'Approved' AND reimbursement_id IS NOT NULL
       AND reimbursement_status IS NOT NULL AND approved_amount>0
       AND ((reimbursement_status=N'Paid' AND paid_amount=approved_amount AND payment_date IS NOT NULL)
         OR (reimbursement_status=N'Awaiting Payment' AND outstanding_amount=approved_amount AND payment_date IS NULL)))
      OR (claim_status IN (N'Rejected',N'Pending') AND reimbursement_id IS NULL
       AND reimbursement_status IS NULL AND approved_amount=0 AND paid_amount=0 AND outstanding_amount=0))
);
GO
IF OBJECT_ID(N'gold.fact_budget',N'U') IS NULL
CREATE TABLE gold.fact_budget(
    department_key int NOT NULL REFERENCES gold.dim_department(department_key),
    month_date_key int NOT NULL REFERENCES gold.dim_date(date_key),
    budget_amount decimal(19,2) NOT NULL CHECK(budget_amount>0),
    CONSTRAINT PK_gold_fact_budget PRIMARY KEY CLUSTERED(department_key,month_date_key)
);
GO
