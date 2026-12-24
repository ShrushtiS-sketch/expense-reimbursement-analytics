USE ExpenseAnalyticsDB;
GO

SET NOCOUNT ON;

-- Database information

SELECT
    DB_NAME() AS database_name,
    SERVERPROPERTY('Edition') AS edition,
    SERVERPROPERTY('ProductVersion') AS version;


-- Database schema inventory

SELECT
    s.name AS schema_name,
    COUNT(t.object_id) AS table_count
FROM sys.schemas AS s
LEFT JOIN sys.tables AS t
    ON s.schema_id = t.schema_id
WHERE s.name IN (
    'bronze',
    'silver',
    'gold',
    'audit'
)
GROUP BY s.name
ORDER BY s.name;


-- Table row counts using partition metadata

SELECT
    s.name AS schema_name,
    t.name AS table_name,
    SUM(p.rows) AS row_count
FROM sys.tables AS t
JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
JOIN sys.partitions AS p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
    AND s.name IN ('bronze', 'silver', 'gold')
GROUP BY
    s.name,
    t.name
ORDER BY
    s.name,
    t.name;


-- Gold warehouse financial control totals

SELECT
    COUNT_BIG(*) AS total_claims,

    SUM(
        CASE WHEN claim_status = 'Approved'
        THEN 1 ELSE 0 END
    ) AS approved_claims,

    SUM(
        CASE WHEN claim_status = 'Rejected'
        THEN 1 ELSE 0 END
    ) AS rejected_claims,

    SUM(
        CASE WHEN claim_status = 'Pending'
        THEN 1 ELSE 0 END
    ) AS pending_claims,

    SUM(
        CASE WHEN reimbursement_status = 'Paid'
        THEN 1 ELSE 0 END
    ) AS paid_reimbursements,

    SUM(
        CASE
            WHEN reimbursement_status = 'Awaiting Payment'
            THEN 1 ELSE 0
        END
    ) AS awaiting_payment,

    SUM(
        CASE WHEN policy_violation = 1
        THEN 1 ELSE 0 END
    ) AS policy_violations,

    SUM(claimed_amount) AS claimed_inr,

    SUM(approved_amount) AS approved_inr,

    SUM(paid_amount) AS paid_inr,

    SUM(outstanding_amount) AS outstanding_inr

FROM gold.fact_expense

OPTION (MAXDOP 1);


-- Reimbursement SLA validation

SELECT

    COUNT_BIG(*) AS paid_reimbursements,

    SUM(
        CASE WHEN paid_turnaround_days <= 30
        THEN 1 ELSE 0 END
    ) AS within_sla,

    SUM(
        CASE WHEN paid_turnaround_days > 30
        THEN 1 ELSE 0 END
    ) AS beyond_sla,

    SUM(
        CASE WHEN paid_turnaround_days IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_turnaround,

    CAST(
        100.0 *
        SUM(
            CASE WHEN paid_turnaround_days <= 30
            THEN 1 ELSE 0 END
        )
        / NULLIF(COUNT_BIG(*), 0)

        AS DECIMAL(10, 4)
    ) AS sla_compliance_pct,

    AVG(
        CAST(paid_turnaround_days AS DECIMAL(18, 4))
    ) AS average_turnaround_days

FROM gold.fact_expense

WHERE reimbursement_status = 'Paid'

OPTION (MAXDOP 1);


-- Annual financial expenditure

SELECT

    d.year,

    COUNT_BIG(*) AS claims,

    SUM(f.claimed_amount) AS claimed_inr,

    SUM(f.approved_amount) AS approved_inr,

    SUM(f.paid_amount) AS paid_inr

FROM gold.fact_expense AS f

JOIN gold.dim_date AS d
    ON f.expense_date_key = d.date_key

GROUP BY d.year

ORDER BY d.year

OPTION (MAXDOP 1);


-- Financial reconciliation

SELECT

    SUM(approved_amount) AS approved_inr,

    SUM(paid_amount) AS paid_inr,

    SUM(outstanding_amount) AS outstanding_inr,

    SUM(approved_amount)
        - SUM(paid_amount)
        - SUM(outstanding_amount)
        AS reconciliation_difference,

    CASE
        WHEN ABS(
            SUM(approved_amount)
            - SUM(paid_amount)
            - SUM(outstanding_amount)
        ) < 0.01

        THEN 'PASS'

        ELSE 'FAIL'

    END AS reconciliation_status

FROM gold.fact_expense

OPTION (MAXDOP 1);


-- Budget control totals

SELECT

    COUNT_BIG(*) AS department_months,

    SUM(budget_amount) AS allocated_budget_inr

FROM gold.fact_budget;


-- Budget utilization and variance

WITH ExpenseTotals AS
(
    SELECT
        SUM(approved_amount) AS approved_inr
    FROM gold.fact_expense
),

BudgetTotals AS
(
    SELECT
        SUM(budget_amount) AS budget_inr
    FROM gold.fact_budget
)

SELECT

    e.approved_inr,

    b.budget_inr,

    e.approved_inr - b.budget_inr
        AS budget_variance_inr,

    CAST(
        100.0 * e.approved_inr
        / NULLIF(b.budget_inr, 0)
        AS DECIMAL(10, 4)
    ) AS budget_utilization_pct

FROM ExpenseTotals AS e

CROSS JOIN BudgetTotals AS b

OPTION (MAXDOP 1);


-- Department-month budget performance

WITH MonthlyExpense AS
(
    SELECT

        f.department_key,

        d.month_start,

        SUM(f.approved_amount) AS approved_inr

    FROM gold.fact_expense AS f

    JOIN gold.dim_date AS d
        ON f.expense_date_key = d.date_key

    GROUP BY
        f.department_key,
        d.month_start
)

SELECT

    COUNT_BIG(*) AS department_months,

    SUM(
        CASE
            WHEN COALESCE(e.approved_inr, 0) > b.budget_amount
            THEN 1 ELSE 0
        END
    ) AS over_budget_months,

    SUM(
        CASE
            WHEN COALESCE(e.approved_inr, 0) <= b.budget_amount
            THEN 1 ELSE 0
        END
    ) AS within_budget_months

FROM gold.fact_budget AS b

JOIN gold.dim_date AS d
    ON b.month_date_key = d.date_key

LEFT JOIN MonthlyExpense AS e
    ON b.department_key = e.department_key
    AND d.calendar_date = e.month_start

OPTION (MAXDOP 1);