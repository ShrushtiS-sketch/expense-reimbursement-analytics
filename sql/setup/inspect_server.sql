-- Read-only inspection. Run before changing any server settings.
USE master;
GO
SELECT
    @@SERVERNAME AS server_name,
    SERVERPROPERTY('MachineName') AS machine_name,
    SERVERPROPERTY('InstanceName') AS instance_name,
    SERVERPROPERTY('Edition') AS edition,
    SERVERPROPERTY('ProductVersion') AS product_version,
    SERVERPROPERTY('ProductMajorVersion') AS major_version,
    DB_ID(N'ExpenseAnalyticsDB') AS existing_database_id;

SELECT name, value AS configured_value, value_in_use AS running_value
FROM sys.configurations
WHERE name IN (
    N'min server memory (MB)', N'max server memory (MB)',
    N'max degree of parallelism', N'min memory per query (KB)'
)
ORDER BY name;

SELECT name, state_desc, recovery_model_desc
FROM sys.databases
WHERE name = N'ExpenseAnalyticsDB';

-- Earlier project attempts may have left a database on the server.
-- Report any existing tables and approximate row counts, without reading data.
IF DB_ID(N'ExpenseAnalyticsDB') IS NOT NULL
   AND HAS_DBACCESS(N'ExpenseAnalyticsDB') = 1
BEGIN
    EXEC(N'
        USE ExpenseAnalyticsDB;
        SELECT s.name AS schema_name, t.name AS table_name,
               SUM(p.rows) AS approximate_rows
        FROM sys.tables AS t
        JOIN sys.schemas AS s ON s.schema_id = t.schema_id
        LEFT JOIN sys.partitions AS p
            ON p.object_id = t.object_id AND p.index_id IN (0, 1)
        WHERE s.name IN (N''bronze'', N''silver'', N''gold'', N''audit'')
        GROUP BY s.name, t.name
        ORDER BY s.name, t.name;
    ');
END;
