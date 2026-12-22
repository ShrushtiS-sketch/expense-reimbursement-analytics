USE ExpenseAnalyticsDB;
GO
DECLARE @run bigint=(SELECT MAX(run_id) FROM audit.bronze_quality_runs);
SELECT run_id,status,checks,passed,failed,started_at_utc,finished_at_utc,error_message
FROM audit.bronze_quality_runs WHERE run_id=@run;
SELECT check_name,expected_value,actual_value,status
FROM audit.bronze_quality_checks WHERE run_id=@run AND status='FAIL';
SELECT check_name,expected_value,actual_value,status
FROM audit.bronze_quality_checks WHERE run_id=@run AND check_name LIKE 'python[_]%'
ORDER BY check_name;
SELECT TOP(10) run_id,status,checks,passed,failed,
       DATEDIFF_BIG(millisecond,started_at_utc,finished_at_utc)/1000.0 AS duration_seconds
FROM audit.bronze_quality_runs ORDER BY run_id DESC;
GO
