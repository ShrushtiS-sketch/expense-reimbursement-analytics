USE ExpenseAnalyticsDB;
GO
DECLARE @run bigint=(SELECT MAX(run_id) FROM audit.gold_load_runs),
        @success bigint=(SELECT MAX(run_id) FROM audit.gold_load_runs WHERE status='SUCCESS');
SELECT run_id,silver_load_run_id,status,committed_rows,checks,passed,failed,last_stage,error_number,error_message,
 DATEDIFF_BIG(millisecond,started_at_utc,finished_at_utc)/1000.0 duration_seconds
FROM audit.gold_load_runs WHERE run_id=@run;
SELECT check_name,expected_value,actual_value,status FROM audit.gold_load_checks WHERE run_id=@run AND status='FAIL';
SELECT check_name,expected_value,actual_value,status FROM audit.gold_load_checks WHERE run_id=@success AND check_name LIKE 'gold[_]rows[_]%' ORDER BY check_name;
SELECT check_name,expected_value,actual_value,status FROM audit.gold_load_checks WHERE run_id=@success AND check_name LIKE 'python[_]%' ORDER BY check_name;
GO
