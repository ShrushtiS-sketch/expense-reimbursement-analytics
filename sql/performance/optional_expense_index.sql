USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;


-- OPTIONAL ONLY: execute after recording baseline and confirming disk space.
-- This adds an index, not new fact rows; skip if the machine is under pressure.
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'gold.fact_expense')
 AND name=N'IX_fact_expense_department_date_analytics')
 CREATE NONCLUSTERED INDEX IX_fact_expense_department_date_analytics
 ON gold.fact_expense(department_key,expense_date_key)
 INCLUDE(claimed_amount,approved_amount) WITH(MAXDOP=1);
GO
-- Review index size and definition using sys.indexes / SSMS properties.
-- Optional cleanup: execute ONLY if you deliberately want to remove this test index.
-- DROP INDEX IX_fact_expense_department_date_analytics ON gold.fact_expense;
