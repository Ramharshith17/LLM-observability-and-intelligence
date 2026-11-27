/* ToDos:
Create table LLMRequestImport & LLMRequestRaw in stg schema.
LLMRequestImport table has all the column same as the CSV file.
LLMRequestRaw table will have additional column such as RowID to uniquely identify the row, 
	SourceFileName to identify the source of the data and LoadDateTime to store the loading time of the record.
*/
Use GenAIOpsPortfolio;
Go


IF OBJECT_ID(N'stg.LLMRequestImport', N'U') Is Null
BEGIN 
	CREATE TABLE stg.LLMRequestImport 
	(
	[Timestamp] Nvarchar (50) Null,
	[Session_ID] Nvarchar (100) Null,
	Elapsed_time Nvarchar (50) Null,
	Model Nvarchar (50) Null,
	Request_tokens Nvarchar (50) Null,
	Response_tokens Nvarchar (50) Null,
	Total_tokens Nvarchar (50) Null,
	Log_type Nvarchar (50) Null
	)
END;
Go


IF OBJECT_ID(N'stg.LLMRequestRaw', N'U') Is Null
BEGIN
	CREATE TABLE stg.LLMRequestRaw 
	(
	Row_ID Int IDENTITY (1,1) Not Null Constraint PK_LLMRequestRaw Primary Key,
	[Timestamp] Nvarchar (50) Null,
	[Session_ID] Nvarchar (50) Null,
	Elapsed_time Nvarchar (50) Null,
	Model Nvarchar (50) Null,
	Request_tokens Nvarchar (50) Null,
	Response_tokens Nvarchar (50) Null,
	Total_tokens Nvarchar (50) Null,
	Log_type Nvarchar (50) Null,
	Source_file_name Nvarchar (100) Not Null,
	Load_date_time DateTime Not Null
	)
END;
Go


Select t.name As Table_Name, s.name As [Schema_Name]
From sys.tables AS t
Inner Join sys.schemas As s
On t.schema_id = s.schema_id
Where s.name = 'stg';
Go

/*
Import data from csv file into LLMRequestImport.
Copy data of LLMRequestImport table into stg.LLMRequestRaw 
Add Source_file_name of the csv file and GETUTCDATE for the Load_date_time.
*/

INSERT INTO stg.LLMRequestRaw 
	(
	[Timestamp], [Session_ID], Elapsed_time, Model, Request_tokens, Response_tokens, 
	Total_tokens, Log_type, Source_file_name, Load_date_time
	)
SELECT [Timestamp], [Session_ID], Elapsed_time, Model, Request_tokens, Response_tokens, 
	Total_tokens, Log_type, '01_Raw_Data\BurstGPT_3.csv' AS Source_file_name, GETUTCDATE() Load_date_time
	FROM stg.LLMRequestImport 
	;
	GO

SELECT 'Import table' AS TableName, COUNT_BIG(*) AS [RowCount]
	FROM stg.LLMRequestImport
UNION ALL
SELECT 'Raw staging table' AS TableName, COUNT_BIG(*) AS [RowCount]
	FROM stg.LLMRequestRaw;
GO

