/*
Script: 01_Create_Database.sql
Purpose: Create the portfolio database and organizing schemas.
*/

IF DB_ID(N'GenAIOpsPortfolio') IS NULL
BEGIN
    CREATE DATABASE GenAIOpsPortfolio;
END;
GO

USE GenAIOpsPortfolio;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'stg')
BEGIN
    EXEC(N'CREATE SCHEMA stg');
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'clean')
BEGIN
    EXEC(N'CREATE SCHEMA clean');
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'rpt')
BEGIN
    EXEC(N'CREATE SCHEMA rpt');
END;
GO

SELECT
    DB_NAME() AS CurrentDatabase,
    NAME AS SchemaName
FROM sys.schemas
WHERE name IN (N'stg', N'clean', N'rpt')
ORDER BY name;
