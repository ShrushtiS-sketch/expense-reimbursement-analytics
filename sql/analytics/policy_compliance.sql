USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;


-- Q16. Policy violation rate by category. Individual flags may overlap.
SELECT k.category_name,COUNT_BIG(*) AS claims,
 SUM(CONVERT(bigint,f.policy_violation)) AS violating_claims,
 SUM(CONVERT(bigint,f.over_limit)) AS over_limit_claims,
 SUM(CONVERT(bigint,f.late_submission)) AS late_claims,
 SUM(CONVERT(bigint,f.missing_required_receipt)) AS missing_required_receipt_claims,
 ROUND(100.0*SUM(CONVERT(bigint,f.policy_violation))/NULLIF(COUNT_BIG(*),0),4) AS violation_pct
FROM gold.fact_expense f JOIN gold.dim_category k ON k.category_key=f.category_key
GROUP BY k.category_name ORDER BY violation_pct DESC,k.category_name OPTION(MAXDOP 1);

-- Q17. Employee violation rates with >=20 claims (illustrative minimum sample).
;WITH e AS (
 SELECT employee_key,COUNT_BIG(*) AS claims,SUM(CONVERT(bigint,policy_violation)) AS violations
 FROM gold.fact_expense GROUP BY employee_key HAVING COUNT_BIG(*)>=20
), r AS (
 SELECT *,ROUND(100.0*violations/NULLIF(claims,0),4) AS violation_pct FROM e
)
SELECT TOP(20) d.employee_id,d.employee_name,r.claims,r.violations,r.violation_pct
FROM r JOIN gold.dim_employee d ON d.employee_key=r.employee_key
WHERE r.violations>0
ORDER BY r.violation_pct DESC,r.claims DESC,d.employee_id OPTION(MAXDOP 1);

-- Q18. Employee-department total spend compared with department employee averages.
-- Denominator: employees with at least one claim in the department.
;WITH e AS (
 SELECT department_key,employee_key,CONVERT(decimal(19,2),SUM(claimed_amount)) AS spend
 FROM gold.fact_expense GROUP BY department_key,employee_key
), w AS (
 SELECT *,AVG(spend) OVER(PARTITION BY department_key) AS department_employee_avg,
 DENSE_RANK() OVER(PARTITION BY department_key ORDER BY spend DESC) AS spending_rank
 FROM e
)
SELECT d.department_name,emp.employee_id,emp.employee_name,w.spend,w.department_employee_avg,w.spending_rank
FROM w JOIN gold.dim_department d ON d.department_key=w.department_key
JOIN gold.dim_employee emp ON emp.employee_key=w.employee_key
WHERE w.spend>w.department_employee_avg AND w.spending_rank<=5
ORDER BY d.department_name,w.spending_rank,emp.employee_id OPTION(MAXDOP 1);

-- Q19. EXISTS: claims with a policy violation for employees having >=3 violations.
;WITH frequent AS (
 SELECT employee_key FROM gold.fact_expense WHERE policy_violation=1
 GROUP BY employee_key HAVING COUNT_BIG(*)>=3
)
SELECT COUNT_BIG(*) AS violating_claims_from_frequent_violators,
 SUM(f.claimed_amount) AS claimed_inr
FROM gold.fact_expense f WHERE f.policy_violation=1
AND EXISTS(SELECT 1 FROM frequent e WHERE e.employee_key=f.employee_key) OPTION(MAXDOP 1);
