USE ExpenseAnalyticsDB;
GO
IF SCHEMA_ID(N'audit') IS NULL EXEC(N'CREATE SCHEMA audit');
GO
IF OBJECT_ID(N'audit.silver_load_runs',N'U') IS NULL
CREATE TABLE audit.silver_load_runs (
    run_id bigint IDENTITY(1,1) PRIMARY KEY,
    bronze_quality_run_id bigint NULL REFERENCES audit.bronze_quality_runs(run_id),
    started_at_utc datetime2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
    finished_at_utc datetime2(3) NULL,
    status varchar(10) NOT NULL CHECK(status IN ('STARTED','SUCCESS','FAILED','BLOCKED')),
    last_stage nvarchar(100) NULL,
    committed_rows bigint NOT NULL DEFAULT 0,
    checks int NULL,
    passed int NULL,
    failed int NULL,
    error_number int NULL,
    error_message nvarchar(2048) NULL
);
GO
IF OBJECT_ID(N'audit.silver_load_checks',N'U') IS NULL
CREATE TABLE audit.silver_load_checks (
    run_id bigint NOT NULL REFERENCES audit.silver_load_runs(run_id),
    check_name nvarchar(150) NOT NULL,
    expected_value decimal(38,4) NOT NULL,
    actual_value decimal(38,4) NULL,
    status varchar(4) NOT NULL CHECK(status IN ('PASS','FAIL')),
    PRIMARY KEY(run_id,check_name)
);
GO
