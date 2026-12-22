-- Safe to rerun. Does not drop an existing database or schema.
USE master;
GO
SET IMPLICIT_TRANSACTIONS OFF;

IF DB_ID(N'ExpenseAnalyticsDB') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE [ExpenseAnalyticsDB];');
    -- Practice database only: choose SIMPLE at creation.
    -- This statement does NOT change recovery for an existing database.
    ALTER DATABASE [ExpenseAnalyticsDB] SET RECOVERY SIMPLE;
    PRINT 'Created ExpenseAnalyticsDB (SIMPLE recovery).';
END
ELSE
    PRINT 'ExpenseAnalyticsDB already exists; keeping it unchanged.';
GO
USE ExpenseAnalyticsDB;
GO
IF DB_NAME() <> N'ExpenseAnalyticsDB'
    THROW 51000, 'Wrong database. Stop execution.', 1;

IF SCHEMA_ID(N'bronze') IS NULL
    EXEC(N'CREATE SCHEMA [bronze] AUTHORIZATION [dbo];');
IF SCHEMA_ID(N'silver') IS NULL
    EXEC(N'CREATE SCHEMA [silver] AUTHORIZATION [dbo];');
IF SCHEMA_ID(N'gold') IS NULL
    EXEC(N'CREATE SCHEMA [gold] AUTHORIZATION [dbo];');
IF SCHEMA_ID(N'audit') IS NULL
    EXEC(N'CREATE SCHEMA [audit] AUTHORIZATION [dbo];');

SELECT DB_NAME() AS current_database, name AS schema_name
FROM sys.schemas
WHERE name IN (N'bronze', N'silver', N'gold', N'audit')
ORDER BY name;

SELECT name, recovery_model_desc, state_desc
FROM sys.databases
WHERE name = DB_NAME();
