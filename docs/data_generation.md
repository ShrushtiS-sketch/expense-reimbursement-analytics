
# Synthetic Data Generation

## Generator
- File: python/generate_expense_data.py
- Version: 2.0
- Language: Python
- Libraries: NumPy and Pandas

## Configuration
- Claims: 500,000
- Employees: 30,000
- Vendors: 2,000
- Departments: 10
- Categories: 9
- Batch size: 100,000
- Random seed: 42
- Output directory: data/final
- Reporting currency: INR
- Analysis period: 2023-2025
- Reporting date: 2026-03-31

## Generation Features
- Department-specific expense patterns
- Employee activity profiles
- Seasonal spending patterns
- Annual growth assumptions
- Independent planned budgets
- Claim approval and rejection logic
- Reimbursement delays
- Missing receipt and vendor values
- Policy violation detection
- Synthetic anomaly injection

## Memory Optimization
Expense records are generated in five batches of
100,000 claims to reduce peak memory consumption.

## Validation
- Built-in batch-level validation
- Independent CSV row count validation
- Manifest reconciliation
- Source file count verification

## Data Limitations
All company records, employees, policies, exchange
rates and business assumptions are synthetic.
The generated data does not represent an actual
organization or confirmed fraud cases.
