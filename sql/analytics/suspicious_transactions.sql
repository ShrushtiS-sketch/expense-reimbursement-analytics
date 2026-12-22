USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;


-- Independent heuristic screening; never use anomaly labels in detection.
-- Run entire file as one session. Temporary flags are reset on rerun.
DROP TABLE IF EXISTS #CandidateRules;
CREATE TABLE #CandidateRules(
 rule_name varchar(32) COLLATE DATABASE_DEFAULT NOT NULL,
 claim_id nvarchar(100) COLLATE DATABASE_DEFAULT NOT NULL,
 PRIMARY KEY CLUSTERED(rule_name,claim_id)
);
RAISERROR(N'Rule 1: exact duplicate groups',0,1) WITH NOWAIT;
;WITH g AS (
 SELECT f.employee_key,f.vendor_key,f.category_key,f.expense_date_key,f.claimed_amount,f.receipt_no
 FROM gold.fact_expense f JOIN gold.dim_vendor v ON v.vendor_key=f.vendor_key
 WHERE v.vendor_id IS NOT NULL AND f.receipt_no IS NOT NULL
 GROUP BY f.employee_key,f.vendor_key,f.category_key,f.expense_date_key,f.claimed_amount,f.receipt_no
 HAVING COUNT_BIG(*)>1
)
INSERT #CandidateRules(rule_name,claim_id)
SELECT 'exact_duplicate',f.claim_id FROM gold.fact_expense f JOIN g
 ON f.employee_key=g.employee_key AND f.vendor_key=g.vendor_key AND f.category_key=g.category_key
 AND f.expense_date_key=g.expense_date_key AND f.claimed_amount=g.claimed_amount AND f.receipt_no=g.receipt_no
OPTION(MAXDOP 1);

RAISERROR(N'Rule 2: adjacent near-duplicate pairs',0,1) WITH NOWAIT;
;WITH w AS (
 SELECT f.claim_id,f.claimed_amount,d.calendar_date,
 LAG(f.claim_id) OVER(PARTITION BY f.employee_key,f.vendor_key,f.category_key ORDER BY d.calendar_date,f.claim_id) AS prev_id,
 LAG(f.claimed_amount) OVER(PARTITION BY f.employee_key,f.vendor_key,f.category_key ORDER BY d.calendar_date,f.claim_id) AS prev_amount,
 LAG(d.calendar_date) OVER(PARTITION BY f.employee_key,f.vendor_key,f.category_key ORDER BY d.calendar_date,f.claim_id) AS prev_date
 FROM gold.fact_expense f JOIN gold.dim_vendor v ON v.vendor_key=f.vendor_key
 JOIN gold.dim_date d ON d.date_key=f.expense_date_key
 WHERE v.vendor_id IS NOT NULL
), p AS (
 SELECT claim_id,prev_id FROM w WHERE prev_id IS NOT NULL AND DATEDIFF(day,prev_date,calendar_date) BETWEEN 0 AND 3
 AND ABS(claimed_amount-prev_amount)<=0.05*prev_amount
 AND (claimed_amount<>prev_amount OR calendar_date<>prev_date)
)
INSERT #CandidateRules(rule_name,claim_id)
SELECT DISTINCT 'near_duplicate',x.claim_id FROM p CROSS APPLY(VALUES(p.claim_id),(p.prev_id)) x(claim_id)
OPTION(MAXDOP 1);

RAISERROR(N'Rule 3: shared receipt across employees',0,1) WITH NOWAIT;
;WITH g AS (
 SELECT f.vendor_key,f.expense_date_key,f.receipt_no
 FROM gold.fact_expense f JOIN gold.dim_vendor v ON v.vendor_key=f.vendor_key
 WHERE v.vendor_id IS NOT NULL AND f.receipt_no IS NOT NULL
 GROUP BY f.vendor_key,f.expense_date_key,f.receipt_no HAVING COUNT(DISTINCT f.employee_key)>1
)
INSERT #CandidateRules(rule_name,claim_id)
SELECT 'cross_employee_receipt',f.claim_id FROM gold.fact_expense f JOIN g
 ON f.vendor_key=g.vendor_key AND f.expense_date_key=g.expense_date_key AND f.receipt_no=g.receipt_no
OPTION(MAXDOP 1);

