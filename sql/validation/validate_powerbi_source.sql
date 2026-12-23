USE ExpenseAnalyticsDB;
GO

SET NOCOUNT ON;

-- ====================================================
-- 1. Verify Gold warehouse row counts
-- ====================================================

;WITH TableCounts AS
(
    SELECT
        'dim_department' AS table_name,
        COUNT_BIG(*) AS actual_rows,
        10 AS expected_rows
    FROM gold.dim_department

    UNION ALL

    SELECT
        'dim_category',
        COUNT_BIG(*),
        9
    FROM gold.dim_category

    UNION ALL

    SELECT
        'dim_employee',
        COUNT_BIG(*),
        30000
    FROM gold.dim_employee

    UNION ALL

    SELECT
        'dim_vendor',
        COUNT_BIG(*),
        2001
    FROM gold.dim_vendor

    UNION ALL

    SELECT
        'dim_date',
        COUNT_BIG(*),
        1186
    FROM gold.dim_date

    UNION ALL

    SELECT
        'fact_expense',
        COUNT_BIG(*),
        500000
    FROM gold.fact_expense

    UNION ALL

    SELECT
        'fact_budget',
        COUNT_BIG(*),
        360
    FROM gold.fact_budget
)

SELECT
    table_name,
    expected_rows,
    actual_rows,
    CASE
        WHEN actual_rows = expected_rows THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM TableCounts
ORDER BY table_name
OPTION (MAXDOP 1);

-- ====================================================
-- 2. Verify relationship integrity
-- ====================================================

SELECT
    COUNT_BIG(*) AS total_expense_rows,

    COUNT_BIG(
        CASE WHEN e.employee_key IS NULL THEN 1 END
    ) AS orphan_employee,

    COUNT_BIG(
        CASE WHEN d.department_key IS NULL THEN 1 END
    ) AS orphan_department,

    COUNT_BIG(
        CASE WHEN c.category_key IS NULL THEN 1 END
    ) AS orphan_category,

    COUNT_BIG(
        CASE WHEN v.vendor_key IS NULL THEN 1 END
    ) AS orphan_vendor,

    COUNT_BIG(
        CASE WHEN dt.date_key IS NULL THEN 1 END
    ) AS orphan_expense_date

FROM gold.fact_expense AS f

LEFT JOIN gold.dim_employee AS e
    ON f.employee_key = e.employee_key

LEFT JOIN gold.dim_department AS d
    ON f.department_key = d.department_key

LEFT JOIN gold.dim_category AS c
    ON f.category_key = c.category_key

LEFT JOIN gold.dim_vendor AS v
    ON f.vendor_key = v.vendor_key

LEFT JOIN gold.dim_date AS dt
    ON f.expense_date_key = dt.date_key

OPTION (MAXDOP 1);

-- ====================================================
-- 3. Budget relationship integrity
-- ====================================================

SELECT
    COUNT_BIG(*) AS total_budget_rows,

    COUNT_BIG(
        CASE WHEN d.department_key IS NULL THEN 1 END
    ) AS orphan_budget_department,

    COUNT_BIG(
        CASE WHEN dt.date_key IS NULL THEN 1 END
    ) AS orphan_budget_date,

    COUNT_BIG(
        CASE WHEN DAY(dt.calendar_date) <> 1 THEN 1 END
    ) AS invalid_budget_month_date

FROM gold.fact_budget AS b

LEFT JOIN gold.dim_department AS d
    ON b.department_key = d.department_key

LEFT JOIN gold.dim_date AS dt
    ON b.month_date_key = dt.date_key

OPTION (MAXDOP 1);

-- ====================================================
-- 4. Validate date dimension
-- ====================================================

SELECT
    MIN(calendar_date) AS first_date,
    MAX(calendar_date) AS last_date,
    COUNT_BIG(*) AS total_dates,
    COUNT(DISTINCT calendar_date) AS distinct_dates,

    DATEDIFF(
        DAY,
        MIN(calendar_date),
        MAX(calendar_date)
    ) + 1 AS expected_continuous_dates

FROM gold.dim_date;

-- ====================================================
-- 5. Financial and operational control totals
-- ====================================================

SELECT
    COUNT_BIG(*) AS total_claims,

    COUNT_BIG(
        CASE WHEN claim_status = 'Approved' THEN 1 END
    ) AS approved_claims,

    COUNT_BIG(
        CASE WHEN claim_status = 'Rejected' THEN 1 END
    ) AS rejected_claims,

    COUNT_BIG(
        CASE WHEN claim_status = 'Pending' THEN 1 END
    ) AS pending_claims,

    COUNT_BIG(
        CASE WHEN reimbursement_status = 'Paid'
        THEN 1 END
    ) AS paid_reimbursements,

    COUNT_BIG(
        CASE WHEN reimbursement_status = 'Awaiting Payment'
        THEN 1 END
    ) AS awaiting_payment,

    COUNT_BIG(
        CASE WHEN policy_violation = 1 THEN 1 END
    ) AS policy_violations,

    SUM(claimed_amount) AS claimed_inr,
    SUM(approved_amount) AS approved_inr,
    SUM(paid_amount) AS paid_inr,
    SUM(outstanding_amount) AS outstanding_inr,

    SUM(approved_amount)
        - SUM(paid_amount)
        - SUM(outstanding_amount)
        AS reconciliation_difference

FROM gold.fact_expense
OPTION (MAXDOP 1);

-- ====================================================
-- 6. Budget control total
-- ====================================================

SELECT
    COUNT_BIG(*) AS budget_records,
    SUM(budget_amount) AS total_budget_inr
FROM gold.fact_budget
OPTION (MAXDOP 1);

-- ====================================================
-- 7. Duplicate budget grain check
-- ====================================================

SELECT
    department_key,
    month_date_key,
    COUNT_BIG(*) AS record_count

FROM gold.fact_budget

GROUP BY
    department_key,
    month_date_key

HAVING COUNT_BIG(*) > 1

OPTION (MAXDOP 1);