USE GenAIOpsPortfolio;

--Total number of raw records currently available in the LLM request raw staging table.
SELECT COUNT_BIG(*) AS Total_Records
FROM stg.LLMRequestRaw;
GO

--20 most frequently used LLM models and their corresponding request counts.
SELECT TOP 20 Model,COUNT(Model) AS Total_Records
FROM stg.LLMRequestRaw
GROUP BY Model 
ORDER BY Total_Records desc;
GO

--20 most common log types and their corresponding record counts.
SELECT TOP 20 Log_Type, COUNT(Log_Type) AS Total_Records
FROM stg.LLMRequestRaw
GROUP BY Log_Type
ORDER BY Total_Records desc;
GO

/*Detect missing, invalid, or negative timestamp, elapsed-time, and token values 
	that may prevent successful data conversion and loading.
*/

WITH Converted AS
(
SELECT Row_ID,
	TRY_CAST(NULLIF(TRIM([Timestamp]),'') AS DECIMAL(18,6)) AS [Timestamp],
	TRY_CAST(NULLIF(TRIM(Elapsed_Time), '') AS DECIMAL(18,6)) AS Elapsed_Time,
	TRY_CAST(NULLIF(TRIM(Request_tokens), '') AS INT) AS Request_tokens,
	TRY_CAST(NULLIF(TRIM(Response_tokens), '') AS INT) AS Response_tokens,
	TRY_CAST(NULLIF(TRIM(Total_tokens), '') AS INT) AS Total_tokens
FROM stg.LLMRequestRaw
)
	
SELECT COUNT(Row_ID) AS Rows_Checked, 
	SUM(CASE WHEN [Timestamp] IS NULL THEN 1 ELSE 0 END) AS Timestamp_Conversion_Problem,
	SUM(CASE WHEN Elapsed_Time IS NULL THEN 1 ELSE 0 END) AS Elapsed_Time_Conversion_Problem,
	SUM(CASE WHEN Request_tokens IS NULL THEN 1 ELSE 0 END) AS Request_tokens_Conversion_Problem,
	SUM(CASE WHEN Response_tokens IS NULL THEN 1 ELSE 0 END) AS Response_tokens_Conversion_Problem,
	SUM(CASE WHEN Total_tokens IS NULL THEN 1 ELSE 0 END) AS Total_tokens_Conversion_Problem,
	SUM(CASE WHEN Elapsed_time < 0 THEN 1 ELSE 0 END) AS Negative_Elapsed_Time_Rows,
	SUM(CASE WHEN Request_tokens < 0 THEN 1 ELSE 0 END) AS Negative_Request_tokens_Rows,
	SUM(CASE WHEN Response_tokens < 0 THEN 1 ELSE 0 END) AS Negative_Response_tokens_Rows,
	SUM(CASE WHEN Total_tokens < 0 THEN 1 ELSE 0 END) AS Negative_Total_tokens_Rows
FROM Converted;

/*Identify records where the reported total token count does not equal the 
sum of request and response tokens.*/

SELECT COUNT_BIG(1) AS Total_Mismatched_Tokens
FROM stg.LLMRequestRaw
WHERE ISNUll(TRY_CAST(NULLIF(TRIM(Request_tokens), '') AS INT), 0)
	+ ISNUll(TRY_CAST(NULLIF(TRIM(Response_tokens), '') AS INT), 0)
	<> ISNUll(TRY_CAST(NULLIF(TRIM(Total_tokens), '') AS INT), 0);

/* 
Determine the number of duplicate staging records based on matching request attributes while 
retaining the first occurrence.
*/

--No. of distinct values are duplicated
SELECT COUNT(*) AS Duplicate_Value_Count
FROM
(SELECT [Timestamp], [Session_ID], Elapsed_time, Model, Request_tokens, Response_tokens, Total_tokens, Log_type
FROM stg.LLMRequestRaw
Group by [Timestamp], [Session_ID], Elapsed_time, Model, Request_tokens, Response_tokens, Total_tokens, Log_type
Having COUNT(*) > 1) AS DuplicateGroups;
GO

--duplicate rows beyond the first occurrence
SELECT SUM(Duplicate_Rows - 1) AS Extra_Duplicate_Rows
FROM
(
SELECT 
	[Timestamp], [Session_ID], Elapsed_time, Model, Request_tokens, Response_tokens, 
	Total_tokens, Log_type, COUNT(*) AS Duplicate_Rows
FROM stg.LLMRequestRaw
Group by [Timestamp], [Session_ID], Elapsed_time, Model, Request_tokens, Response_tokens, Total_tokens, Log_type
Having COUNT(*) > 1) AS DuplicateGroups;
GO




