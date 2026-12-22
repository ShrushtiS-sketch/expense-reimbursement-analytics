USE ExpenseAnalyticsDB;
GO
-- Run only on the intended local ExpenseAnalyticsDB instance.
CREATE OR ALTER PROCEDURE bronze.usp_load_bronze
    @SourceRoot nvarchar(2048),
    @FilesJson nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF DB_NAME() <> N'ExpenseAnalyticsDB'
        THROW 51000, 'Wrong database.', 1;
    IF @@TRANCOUNT <> 0
        THROW 51001, 'Execute without an existing transaction.', 1;
    SET IMPLICIT_TRANSACTIONS OFF;

    DECLARE @RunId bigint, @LastFile nvarchar(128), @Err int, @Error nvarchar(4000);
    INSERT audit.bronze_load_runs(source_root,started_at_utc,status,expected_rows)
    VALUES (COALESCE(@SourceRoot,N''),SYSUTCDATETIME(),'STARTED',1003158);
    SET @RunId = SCOPE_IDENTITY();

    BEGIN TRY
        IF NULLIF(@SourceRoot,N'') IS NULL OR ISJSON(@FilesJson) <> 1 OR @FilesJson IS NULL
            THROW 51002, 'Missing source root or invalid inventory JSON.', 1;

        DECLARE @Tables TABLE (target_table sysname PRIMARY KEY, expected_rows bigint);
        INSERT @Tables VALUES
            (N'departments',10),(N'categories',9),(N'employees',30000),
            (N'vendors',2000),(N'dates',1186),(N'budgets',360),
            (N'claims',500000),(N'reimbursements',467093),(N'anomaly_labels',2500);

        DECLARE @Allowed TABLE (load_order int PRIMARY KEY, target_table sysname, file_name sysname);
        INSERT @Allowed VALUES
            (1,N'departments',N'departments.csv'),
            (2,N'categories',N'categories.csv'),
            (3,N'employees',N'employees.csv'),
            (4,N'vendors',N'vendors.csv'),
            (5,N'dates',N'dates.csv'),
            (6,N'budgets',N'budgets.csv'),
            (7,N'claims',N'claims_001.csv'),(8,N'claims',N'claims_002.csv'),
            (9,N'claims',N'claims_003.csv'),(10,N'claims',N'claims_004.csv'),
            (11,N'claims',N'claims_005.csv'),
            (12,N'reimbursements',N'reimbursements_001.csv'),
            (13,N'reimbursements',N'reimbursements_002.csv'),
            (14,N'reimbursements',N'reimbursements_003.csv'),
            (15,N'reimbursements',N'reimbursements_004.csv'),
            (16,N'reimbursements',N'reimbursements_005.csv'),
            (17,N'anomaly_labels',N'anomaly_labels_001.csv'),
            (18,N'anomaly_labels',N'anomaly_labels_002.csv'),
            (19,N'anomaly_labels',N'anomaly_labels_003.csv'),
            (20,N'anomaly_labels',N'anomaly_labels_004.csv'),
            (21,N'anomaly_labels',N'anomaly_labels_005.csv');

        DECLARE @Files TABLE (
            load_order int PRIMARY KEY, target_table sysname NOT NULL,
            file_name sysname NOT NULL UNIQUE, expected_rows bigint NOT NULL,
            row_terminator varchar(8) NOT NULL, sha256 char(64) NOT NULL,
            headers nvarchar(max) NOT NULL
        );
        INSERT @Files
        SELECT load_order,target_table,file_name,expected_rows,row_terminator,sha256,headers
        FROM OPENJSON(@FilesJson) WITH (
            load_order int, target_table sysname, file_name sysname,
            expected_rows bigint, row_terminator varchar(8), sha256 char(64),
            headers nvarchar(max) AS JSON
        );
        IF (SELECT COUNT(*) FROM @Files) <> 21
            THROW 51003, 'Inventory must contain exactly 21 files.', 1;
        IF EXISTS (
            SELECT 1 FROM @Files f LEFT JOIN @Allowed a ON f.load_order=a.load_order
            WHERE a.load_order IS NULL OR f.target_table<>a.target_table OR f.file_name<>a.file_name
               OR f.expected_rows<=0 OR f.expected_rows>100000
               OR f.row_terminator NOT IN ('0x0d0a','0x0a')
               OR LEN(f.sha256)<>64 OR f.sha256 LIKE '%[^0-9a-f]%'
               OR (f.target_table=N'claims' AND f.expected_rows<>100000)
               OR (f.target_table=N'anomaly_labels' AND f.expected_rows<>500)
        )
            THROW 51004, 'Invalid file inventory or order.', 1;
        IF EXISTS (
            SELECT 1 FROM @Tables t
            LEFT JOIN (SELECT target_table,SUM(expected_rows) n FROM @Files GROUP BY target_table) f
              ON t.target_table=f.target_table
            WHERE f.n IS NULL OR f.n<>t.expected_rows
        )
            THROW 51005, 'Inventory totals do not match the finalized V2 dataset.', 1;

        DECLARE @LockResult int;
        BEGIN TRANSACTION;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'ExpenseAnalyticsDB.BronzeLoad',
            @LockMode='Exclusive', @LockOwner='Transaction', @LockTimeout=0;
        IF @LockResult < 0
            THROW 51006, 'Another Bronze load is running.', 1;

        -- Recheck the header contract against the real tables.
        IF EXISTS (
            SELECT 1 FROM @Files f
            WHERE OBJECT_ID(N'bronze.'+f.target_table,N'U') IS NULL
               OR (SELECT COUNT(*) FROM OPENJSON(f.headers)) <>
                  (SELECT COUNT(*) FROM sys.columns
                   WHERE object_id=OBJECT_ID(N'bronze.'+f.target_table,N'U'))
        )
            THROW 51007, 'Bronze table or column count mismatch.', 1;
        IF EXISTS (
            SELECT 1 FROM @Files f
            CROSS APPLY OPENJSON(f.headers) h
            LEFT JOIN sys.columns c
              ON c.object_id=OBJECT_ID(N'bronze.'+f.target_table,N'U')
             AND c.column_id=TRY_CONVERT(int,h.[key])+1
            WHERE c.column_id IS NULL OR c.name<>h.value OR h.type<>1
               OR c.system_type_id<>231 OR c.max_length<>200 OR c.is_nullable<>1
        )
            THROW 51008, 'Bronze column order, name or datatype mismatch.', 1;

        DECLARE @Table sysname,@Sql nvarchar(max),@HasRows bit;
        DECLARE @Prior TABLE (target_table sysname PRIMARY KEY, loaded bigint NOT NULL);
        INSERT @Prior SELECT target_table,0 FROM @Tables;
        -- Acquire table locks and reject any existing rows. No DELETE or TRUNCATE.
        DECLARE @CheckIndex int=1;
        WHILE @CheckIndex<=21
        BEGIN
            SELECT @Table=target_table FROM @Allowed WHERE load_order=@CheckIndex;
            IF @CheckIndex IN (1,2,3,4,5,6,7,12,17)
            BEGIN
                SET @HasRows=0;
                SET @Sql=N'SELECT @HasRows=CASE WHEN EXISTS(SELECT 1 FROM bronze.'
                    +QUOTENAME(@Table)+N' WITH (TABLOCKX,HOLDLOCK)) THEN 1 ELSE 0 END;';
                EXEC sys.sp_executesql @Sql,N'@HasRows bit OUTPUT',@HasRows OUTPUT;
                IF @HasRows=1
                    THROW 51009, 'Bronze contains data. Accidental reload prevented.', 1;
            END;
            SET @CheckIndex+=1;
        END;

        DECLARE @Order int=1,@File sysname,@Term varchar(8),@Hash char(64),
                @Expected bigint,@Previous bigint,@Current bigint,@Actual bigint,
                @FileStarted datetime2(3),@Path nvarchar(2300);
        WHILE @Order<=21
        BEGIN
            SELECT @Table=target_table,@File=file_name,@Term=row_terminator,
                   @Hash=sha256,@Expected=expected_rows FROM @Files WHERE load_order=@Order;
            SET @LastFile=@File;
            SET @FileStarted=SYSUTCDATETIME();
            SELECT @Previous=loaded FROM @Prior WHERE target_table=@Table;
            SET @Path=@SourceRoot+
                CASE WHEN RIGHT(@SourceRoot,1) IN (N'\',N'/') THEN N'' ELSE N'\' END+@File;
            RAISERROR(N'Loading %d/21: %s',0,1,@Order,@File) WITH NOWAIT;
            -- Identifiers come only from the exact whitelist; quote the path literal.
            SET @Sql=N'BULK INSERT bronze.'+QUOTENAME(@Table)
                +N' FROM N'''+REPLACE(@Path,N'''',N'''''')+N'''
                WITH (FORMAT=''CSV'', FIRSTROW=2, CODEPAGE=''65001'',
                      FIELDTERMINATOR='','', ROWTERMINATOR='''+@Term+N''',
                      TABLOCK, KEEPNULLS, BATCHSIZE=25000, MAXERRORS=0);';
            EXEC sys.sp_executesql @Sql;

            -- Exact cumulative count; delta is the number loaded by this file.
            -- Do not use approximate metadata counts or assume @@ROWCOUNT.
            SET @Sql=N'SELECT @Current=COUNT_BIG(*) FROM bronze.'
                +QUOTENAME(@Table)+N' OPTION (MAXDOP 1);';
            EXEC sys.sp_executesql @Sql,N'@Current bigint OUTPUT',@Current OUTPUT;
            SET @Actual=@Current-@Previous;
            IF @Actual<>@Expected
                THROW 51010, 'File row count mismatch. All inserts will roll back.', 1;
            UPDATE @Prior SET loaded=@Current WHERE target_table=@Table;

            INSERT audit.bronze_load_files
                (run_id,load_order,target_table,file_name,expected_rows,loaded_rows,
                 row_terminator,source_sha256,duration_ms)
            VALUES (@RunId,@Order,@Table,@File,@Expected,@Actual,@Term,@Hash,
                    DATEDIFF_BIG(millisecond,@FileStarted,SYSUTCDATETIME()));
            RAISERROR(N'Validated file %d/21',0,1,@Order) WITH NOWAIT;
            SET @Order+=1;
        END;
        IF EXISTS (SELECT 1 FROM @Tables t JOIN @Prior p ON p.target_table=t.target_table
                   WHERE p.loaded<>t.expected_rows)
            THROW 51011, 'Final table reconciliation failed.', 1;
        UPDATE audit.bronze_load_runs
        SET status='SUCCESS',finished_at_utc=SYSUTCDATETIME(),
            committed_rows=1003158,last_file=@LastFile
        WHERE run_id=@RunId;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        SELECT @Err=ERROR_NUMBER(),@Error=ERROR_MESSAGE();
        IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
        UPDATE audit.bronze_load_runs
        SET status='FAILED',finished_at_utc=SYSUTCDATETIME(),committed_rows=0,
            last_file=@LastFile,error_number=@Err,error_message=@Error
        WHERE run_id=@RunId;
        THROW;
    END CATCH;

    SELECT run_id,status,committed_rows,
           DATEDIFF_BIG(millisecond,started_at_utc,finished_at_utc) AS duration_ms
    FROM audit.bronze_load_runs WHERE run_id=@RunId;
    SELECT load_order,file_name,target_table,expected_rows,loaded_rows,duration_ms
    FROM audit.bronze_load_files WHERE run_id=@RunId ORDER BY load_order;
    PRINT 'BRONZE INGESTION: SUCCESS';
END;
GO
