USE ExpenseAnalyticsDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DROP TABLE IF EXISTS #PowerBIRiskCandidates;

-- ====================================================
-- Independent receipt-based risk screening
-- ====================================================

;WITH ReceiptClaims AS
(
    SELECT
        f.claim_id,
        f.employee_key,
        f.department_key,
        f.category_key,
        f.vendor_key,
        f.expense_date_key,
        f.claimed_amount,
        LTRIM(RTRIM(f.receipt_no)) AS receipt_no

    FROM gold.fact_expense AS f

    INNER JOIN gold.dim_vendor AS v
        ON f.vendor_key = v.vendor_key

    WHERE v.vendor_id IS NOT NULL
      AND NULLIF(LTRIM(RTRIM(f.receipt_no)), '') IS NOT NULL
),

ExactDuplicateGroups AS
(
    SELECT
        employee_key,
        vendor_key,
        category_key,
        expense_date_key,
        claimed_amount,
        receipt_no

    FROM ReceiptClaims

    GROUP BY
        employee_key,
        vendor_key,
        category_key,
        expense_date_key,
        claimed_amount,
        receipt_no

    HAVING COUNT_BIG(*) > 1
),

CrossEmployeeGroups AS
(
    SELECT
        vendor_key,
        expense_date_key,
        receipt_no

    FROM ReceiptClaims

    GROUP BY
        vendor_key,
        expense_date_key,
        receipt_no

    HAVING COUNT(DISTINCT employee_key) > 1
)

SELECT
    r.claim_id,
    r.employee_key,
    r.department_key,
    r.category_key,
    r.vendor_key,
    r.expense_date_key,
    r.claimed_amount,

    CAST(
        'Exact receipt match' AS VARCHAR(50)
    ) AS risk_rule

INTO #PowerBIRiskCandidates

FROM ReceiptClaims AS r

INNER JOIN ExactDuplicateGroups AS g
    ON r.employee_key = g.employee_key
   AND r.vendor_key = g.vendor_key
   AND r.category_key = g.category_key
   AND r.expense_date_key = g.expense_date_key
   AND r.claimed_amount = g.claimed_amount
   AND r.receipt_no = g.receipt_no

UNION ALL

SELECT
    r.claim_id,
    r.employee_key,
    r.department_key,
    r.category_key,
    r.vendor_key,
    r.expense_date_key,
    r.claimed_amount,

    CAST(
        'Cross-employee receipt match' AS VARCHAR(50)
    )

FROM ReceiptClaims AS r

INNER JOIN CrossEmployeeGroups AS g
    ON r.vendor_key = g.vendor_key
   AND r.expense_date_key = g.expense_date_key
   AND r.receipt_no = g.receipt_no

OPTION (MAXDOP 1);

-- ====================================================
-- Validate candidate grain
-- ====================================================

IF EXISTS
(
    SELECT
        claim_id,
        risk_rule

    FROM #PowerBIRiskCandidates

    GROUP BY
        claim_id,
        risk_rule

    HAVING COUNT_BIG(*) > 1
)
BEGIN
    THROW 51001,
        'Duplicate claim-rule combinations detected.',
        1;
END;

-- ====================================================
-- Safely refresh reporting snapshot
-- ====================================================

BEGIN TRY

    BEGIN TRANSACTION;

    IF OBJECT_ID(
        N'gold.powerbi_risk_candidates',
        N'U'
    ) IS NULL
    BEGIN

        SELECT TOP (0)
            claim_id,
            employee_key,
            department_key,
            category_key,
            vendor_key,
            expense_date_key,
            claimed_amount,
            risk_rule

        INTO gold.powerbi_risk_candidates

        FROM #PowerBIRiskCandidates;

    END;

    DELETE FROM gold.powerbi_risk_candidates;

    INSERT INTO gold.powerbi_risk_candidates
    (
        claim_id,
        employee_key,
        department_key,
        category_key,
        vendor_key,
        expense_date_key,
        claimed_amount,
        risk_rule
    )
    SELECT
        claim_id,
        employee_key,
        department_key,
        category_key,
        vendor_key,
        expense_date_key,
        claimed_amount,
        risk_rule

    FROM #PowerBIRiskCandidates;

    COMMIT TRANSACTION;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;

-- ====================================================
-- Screening results
-- ====================================================

SELECT
    risk_rule,
    COUNT_BIG(*) AS candidate_rule_records,
    COUNT(DISTINCT claim_id) AS distinct_candidates

FROM gold.powerbi_risk_candidates

GROUP BY risk_rule

ORDER BY risk_rule;

SELECT
    COUNT_BIG(*) AS total_rule_matches,
    COUNT(DISTINCT claim_id) AS unique_candidate_claims

FROM gold.powerbi_risk_candidates;

DROP TABLE IF EXISTS #PowerBIRiskCandidates;