RAISERROR(N'Rule 4: possible split expenses',0,1) WITH NOWAIT;
;WITH g AS (
 SELECT f.employee_key,f.category_key,f.expense_date_key
 FROM gold.fact_expense f JOIN gold.dim_category k ON k.category_key=f.category_key
 WHERE f.claimed_amount<=k.policy_limit
 GROUP BY f.employee_key,f.category_key,f.expense_date_key,k.policy_limit
 HAVING COUNT_BIG(*)>=2 AND SUM(f.claimed_amount)>k.policy_limit
)
INSERT #CandidateRules(rule_name,claim_id)
SELECT 'split_expense',f.claim_id FROM gold.fact_expense f JOIN g
 ON f.employee_key=g.employee_key AND f.category_key=g.category_key AND f.expense_date_key=g.expense_date_key
 JOIN gold.dim_category k ON k.category_key=f.category_key
 WHERE f.claimed_amount<=k.policy_limit OPTION(MAXDOP 1);

-- Labels are consulted only after rule flags are finalized.
-- Output 1: per-rule counts and labeled overlap. Rules can overlap.
SELECT r.rule_name,COUNT_BIG(*) AS candidates,SUM(f.claimed_amount) AS candidate_claimed_inr,
 SUM(CONVERT(bigint,CASE WHEN f.synthetic_anomaly_pattern IS NOT NULL THEN 1 ELSE 0 END)) AS overlap_with_any_injected_label
FROM #CandidateRules r JOIN gold.fact_expense f ON f.claim_id=r.claim_id
GROUP BY r.rule_name ORDER BY r.rule_name OPTION(MAXDOP 1);

-- Output 2: unique claims across rules, not summed per-rule amounts.
;WITH c AS (SELECT DISTINCT claim_id FROM #CandidateRules)
SELECT COUNT_BIG(*) AS unique_candidates,COALESCE(SUM(f.claimed_amount),0) AS distinct_candidate_claimed_inr,
 COALESCE(SUM(CONVERT(bigint,CASE WHEN f.synthetic_anomaly_pattern IS NOT NULL THEN 1 ELSE 0 END)),0) AS injected_label_overlap
FROM c JOIN gold.fact_expense f ON f.claim_id=c.claim_id OPTION(MAXDOP 1);

-- Output 3: per-pattern coverage (any rule flagged the labeled claim).
;WITH c AS (SELECT DISTINCT claim_id FROM #CandidateRules)
SELECT f.synthetic_anomaly_pattern,COUNT_BIG(*) AS injected_labels,
 SUM(CONVERT(bigint,CASE WHEN c.claim_id IS NOT NULL THEN 1 ELSE 0 END)) AS flagged_labels,
 ROUND(100.0*SUM(CONVERT(bigint,CASE WHEN c.claim_id IS NOT NULL THEN 1 ELSE 0 END))/NULLIF(COUNT_BIG(*),0),4) AS label_coverage_pct
FROM gold.fact_expense f LEFT JOIN c ON c.claim_id=f.claim_id
WHERE f.synthetic_anomaly_pattern IS NOT NULL
GROUP BY f.synthetic_anomaly_pattern ORDER BY f.synthetic_anomaly_pattern OPTION(MAXDOP 1);

-- Output 4: small review sample, one row per claim with number of triggered rules.
;WITH c AS (SELECT claim_id,COUNT(*) AS triggered_rules FROM #CandidateRules GROUP BY claim_id)
SELECT TOP(30) f.claim_id,f.claimed_amount,f.claim_status,c.triggered_rules,
 e.employee_id,k.category_name,d.calendar_date
FROM c JOIN gold.fact_expense f ON f.claim_id=c.claim_id
JOIN gold.dim_employee e ON e.employee_key=f.employee_key
JOIN gold.dim_category k ON k.category_key=f.category_key
JOIN gold.dim_date d ON d.date_key=f.expense_date_key
ORDER BY c.triggered_rules DESC,f.claimed_amount DESC,f.claim_id OPTION(MAXDOP 1);

-- Output 5: invariants; no fixed candidate count is assumed.
SELECT (SELECT COUNT_BIG(*) FROM #CandidateRules) AS rule_claim_pairs,
 (SELECT COUNT_BIG(*) FROM (SELECT DISTINCT claim_id FROM #CandidateRules) x) AS unique_candidates,
 (SELECT COUNT_BIG(*) FROM gold.fact_expense WHERE synthetic_anomaly_pattern IS NOT NULL) AS injected_labels,
 (SELECT COUNT_BIG(*) FROM #CandidateRules r WHERE NOT EXISTS(SELECT 1 FROM gold.fact_expense f WHERE f.claim_id=r.claim_id)) AS orphan_candidates
OPTION(MAXDOP 1);
DROP TABLE #CandidateRules;
