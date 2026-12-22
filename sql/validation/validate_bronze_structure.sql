-- Validate exact header order, data type and nullability.
-- Expect nine EMPTY tables; loaded data belongs to the next stage.
USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;
IF DB_NAME() <> N'ExpenseAnalyticsDB'
    THROW 51000, 'Wrong database. Stop execution.', 1;

DECLARE @Expected TABLE (
    table_name sysname NOT NULL,
    column_id int NOT NULL,
    column_name sysname NOT NULL,
    PRIMARY KEY (table_name, column_id)
);

INSERT @Expected (table_name, column_id, column_name) VALUES
    (N'departments', 1, N'department_id'),
    (N'departments', 2, N'department_name'),
    (N'departments', 3, N'business_unit'),
    (N'categories', 1, N'category_id'),
    (N'categories', 2, N'category_name'),
    (N'categories', 3, N'policy_limit'),
    (N'employees', 1, N'employee_id'),
    (N'employees', 2, N'employee_name'),
    (N'employees', 3, N'department_id'),
    (N'employees', 4, N'location'),
    (N'employees', 5, N'grade'),
    (N'employees', 6, N'manager_id'),
    (N'employees', 7, N'hire_date'),
    (N'employees', 8, N'country'),
    (N'employees', 9, N'is_manager'),
    (N'vendors', 1, N'vendor_id'),
    (N'vendors', 2, N'vendor_name'),
    (N'vendors', 3, N'category_id'),
    (N'vendors', 4, N'city'),
    (N'dates', 1, N'date'),
    (N'dates', 2, N'year'),
    (N'dates', 3, N'quarter'),
    (N'dates', 4, N'month'),
    (N'dates', 5, N'month_name'),
    (N'dates', 6, N'day_name'),
    (N'dates', 7, N'is_weekend'),
    (N'dates', 8, N'is_holiday'),
    (N'dates', 9, N'is_holiday_india'),
    (N'dates', 10, N'is_holiday_singapore'),
    (N'dates', 11, N'is_holiday_united_kingdom'),
    (N'dates', 12, N'is_holiday_united_arab_emirates'),
    (N'budgets', 1, N'department_id'),
    (N'budgets', 2, N'year'),
    (N'budgets', 3, N'month'),
    (N'budgets', 4, N'budget_amount'),
    (N'claims', 1, N'claim_id'),
    (N'claims', 2, N'employee_id'),
    (N'claims', 3, N'category_id'),
    (N'claims', 4, N'vendor_id'),
    (N'claims', 5, N'expense_date'),
    (N'claims', 6, N'submission_date'),
    (N'claims', 7, N'amount'),
    (N'claims', 8, N'payment_method'),
    (N'claims', 9, N'receipt_no'),
    (N'claims', 10, N'original_currency'),
    (N'claims', 11, N'exchange_rate'),
    (N'claims', 12, N'original_amount'),
    (N'claims', 13, N'over_limit'),
    (N'claims', 14, N'late_submission'),
    (N'claims', 15, N'missing_required_receipt'),
    (N'claims', 16, N'policy_violation'),
    (N'claims', 17, N'status'),
    (N'claims', 18, N'decision_date'),
    (N'claims', 19, N'rejection_reason'),
    (N'reimbursements', 1, N'reimbursement_id'),
    (N'reimbursements', 2, N'claim_id'),
    (N'reimbursements', 3, N'approval_date'),
    (N'reimbursements', 4, N'payment_date'),
    (N'reimbursements', 5, N'paid_amount'),
    (N'reimbursements', 6, N'reimbursement_status'),
    (N'reimbursements', 7, N'approved_amount'),
    (N'anomaly_labels', 1, N'source_claim_id'),
    (N'anomaly_labels', 2, N'claim_id'),
    (N'anomaly_labels', 3, N'pattern');

DECLARE @Actual TABLE (
    table_name sysname,
    column_id int,
    column_name sysname,
    data_type sysname,
    max_length smallint,
    is_nullable bit
);

INSERT @Actual
SELECT t.name, c.column_id, c.name,
       TYPE_NAME(c.user_type_id), c.max_length, c.is_nullable
FROM sys.tables AS t
JOIN sys.schemas AS s ON s.schema_id = t.schema_id
JOIN sys.columns AS c ON c.object_id = t.object_id
WHERE s.name = N'bronze';

