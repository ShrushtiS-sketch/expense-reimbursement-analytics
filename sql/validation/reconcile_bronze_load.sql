-- Independent read-only reconciliation after the successful load.
USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;
IF DB_NAME() <> N'ExpenseAnalyticsDB'
    THROW 51000, 'Wrong database.', 1;

DECLARE @Results TABLE (table_name sysname, expected_rows bigint, actual_rows bigint);
INSERT @Results
SELECT N'departments',10,COUNT_BIG(*) FROM bronze.departments
UNION ALL SELECT N'categories',9,COUNT_BIG(*) FROM bronze.categories
UNION ALL SELECT N'employees',30000,COUNT_BIG(*) FROM bronze.employees
UNION ALL SELECT N'vendors',2000,COUNT_BIG(*) FROM bronze.vendors
UNION ALL SELECT N'dates',1186,COUNT_BIG(*) FROM bronze.dates
UNION ALL SELECT N'budgets',360,COUNT_BIG(*) FROM bronze.budgets
UNION ALL SELECT N'claims',500000,COUNT_BIG(*) FROM bronze.claims
UNION ALL SELECT N'reimbursements',467093,COUNT_BIG(*) FROM bronze.reimbursements
UNION ALL SELECT N'anomaly_labels',2500,COUNT_BIG(*) FROM bronze.anomaly_labels
OPTION (MAXDOP 1);

SELECT table_name,expected_rows,actual_rows,actual_rows-expected_rows AS difference,
       CASE WHEN actual_rows=expected_rows THEN 'PASS' ELSE 'FAIL' END AS validation
FROM @Results ORDER BY table_name;

DECLARE @RunId bigint=(SELECT MAX(run_id) FROM audit.bronze_load_runs WHERE status='SUCCESS');
SELECT TOP (10) run_id,status,committed_rows,last_file,error_number,error_message,
       DATEDIFF_BIG(millisecond,started_at_utc,finished_at_utc) AS duration_ms
FROM audit.bronze_load_runs ORDER BY run_id DESC;

SELECT run_id,COUNT(*) AS file_count,SUM(expected_rows) AS source_rows,
       SUM(loaded_rows) AS loaded_rows
FROM audit.bronze_load_files WHERE run_id=@RunId GROUP BY run_id;

IF EXISTS (SELECT 1 FROM @Results WHERE expected_rows<>actual_rows)
    THROW 51012, 'Bronze source-to-target reconciliation failed.', 1;
IF @RunId IS NULL OR NOT EXISTS (
    SELECT 1 FROM audit.bronze_load_runs WHERE run_id=@RunId AND committed_rows=1003158
)
    THROW 51013, 'Successful audit record missing.', 1;
IF (SELECT COUNT(*) FROM audit.bronze_load_files WHERE run_id=@RunId)<>21
   OR EXISTS (SELECT 1 FROM audit.bronze_load_files
              WHERE run_id=@RunId AND expected_rows<>loaded_rows)
   OR (SELECT SUM(loaded_rows) FROM audit.bronze_load_files WHERE run_id=@RunId)<>1003158
    THROW 51014, 'File audit reconciliation failed.', 1;
SELECT COUNT(*) AS tables_validated,SUM(expected_rows) AS source_rows,
       SUM(actual_rows) AS bronze_rows,'PASS' AS result
FROM @Results;
PRINT 'BRONZE SOURCE-TO-TARGET RECONCILIATION: PASSED';
