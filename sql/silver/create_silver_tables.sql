USE ExpenseAnalyticsDB;
GO
SET XACT_ABORT ON;
GO
IF SCHEMA_ID(N'silver') IS NULL EXEC(N'CREATE SCHEMA silver');
GO

IF OBJECT_ID(N'silver.departments',N'U') IS NULL
CREATE TABLE silver.departments (
    [department_id] nvarchar(100) NOT NULL,
    [department_name] nvarchar(100) NOT NULL,
    [business_unit] nvarchar(100) NOT NULL,
    CONSTRAINT PK_silver_departments PRIMARY KEY CLUSTERED (department_id)
);
GO

IF OBJECT_ID(N'silver.categories',N'U') IS NULL
CREATE TABLE silver.categories (
    [category_id] nvarchar(100) NOT NULL,
    [category_name] nvarchar(100) NOT NULL,
    [policy_limit] decimal(19,2) NOT NULL,
    CONSTRAINT PK_silver_categories PRIMARY KEY CLUSTERED (category_id),
    CONSTRAINT CK_silver_categories_positive_limit CHECK (policy_limit>0)
);
GO

IF OBJECT_ID(N'silver.employees',N'U') IS NULL
CREATE TABLE silver.employees (
    [employee_id] nvarchar(100) NOT NULL,
    [employee_name] nvarchar(100) NOT NULL,
    [department_id] nvarchar(100) NOT NULL,
    [location] nvarchar(100) NOT NULL,
    [grade] nvarchar(100) NOT NULL,
    [manager_id] nvarchar(100) NULL,
    [hire_date] date NOT NULL,
    [country] nvarchar(100) NOT NULL,
    [is_manager] bit NOT NULL,
    CONSTRAINT PK_silver_employees PRIMARY KEY CLUSTERED (employee_id),
    CONSTRAINT FK_silver_employees_department_id FOREIGN KEY ([department_id]) REFERENCES silver.departments(department_id),
    CONSTRAINT FK_silver_employees_manager_id FOREIGN KEY ([manager_id]) REFERENCES silver.employees(employee_id)
);
GO

IF OBJECT_ID(N'silver.vendors',N'U') IS NULL
CREATE TABLE silver.vendors (
    [vendor_id] nvarchar(100) NOT NULL,
    [vendor_name] nvarchar(100) NOT NULL,
    [category_id] nvarchar(100) NOT NULL,
    [city] nvarchar(100) NOT NULL,
    CONSTRAINT PK_silver_vendors PRIMARY KEY CLUSTERED (vendor_id),
    CONSTRAINT FK_silver_vendors_category_id FOREIGN KEY ([category_id]) REFERENCES silver.categories(category_id)
);
GO

IF OBJECT_ID(N'silver.dates',N'U') IS NULL
CREATE TABLE silver.dates (
    [date] date NOT NULL,
    [year] smallint NOT NULL,
    [quarter] tinyint NOT NULL,
    [month] tinyint NOT NULL,
    [month_name] nvarchar(100) NOT NULL,
    [day_name] nvarchar(100) NOT NULL,
    [is_weekend] bit NOT NULL,
    [is_holiday] bit NOT NULL,
    [is_holiday_india] bit NOT NULL,
    [is_holiday_singapore] bit NOT NULL,
    [is_holiday_united_kingdom] bit NOT NULL,
    [is_holiday_united_arab_emirates] bit NOT NULL,
    CONSTRAINT PK_silver_dates PRIMARY KEY CLUSTERED ([date]),
    CONSTRAINT CK_silver_dates_calendar_parts CHECK ([year]=YEAR([date]) AND [month]=MONTH([date]) AND [quarter]=DATEPART(quarter,[date]))
);
GO

IF OBJECT_ID(N'silver.budgets',N'U') IS NULL
CREATE TABLE silver.budgets (
    [department_id] nvarchar(100) NOT NULL,
    [year] smallint NOT NULL,
    [month] tinyint NOT NULL,
    [budget_amount] decimal(19,2) NOT NULL,
    budget_month AS DATEFROMPARTS([year],[month],1),
    CONSTRAINT PK_silver_budgets PRIMARY KEY CLUSTERED (department_id,[year],[month]),
    CONSTRAINT FK_silver_budgets_department_id FOREIGN KEY ([department_id]) REFERENCES silver.departments(department_id),
    CONSTRAINT CK_silver_budgets_month_domain CHECK ([month] BETWEEN 1 AND 12),
    CONSTRAINT CK_silver_budgets_positive_budget CHECK (budget_amount>0)
);
GO

