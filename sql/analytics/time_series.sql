USE ExpenseAnalyticsDB;
GO
SET NOCOUNT ON;


-- Q7. Monthly change, YoY change, running sum anad rolling 3-month average.
-- V2 has a complete 36-month expense calendar. Define months from the dimension
-- to retain zero-activity months in a future snapshot.
;WITH months AS (
 SELECT DISTINCT month_start FROM gold.dim_date WHERE calendar_date>='20230101' AND calendar_date<'20260101'
), m AS (
 SELECT m.month_start,COALESCE(v.total_claims,0) AS total_claims,
        CONVERT(decimal(19,2),COALESCE(v.claimed_inr,0)) AS claimed_inr
 FROM months m LEFT JOIN gold.vw_monthly_expense v ON v.month_start=m.month_start
), w AS (
 SELECT *,LAG(claimed_inr) OVER(ORDER BY month_start) AS prior_month,
 LAG(claimed_inr,12) OVER(ORDER BY month_start) AS prior_year_month,
 LEAD(claimed_inr) OVER(ORDER BY month_start) AS next_month,
 SUM(claimed_inr) OVER(ORDER BY month_start ROWS UNBOUNDED PRECEDING) AS running_inr,
 AVG(claimed_inr) OVER(ORDER BY month_start ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rolling_avg,
 COUNT(*) OVER(ORDER BY month_start ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS window_months
 FROM m
)
SELECT month_start,total_claims,claimed_inr,prior_month,prior_year_month,next_month,
 ROUND(100.0*(claimed_inr-prior_month)/NULLIF(prior_month,0),4) AS mom_pct,
 ROUND(100.0*(claimed_inr-prior_year_month)/NULLIF(prior_year_month,0),4) AS yoy_pct,
 running_inr,CASE WHEN window_months=3 THEN ROUND(rolling_avg,2) END AS rolling_3_month_avg
FROM w ORDER BY month_start OPTION(MAXDOP 1);

-- Q8. Annual growth, using original expense date.
;WITH a AS (
 SELECT d.[year] AS expense_year,COUNT_BIG(*) AS claims,
 CONVERT(decimal(19,2),SUM(f.claimed_amount)) AS claimed_inr
 FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key GROUP BY d.[year]
), w AS (
 SELECT *,LAG(claimed_inr) OVER(ORDER BY expense_year) AS previous_year FROM a
)
SELECT *,ROUND(100.0*(claimed_inr-previous_year)/NULLIF(previous_year,0),4) AS yoy_pct
FROM w ORDER BY expense_year OPTION(MAXDOP 1);

-- Q9. Highest-spending month for each department (tie-preserving rank).
;WITH m AS (
 SELECT f.department_key,d.month_start,SUM(f.claimed_amount) AS claimed_inr
 FROM gold.fact_expense f JOIN gold.dim_date d ON d.date_key=f.expense_date_key
 GROUP BY f.department_key,d.month_start
), r AS (
 SELECT *,RANK() OVER(PARTITION BY department_key ORDER BY claimed_inr DESC) AS spending_rank FROM m
)
SELECT dep.department_name,r.month_start,r.claimed_inr
FROM r JOIN gold.dim_department dep ON dep.department_key=r.department_key
WHERE r.spending_rank=1 ORDER BY dep.department_name,r.month_start OPTION(MAXDOP 1);
