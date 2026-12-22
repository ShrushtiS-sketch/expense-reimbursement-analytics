Expense and Reimbursement Data Warehouse
Scope
Fictional Northwind Global, V2 synthetic dataset.
Source path: data/final/.
500,000 claims; 467,093 reimbursements; 1,003,158 total source records.
Nine logical source tables and 21 CSV files.
Expense period: 2023-01-01 through 2025-12-31.
Reporting date: 2026-03-31. Currency: INR.
Database
SQL Server: ExpenseAnalyticsDB
bronze: Raw CSV-aligned staging tables; bounded NVARCHAR(100) fields,
nullable, with no business keys or indexes at initial creation.
silver: Future validated, typed and standardized business data.
gold: Future analytical facts, dimensions and KPI views.
audit: Future ETL run history, errors and reconciliation results.
Data flow
Python source -> Bronze -> Silver -> Gold -> Excel / Power BI.
Audit tracks loading and validation. Python data-quality and EDA reports
provide reference values for downstream reconciliation.
Bronze contract
The nine Bronze tables preserve source header names and order.
Claims, reimbursements and anomaly labels each combine five batch CSVs
during future ingestion. This setup creates empty tables only.
The validation script checks their metadata and emptiness.
No database or table is dropped, truncated or reloaded by these scripts.
Existing databases and nonempty Bronze/Silver/Gold tables must be reviewed
before continuing. No SQL Server configuration is changed automatically.
Execution order
sql/setup/inspect_server.sql
sql/setup/create_database_schemas.sql
sql/bronze/create_bronze_tables.sql
sql/validation/validate_bronze_structure.sql
Performance
Keep source CSVs in data/final; load sequentially in future.
Avoid NVARCHAR(MAX) for fixed-size source fields.
Apply typed keys and appropriate indexes in Silver/Gold when needed.
Measure memory and execution time before tuning the SQL Server instance.