IF OBJECT_ID(N'silver.claims',N'U') IS NULL
CREATE TABLE silver.claims (
    [claim_id] nvarchar(100) NOT NULL,
    [employee_id] nvarchar(100) NOT NULL,
    [category_id] nvarchar(100) NOT NULL,
    [vendor_id] nvarchar(100) NULL,
    [expense_date] date NOT NULL,
    [submission_date] date NOT NULL,
    [amount] decimal(19,2) NOT NULL,
    [payment_method] nvarchar(100) NOT NULL,
    [receipt_no] nvarchar(100) NULL,
    [original_currency] nvarchar(100) NOT NULL,
    [exchange_rate] decimal(19,6) NOT NULL,
    [original_amount] decimal(19,2) NOT NULL,
    [over_limit] bit NOT NULL,
    [late_submission] bit NOT NULL,
    [missing_required_receipt] bit NOT NULL,
    [policy_violation] bit NOT NULL,
    [status] nvarchar(100) NOT NULL,
    [decision_date] date NULL,
    [rejection_reason] nvarchar(100) NULL,
    expense_month AS DATEFROMPARTS(YEAR(expense_date),MONTH(expense_date),1),
    submission_lag_days AS DATEDIFF(day,expense_date,submission_date),
    approval_days AS CASE WHEN status=N'Approved' THEN DATEDIFF(day,submission_date,decision_date) END,
    CONSTRAINT PK_silver_claims PRIMARY KEY CLUSTERED (claim_id),
    CONSTRAINT FK_silver_claims_employee_id FOREIGN KEY ([employee_id]) REFERENCES silver.employees(employee_id),
    CONSTRAINT FK_silver_claims_category_id FOREIGN KEY ([category_id]) REFERENCES silver.categories(category_id),
    CONSTRAINT FK_silver_claims_vendor_id FOREIGN KEY ([vendor_id]) REFERENCES silver.vendors(vendor_id),
    CONSTRAINT FK_silver_claims_expense_date FOREIGN KEY ([expense_date]) REFERENCES silver.dates([date]),
    CONSTRAINT FK_silver_claims_submission_date FOREIGN KEY ([submission_date]) REFERENCES silver.dates([date]),
    CONSTRAINT CK_silver_claims_positive_amounts CHECK (amount>0 AND original_amount>0 AND exchange_rate>0),
    CONSTRAINT CK_silver_claims_submission_order CHECK (submission_date>=expense_date),
    CONSTRAINT CK_silver_claims_status_domain CHECK (status IN (N'Approved',N'Rejected',N'Pending')),
    CONSTRAINT CK_silver_claims_decision_consistency CHECK ((status=N'Pending' AND decision_date IS NULL) OR (status IN (N'Approved',N'Rejected') AND decision_date IS NOT NULL AND decision_date>=submission_date)),
    CONSTRAINT CK_silver_claims_rejection_consistency CHECK ((status=N'Rejected' AND rejection_reason IS NOT NULL) OR (status<>N'Rejected' AND rejection_reason IS NULL)),
    CONSTRAINT CK_silver_claims_policy_flag CHECK (policy_violation=CASE WHEN over_limit=1 OR late_submission=1 OR missing_required_receipt=1 THEN 1 ELSE 0 END),
    CONSTRAINT CK_silver_claims_late_flag CHECK (late_submission=CASE WHEN DATEDIFF(day,expense_date,submission_date)>60 THEN 1 ELSE 0 END),
    CONSTRAINT CK_silver_claims_receipt_flag CHECK (missing_required_receipt=CASE WHEN receipt_no IS NULL AND amount>1000 THEN 1 ELSE 0 END)
);
GO

IF OBJECT_ID(N'silver.reimbursements',N'U') IS NULL
CREATE TABLE silver.reimbursements (
    [reimbursement_id] nvarchar(100) NOT NULL,
    [claim_id] nvarchar(100) NOT NULL,
    [approval_date] date NOT NULL,
    [payment_date] date NULL,
    [paid_amount] decimal(19,2) NULL,
    [reimbursement_status] nvarchar(100) NOT NULL,
    [approved_amount] decimal(19,2) NOT NULL,
    payment_lag_days AS DATEDIFF(day,approval_date,payment_date),
    outstanding_amount AS CONVERT(decimal(19,2),CASE WHEN reimbursement_status=N'Awaiting Payment' THEN approved_amount ELSE 0 END),
    CONSTRAINT PK_silver_reimbursements PRIMARY KEY CLUSTERED (reimbursement_id),
    CONSTRAINT UQ_silver_reimbursements_claim UNIQUE NONCLUSTERED (claim_id),
    CONSTRAINT FK_silver_reimbursements_claim_id FOREIGN KEY ([claim_id]) REFERENCES silver.claims(claim_id),
    CONSTRAINT CK_silver_reimbursements_approved_positive CHECK (approved_amount>0),
    CONSTRAINT CK_silver_reimbursements_payment_consistency CHECK ((reimbursement_status=N'Paid' AND payment_date IS NOT NULL AND paid_amount IS NOT NULL AND paid_amount=approved_amount AND payment_date>=approval_date) OR (reimbursement_status=N'Awaiting Payment' AND payment_date IS NULL AND paid_amount IS NULL))
);
GO

IF OBJECT_ID(N'silver.anomaly_labels',N'U') IS NULL
CREATE TABLE silver.anomaly_labels (
    [source_claim_id] nvarchar(100) NOT NULL,
    [claim_id] nvarchar(100) NOT NULL,
    [pattern] nvarchar(100) NOT NULL,
    CONSTRAINT PK_silver_anomaly_labels PRIMARY KEY CLUSTERED (claim_id),
    CONSTRAINT FK_silver_anomaly_labels_source_claim_id FOREIGN KEY ([source_claim_id]) REFERENCES silver.claims(claim_id),
    CONSTRAINT FK_silver_anomaly_labels_claim_id FOREIGN KEY ([claim_id]) REFERENCES silver.claims(claim_id),
    CONSTRAINT CK_silver_anomaly_labels_pattern_domain CHECK (pattern IN (N'Exact duplicate',N'Near duplicate',N'Cross-employee duplicate',N'Split expense')),
    CONSTRAINT CK_silver_anomaly_labels_distinct_claims CHECK (claim_id<>source_claim_id)
);
GO
