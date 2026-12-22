USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;


-- Enable actual execution plan in SSMS (Ctrl+M). Run this file before and after
-- the OPTIONAL index. Use the SAME query and parameters when comparing.
-- No cache clearing, no server configuration changes.
DECLARE @department_key int=(SELECT department_key FROM gold.dim_department WHERE department_name=N'Sales');
IF @department_key IS NULL THROW 51302,'Sales department not found.',1;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
-- A: non-sargable date expression. Both queries produce the same totals.
SELECT COUNT_BIG(*) AS claims,SUM(claimed_amount) AS claimed_inr,SUM(approved_amount) AS approved_inr
FROM gold.fact_expense
WHERE department_key=@department_key AND expense_date_key/10000=2025
OPTION(MAXDOP 1,RECOMPILE);

-- B: sargable date-key range. Use this query for the before/after index test.
SELECT COUNT_BIG(*) AS claims,SUM(claimed_amount) AS claimed_inr,SUM(approved_amount) AS approved_inr
FROM gold.fact_expense
WHERE department_key=@department_key AND expense_date_key>=20250101 AND expense_date_key<20260101
OPTION(MAXDOP 1,RECOMPILE);
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