-- Report table/column checks. NVARCHAR(100) has max_length=200 bytes.
SELECT e.table_name,
       COUNT(*) AS expected_columns,
       SUM(CASE WHEN a.column_name = e.column_name
                 AND a.data_type = N'nvarchar'
                 AND a.max_length = 200
                 AND a.is_nullable = 1
                THEN 1 ELSE 0 END) AS matching_columns
FROM @Expected AS e
LEFT JOIN @Actual AS a
  ON a.table_name = e.table_name AND a.column_id = e.column_id
GROUP BY e.table_name
ORDER BY e.table_name;

-- Full outer join catches missing columns AND unexpected tables/columns.
IF EXISTS (
    SELECT 1
    FROM @Expected AS e
    FULL OUTER JOIN @Actual AS a
      ON e.table_name = a.table_name AND e.column_id = a.column_id
    WHERE e.table_name IS NULL OR a.table_name IS NULL
       OR e.column_name <> a.column_name
       OR a.data_type <> N'nvarchar' OR a.max_length <> 200
       OR a.is_nullable <> 1
)
BEGIN
    SELECT COALESCE(e.table_name,a.table_name) AS table_name,
           COALESCE(e.column_id,a.column_id) AS column_position,
           e.column_name AS expected_column, a.column_name AS actual_column,
           a.data_type, a.max_length, a.is_nullable
    FROM @Expected AS e
    FULL OUTER JOIN @Actual AS a
      ON e.table_name = a.table_name AND e.column_id = a.column_id
    WHERE e.table_name IS NULL OR a.table_name IS NULL
       OR e.column_name <> a.column_name
       OR a.data_type <> N'nvarchar' OR a.max_length <> 200
       OR a.is_nullable <> 1
    ORDER BY table_name, column_position;
    THROW 51003, 'Bronze structure mismatch. Preserve old tables and investigate.', 1;
END;

-- Initial Bronze tables should be heaps without additional indexes.
IF EXISTS (
    SELECT 1 FROM sys.indexes AS i
    JOIN sys.tables AS t ON i.object_id = t.object_id
    JOIN sys.schemas AS s ON t.schema_id = s.schema_id
    WHERE s.name = N'bronze' AND i.index_id > 0
)
    THROW 51004, 'Existing Bronze indexes detected. Review before proceeding.', 1;

IF EXISTS (
    SELECT 1 FROM sys.tables AS t
    JOIN sys.schemas AS s ON s.schema_id = t.schema_id
    JOIN sys.partitions AS p ON p.object_id = t.object_id
    WHERE s.name = N'bronze' AND p.index_id IN (0, 1) AND p.rows > 0
)
    THROW 51005, 'Bronze already contains data. Stop and investigate.', 1;

DECLARE @Inventory TABLE (table_name sysname, actual_rows bigint, future_expected_rows bigint);
INSERT @Inventory
SELECT N'departments', COUNT_BIG(*), 10 FROM bronze.[departments]
UNION ALL
SELECT N'categories', COUNT_BIG(*), 9 FROM bronze.[categories]
UNION ALL
SELECT N'employees', COUNT_BIG(*), 30000 FROM bronze.[employees]
UNION ALL
SELECT N'vendors', COUNT_BIG(*), 2000 FROM bronze.[vendors]
UNION ALL
SELECT N'dates', COUNT_BIG(*), 1186 FROM bronze.[dates]
UNION ALL
SELECT N'budgets', COUNT_BIG(*), 360 FROM bronze.[budgets]
UNION ALL
SELECT N'claims', COUNT_BIG(*), 500000 FROM bronze.[claims]
UNION ALL
SELECT N'reimbursements', COUNT_BIG(*), 467093 FROM bronze.[reimbursements]
UNION ALL
SELECT N'anomaly_labels', COUNT_BIG(*), 2500 FROM bronze.[anomaly_labels]
OPTION (MAXDOP 1);

SELECT table_name, actual_rows, future_expected_rows,
       CASE WHEN actual_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS empty_check
FROM @Inventory ORDER BY table_name;

IF EXISTS (SELECT 1 FROM @Inventory WHERE actual_rows <> 0)
    THROW 51006, 'Bronze is not empty. Do not load again.', 1;

SELECT COUNT(*) AS bronze_tables,
       (SELECT COUNT(*) FROM @Actual) AS bronze_columns,
       SUM(actual_rows) AS current_rows,
       SUM(future_expected_rows) AS future_expected_rows,
       'PASS' AS validation_result
FROM @Inventory;
PRINT 'BRONZE STRUCTURE VALIDATION: PASSED';
