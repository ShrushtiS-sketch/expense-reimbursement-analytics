Bronze ingestion
Source and contract
V2 synthetic data in data/final; 21 CSV files, 9 logical tables,
1,003,158 records including 500,000 claims. The Bronze structure
must pass the pre-load validation before the first load.
Execution
Run python python/prepare_bronze_load.py.
In SSMS execute sql/audit/create_bronze_audit_tables.sql.
Execute sql/bronze/create_bronze_load_procedure.sql.
Execute generated sql/bronze/run_bronze_load.sql exactly once.
Execute sql/validation/reconcile_bronze_load.sql.
Source preparation
The streaming Python preflight validates headers, field counts,
UTF-8 encoding, consistent LF or CRLF terminators, NVARCHAR(100)
field widths, and exact source row counts. It records a SHA-256
fingerprint for each file. SQL receives the verified inventory;
it does not recompute file hashes. Do not edit CSV files between
preflight and ingestion. Regenerate the invocation on each computer.
Loading and safeguards
SQL Server BULK INSERT loads one whitelisted file at a time.
The outer transaction is all-or-nothing; a failed run rolls back
new Bronze inserts and file-level audit records. The run-level
audit record remains, with its failed file and error message.
An application lock serializes procedure invocations, and table
locks plus exact emptiness checks prevent accidental reloading.
There is no destructive reload option.
25,000-row bulk batches are not independent commits inside the outer
transaction. Log space must accommodate the transaction. The exact
cumulative row count after each file is intentionally conservative.
Elapsed time depends on the local SQL instance and disk.
Audit
audit.bronze_load_runs tracks status, committed rows, errors and UTC timing.
audit.bronze_load_files contains committed per-file counts and durations.
A cancelled/disconnected session may leave STARTED status; confirm rollback
and emptiness before retrying. Never manually clear a populated Bronze layer.
Reconciliation
Nine table counts, total source/target count and 21 file-level audit
records must reconcile. This confirms completeness, not every field's
business meaning. Detailed field-level validation follows in Bronze QA.


## Ingestion Performance Results

- Source files: 21
- Target tables: 9
- Expected source records: 1,003,158
- Successfully loaded records: 1,003,158
- Failed table reconciliations: 0
- Execution duration: [Actual seconds]
- Ingestion throughput: [Actual rows per second]
- Ingestion status: SUCCESS

## Environment

- Database: ExpenseAnalyticsDB
- SQL Server: 2025 Express
- System memory: 8 GB
- Configured maximum SQL Server memory: 2048 MB
- Ingestion method: BULK INSERT
- Internal bulk batch size: 25,000
- Loading strategy: Sequential file processing

## Safeguards

- Source file inventory validation
- CSV schema and width validation
- Row count reconciliation
- Accidental reload prevention
- Transaction rollback
- Run-level and file-level audit logging
