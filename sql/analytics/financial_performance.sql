USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;


-- Q1. Enterprise KPI summary.
SELECT * FROM gold.vw_kpi_summary OPTION(MAXDOP 1);

-- Q2. Department ranking and contribution to claimed spend.
;WITH d AS (
 SELECT dep.department_key,dep.department_name,COUNT_BIG(*) AS claims,
        SUM(f.claimed_amount) AS claimed_inr,SUM(f.approved_amount) AS approved_inr
 FROM gold.fact_expense f JOIN gold.dim_department dep ON dep.department_key=f.department_key
 GROUP BY dep.department_key,dep.department_name
)
SELECT *,DENSE_RANK() OVER(ORDER BY claimed_inr DESC) AS spending_rank,
 ROUND(100.0*CONVERT(decimal(19,2),claimed_inr)/
 NULLIF(CONVERT(decimal(19,2),SUM(claimed_inr) OVER()),0),4) AS contribution_pct
FROM d ORDER BY spending_rank,department_key OPTION(MAXDOP 1);

-- Q3. Category Pareto: cumulative share across ranked categories.
;WITH c AS (
 SELECT k.category_key,k.category_name,SUM(f.claimed_amount) AS claimed_inr
 FROM gold.fact_expense f JOIN gold.dim_category k ON k.category_key=f.category_key
 GROUP BY k.category_key,k.category_name
), p AS (
 SELECT *,SUM(claimed_inr) OVER(ORDER BY claimed_inr DESC,category_key ROWS UNBOUNDED PRECEDING) AS cumulative_inr,
 SUM(claimed_inr) OVER() AS overall_inr FROM c
)
SELECT category_name,claimed_inr,
 ROUND(100.0*CONVERT(decimal(19,2),claimed_inr)/NULLIF(CONVERT(decimal(19,2),overall_inr),0),4) AS share_pct,
 ROUND(100.0*CONVERT(decimal(19,2),cumulative_inr)/NULLIF(CONVERT(decimal(19,2),overall_inr),0),4) AS cumulative_pct
FROM p ORDER BY claimed_inr DESC,category_key OPTION(MAXDOP 1);

-- Q4. Top ten known vendors, with stable tie-breaking.
SELECT TOP(10) v.vendor_id,v.vendor_name,COUNT_BIG(*) AS claims,SUM(f.claimed_amount) AS claimed_inr
FROM gold.fact_expense f JOIN gold.dim_vendor v ON v.vendor_key=f.vendor_key
WHERE v.vendor_id IS NOT NULL
GROUP BY v.vendor_id,v.vendor_name
ORDER BY claimed_inr DESC,v.vendor_id OPTION(MAXDOP 1);

-- Q5. Top three claims per department: ROW_NUMBER returns exactly three if available.
;WITH ranked AS (
 SELECT claim_id,department_key,claimed_amount,claim_status,
 ROW_NUMBER() OVER(PARTITION BY department_key ORDER BY claimed_amount DESC,claim_id) AS rn
 FROM gold.fact_expense
)
SELECT d.department_name,r.claim_id,r.claimed_amount,r.claim_status,r.rn
FROM ranked r JOIN gold.dim_department d ON d.department_key=r.department_key
WHERE rn<=3 ORDER BY d.department_name,r.rn OPTION(MAXDOP 1);

-- Q6. Employees whose total claim spend exceeds the overall employee average.
-- Include employees with zero claims in the denominator.
;WITH e AS (
 SELECT emp.employee_key,emp.employee_id,emp.employee_name,COALESCE(SUM(f.claimed_amount),0) AS employee_spend
 FROM gold.dim_employee emp LEFT JOIN gold.fact_expense f ON f.employee_key=emp.employee_key
 GROUP BY emp.employee_key,emp.employee_id,emp.employee_name
)
SELECT TOP(20) employee_id,employee_name,employee_spend
FROM e WHERE employee_spend>(SELECT AVG(employee_spend) FROM e)
ORDER BY employee_spend DESC,employee_id OPTION(MAXDOP 1);
