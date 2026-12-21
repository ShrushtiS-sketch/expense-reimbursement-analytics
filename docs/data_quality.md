
# Data Quality Framework

## Objective

Validate the structural integrity, referential integrity,
financial accuracy and business-rule consistency of the
synthetic expense and reimbursement dataset.

## Dataset

- Source: data/final
- Generator version: 2.0
- Expense claims: 500,000
- Total source records: 1,003,158
- Logical tables: 9
- CSV files: 21

## Validation Dimensions

1. Completeness
2. Uniqueness
3. Accuracy
4. Consistency
5. Validity
6. Timeliness

## Validation Methodology

- Schema and source file verification
- Primary key validation
- Foreign key validation
- Employee hierarchy validation
- Financial amount validation
- Date consistency validation
- Currency conversion validation
- Independent policy flag calculation
- Reimbursement reconciliation
- Anomaly reference validation
- Manifest reconciliation

## Performance Optimization

Transaction records are audited in batches of
100,000 claims to reduce peak memory consumption.

## Business Anomalies

Missing optional fields, policy violations and
suspicious expense patterns are retained for
downstream business analysis.

Anomaly labels represent synthetic reference data,
not confirmed fraudulent activity.

## Generated Reports

- reports/data_quality_checks.csv
- reports/data_quality_summary.json
- reports/data_quality_overview.png

## Execution

python python/audit_data_quality.py

## Acceptance Criteria

All 82 implemented integrity checks must pass
before proceeding to the next project stage.

A failed validation requires investigation before
the data is used for downstream analytics.
