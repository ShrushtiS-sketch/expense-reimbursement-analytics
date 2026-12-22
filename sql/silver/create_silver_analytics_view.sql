USE ExpenseAnalyticsDB;
GO
-- Claim and reimbursement grain: one row per claim. No materialized copy.
CREATE OR ALTER VIEW silver.vw_claim_reimbursement
AS
SELECT c.claim_id,c.employee_id,c.category_id,c.vendor_id,c.expense_date,
       c.expense_month,c.submission_date,c.amount AS claimed_amount,
       c.status AS claim_status,c.policy_violation,c.submission_lag_days,c.approval_days,
       r.reimbursement_id,r.approval_date,r.payment_date,r.reimbursement_status,
       r.approved_amount,r.paid_amount,r.outstanding_amount,r.payment_lag_days,
       CASE WHEN r.reimbursement_status=N'Paid'
            THEN DATEDIFF(day,c.submission_date,r.payment_date) END AS paid_turnaround_days
FROM silver.claims c
LEFT JOIN silver.reimbursements r ON r.claim_id=c.claim_id;
GO
