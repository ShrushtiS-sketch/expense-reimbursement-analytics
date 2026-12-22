USE ExpenseAnalyticsDB;
GO
-- Review latest attempt and, if it was blocked, the latest successful load.
DECLARE @run bigint=(SELECT MAX(run_id) FROM audit.silver_load_runs);
DECLARE @success bigint=(SELECT MAX(run_id) FROM audit.silver_load_runs WHERE status='SUCCESS');
SELECT run_id,bronze_quality_run_id,status,committed_rows,checks,passed,failed,last_stage,
       error_number,error_message,
       DATEDIFF_BIG(millisecond,started_at_utc,finished_at_utc)/1000.0 AS duration_seconds
FROM audit.silver_load_runs WHERE run_id=@run;
SELECT check_name,expected_value,actual_value,status
FROM audit.silver_load_checks WHERE run_id=@run AND status='FAIL';
SELECT check_name,expected_value,actual_value,status
FROM audit.silver_load_checks WHERE run_id=@success AND check_name LIKE 'silver[_]rows[_]%'
ORDER BY check_name;
SELECT check_name,expected_value,actual_value,status
FROM audit.silver_load_checks WHERE run_id=@success AND check_name LIKE 'python[_]%'
ORDER BY check_name;
SELECT TOP(10) run_id,status,committed_rows,checks,passed,failed,last_stage
FROM audit.silver_load_runs ORDER BY run_id DESC;
GO
