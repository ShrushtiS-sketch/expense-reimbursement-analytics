USE ExpenseAnalyticsDB;
GO
IF DB_NAME() <> N'ExpenseAnalyticsDB'
    THROW 51000, 'Wrong database.', 1;

SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'audit.bronze_load_runs', N'U') IS NULL
    BEGIN
        CREATE TABLE audit.bronze_load_runs (
            run_id bigint IDENTITY(1,1) PRIMARY KEY,
            source_root nvarchar(2048) NOT NULL,
            started_at_utc datetime2(3) NOT NULL,
            finished_at_utc datetime2(3) NULL,
            status varchar(12) NOT NULL CHECK (status IN ('STARTED','SUCCESS','FAILED')),
            expected_rows bigint NOT NULL,
            committed_rows bigint NOT NULL DEFAULT 0,
            last_file nvarchar(128) NULL,
            error_number int NULL,
            error_message nvarchar(4000) NULL
        );
    END;
    IF OBJECT_ID(N'audit.bronze_load_files', N'U') IS NULL
    BEGIN
        CREATE TABLE audit.bronze_load_files (
            run_id bigint NOT NULL REFERENCES audit.bronze_load_runs(run_id),
            load_order int NOT NULL,
            target_table sysname NOT NULL,
            file_name nvarchar(128) NOT NULL,
            expected_rows bigint NOT NULL,
            loaded_rows bigint NOT NULL,
            row_terminator varchar(8) NOT NULL,
            source_sha256 char(64) NOT NULL,
            duration_ms bigint NOT NULL,
            CONSTRAINT PK_bronze_load_files PRIMARY KEY (run_id, load_order)
        );
    END;
    COMMIT;
    PRINT 'BRONZE AUDIT TABLES READY';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
