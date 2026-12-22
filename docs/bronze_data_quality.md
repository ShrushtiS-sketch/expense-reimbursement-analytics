Bronze data quality validation
V2: 500,000 claims; 1,003,158 total records. Source controls are taken from
reports/data_quality_summary.json and reports/eda/eda_summary.json.
Reporting cutoff: 2026-03-31. These controls apply only to the validated V2 snapshot.
Execution
Run the audit table DDL, procedure DDL, runner, then review script, in that order.
Use ExpenseAnalyticsDB and autocommit. Do not run ingestion or transformations concurrently.
Checks
The full validation path evaluates 101 checks. Counts and required fields/keys are
gates: if either fails, the run records the checks completed so far and exits FAIL.
Later checks validate references, business rules and selected Python EDA controls.
An execution error is logged separately as ERROR where the connection survives.
A cancellation or server crash may leave STARTED; investigate before proceeding.
Run IDs in the quality audit are independent of ingestion IDs.
Bronze is read-only during validation. Typed session-local temporary tables and
nonunique indexes support joins without creating permanent Silver tables. MAXDOP 1
reduces parallel execution pressure, but does not enforce a memory cap.
Run with other memory-heavy applications closed.
Suspicious duplicate labels are synthetic test labels, not evidence of fraud.
The full Python EDA distribution and batch-local duplicate-candidate count are
not asserted here; this is not a one-for-one reproduction of all Python checks.
Results
Record actual run ID, checks passed/failed and runtime after executing in SSMS.
Expected: PASS with 101/101 checks. SQL runtime testing is performed on the local
SQL Server instance, not in the code generation environment.


## Bronze Validation Results

- Dataset: V2 synthetic expense dataset
- Expense claims: 500,000
- Total Bronze records: 1,003,158
- Bronze tables: 9
- Validation run ID: [Actual run ID]
- Validation checks: [Actual checks]
- Passed: [Actual passed count]
- Failed: [Actual failed count]
- Execution duration: [Actual duration]
- Validation status: [Actual status]

### Financial Reconciliation

SQL Server results were compared with the
previously validated Python EDA control totals.

### Performance Optimization

- Single-threaded query execution hints
- Typed temporary working tables
- Temporary indexes
- Sequential validation stages
- Minimal result sets
- Persistent validation audit logs

### Data Quality Gate

The Bronze layer may proceed to Silver
only after successful data quality validation.