USE ExpenseAnalyticsDB;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Benchmark 1: Enterprise financial aggregation

SELECT
    COUNT_BIG(*) AS total_claims,
    SUM(claimed_amount) AS claimed_inr,
    SUM(approved_amount) AS approved_inr
FROM gold.fact_expense

OPTION (MAXDOP 1);


-- Benchmark 2: Departmental expenditure

SELECT
    d.department_name,
    SUM(f.claimed_amount) AS claimed_inr
FROM gold.fact_expense AS f

JOIN gold.dim_department AS d
    ON f.department_key = d.department_key

GROUP BY d.department_name

ORDER BY claimed_inr DESC

OPTION (MAXDOP 1);


-- Benchmark 3: Outstanding reimbursements

SELECT
    COUNT_BIG(*) AS outstanding_count,
    SUM(outstanding_amount) AS outstanding_inr
FROM gold.fact_expense

WHERE reimbursement_status = 'Awaiting Payment'

OPTION (MAXDOP 1);


-- Benchmark 4: Annual expenditure

SELECT
    d.year,
    SUM(f.claimed_amount) AS claimed_inr
FROM gold.fact_expense AS f

JOIN gold.dim_date AS d
    ON f.expense_date_key = d.date_key

GROUP BY d.year

ORDER BY d.year

OPTION (MAXDOP 1);


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;