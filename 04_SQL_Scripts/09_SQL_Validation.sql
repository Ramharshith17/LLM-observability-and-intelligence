/* 
Purpose: Validate import, cleaning, mappings, and Excel sample reconciliation.
*/

USE GenAIOpsPortfolio;
GO

-- Check 1: Import table count matches raw staging table count.
SELECT
	'Import Table' AS Table_Name,
	COUNT(*) AS Row_Count
FROM stg.LLMRequestImport
UNION ALL
SELECT
	'Raw Table' AS Table_Name,
	COUNT(*) AS Row_Count
FROM stg.LLMRequestRaw;
GO

-- Check 2: Raw staging count matches clean table count.
SELECT 
	'Raw Staging' AS Table_Name,
	COUNT(*) AS Row_Count
FROM stg.LLMRequestRaw
UNION ALL
SELECT
	'Clean Table' AS Table_Name,
	COUNT(*) AS Row_Count
FROM clean.LLMRequest;
GO

-- Check 3: Included plus excluded rows equal clean-table rows.
SELECT 
	COUNT(*) AS Clean_Rows,
	SUM(CASE WHEN Include_In_KPI_Calculation = 1 THEN 1 ELSE 0 END) 
	+
	SUM(CASE WHEN Include_In_KPI_Calculation = 0 THEN 1 ELSE 0 END) 
	AS Included_Plus_Excluded_Rows
FROM clean.LLMRequest;

-- Check 4: Record quality flag counts.
SELECT
	SUM(CASE WHEN Is_Token_Mismatch = 1 THEN 1 ELSE 0 END) AS Token_Mismatch_Rows,
	SUM(CASE WHEN Is_Duplicate = 1 THEN 1 ELSE 0 END) AS Duplicate_Rows,
	SUM(CASE WHEN Has_Conversion_Error = 1 THEN 1 ELSE 0 END) AS Conversion_Error_Rows,
	SUM(CASE WHEN Has_Invalid_Numeric_Value = 1 THEN 1 ELSE 0 END) AS Invalid_Numeric_Rows,
	SUM(CASE WHEN Missing_Conversation_Session = 1 THEN 1 ELSE 0 END) AS Missing_Conversation_Session_Rows
FROM clean.LLMRequest;
GO

--Check 5: Recognized included records have pricing and SLA mappings
SELECT 
	COUNT(*) AS Total_Rows,
	SUM(Missing_Pricing_Flag) AS Missing_Pricing_Rows,
    SUM(Missing_SLA_Target) AS Missing_SLA_Rows
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1; 
GO

-- Check 6: Dimension keys cover included fact keys.
SELECT COUNT(l.Model_Key)
FROM rpt.vw_LLMRequestAnalysis AS l
LEFT JOIN rpt.DimModel as d
	ON l.Model_Key = d.Model_Key
WHERE l.Include_In_KPI_Calculation = 1
	AND d.Model_Key IS NULL;

SELECT COUNT(l.Log_Type_Key)
FROM rpt.vw_LLMRequestAnalysis AS l
LEFT JOIN rpt.DimLogType as d
	ON l.Log_Type_Key = d.Log_Type_Key
WHERE l.Include_In_KPI_Calculation = 1
	AND d.Log_Type_Key IS NULL;
GO

--Check 7: Excel sample reconciliation, same first 10,000 rows.
SELECT top 100
    Row_ID,
    CAST([Timestamp] AS DECIMAL(18,6)) AS [Timestamp],
    [Session_ID],
    Elapsed_time,
    Model,
    Request_tokens,
    Response_tokens,
    Total_tokens,
    Log_type
FROM stg.LLMRequestRaw
WHERE CAST([Timestamp] AS DECIMAL(18,6)) BETWEEN 19440110 AND 19492981;
GO

--Clean the first 10,000 rows and calculate summary metrics
WITH First19995 AS
	(
	SELECT
		Row_ID,
		TRY_CONVERT(DECIMAL(18,6), NULLIF(TRIM(Elapsed_time), '')) AS Clean_Elapsed_Time,
		CASE WHEN UPPER(REPLACE(TRIM(Model), CHAR(160), '')) = 'CHATGPT' THEN 'ChatGPT'
			WHEN UPPER(Replace(REPLACE(TRIM(Model), CHAR(160), ''), ' ', '')) = 'GPT-4' THEN 'GPT-4'
			ELSE 'UNKNOWN'
		END AS Clean_Model_Name,
		TRY_CONVERT(INT, NULLIF(TRIM(Request_tokens), '')) AS Clean_Request_Tokens,
		TRY_CONVERT(INT, NULLIF(TRIM(Response_tokens), '')) AS Clean_Response_Tokens,
		CASE WHEN UPPER(REPLACE(TRIM(Log_type), CHAR(160), '')) = 'APILOG' THEN 'API Log'
			WHEN UPPER(Replace(REPLACE(TRIM(Log_type), CHAR(160), ''), ' ', '')) = 'CONVERSATIONLOG' THEN 'Conversation_Log'
			ELSE 'UNKNOWN'
		END AS Clean_Log_Type_Name	
	FROM stg.LLMRequestRaw
	WHERE CAST([Timestamp] AS DECIMAL(18,6)) BETWEEN 19440110 AND 19492981
	)
SELECT 
	COUNT(*) AS Total_Request,
	SUM(Clean_Request_Tokens) AS Total_Request_Tokens,
	SUM(Clean_Response_Tokens) AS Total_Response_Tokens,
	SUM(Clean_Request_Tokens + Clean_Response_Tokens) AS Recalculated_Total_Tokens,
	AVG(Clean_Elapsed_time) AS Average_Elapsed_Seconds
FROM First19995;
GO

--Count requests by cleaned model name
WITH First19995 AS
	(
	SELECT
		CASE WHEN UPPER(REPLACE(TRIM(Model), CHAR(160), '')) = 'CHATGPT' THEN 'ChatGPT'
			WHEN UPPER(Replace(REPLACE(TRIM(Model), CHAR(160), ''), ' ', '')) = 'GPT-4' THEN 'GPT-4'
			ELSE 'UNKNOWN'
		END AS Clean_Model_Name
	FROM stg.LLMRequestRaw
	WHERE CAST([Timestamp] AS DECIMAL(18,6)) BETWEEN 19440110 AND 19492981
	)
SELECT 
	Clean_Model_Name, COUNT(*) AS Request_Count
FROM First19995
GROUP BY Clean_Model_Name
ORDER BY Request_Count DESC;
GO

-- Count requests by cleaned log type
WITH First19995 AS
	(
	SELECT
		CASE WHEN UPPER(Replace(REPLACE(TRIM(Log_type), CHAR(160), ''), ' ', '')) = 'APILOG' THEN 'API Log'
			WHEN UPPER(Replace(REPLACE(TRIM(Log_type), CHAR(160), ''), ' ', '')) = 'CONVERSATIONLOG' THEN 'Conversation_Log'
			ELSE 'UNKNOWN'
		END AS Clean_Log_Type_Name
	FROM stg.LLMRequestRaw
	WHERE CAST([Timestamp] AS DECIMAL(18,6)) BETWEEN 19440110 AND 19492981
	)
SELECT 
	Clean_Log_Type_Name, COUNT(*) AS Request_Count
FROM First19995
GROUP BY Clean_Log_Type_Name
ORDER BY Request_Count DESC;
GO

-- Check 8: SQL metrics for Power BI reconciliation.
SELECT 
	COUNT(*) AS Total_Valid_Request,
	SUM(CAST(Request_Tokens AS BIGINT)) AS Total_Request_Tokens,
	SUM(CAST(Response_Tokens AS BIGINT)) AS Total_Response_Tokens,
	SUM(CAST(Recalculated_Total_Tokens AS BIGINT)) AS Recalculated_Total_Tokens,
	SUM(Assumed_Total_Cost) AS Total_Assumed_Cost,
	SUM(Is_Failure) AS Total_Failed_Request,
	SUM(Is_SLA_Breach) AS Total_SLA_Breached_Requests
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1;
GO

--Calculate Median and P95 elapsed time
WITH Percentile AS
	(
	SELECT
		PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Elapsed_Seconds) OVER() AS Median_Elapsed_Time,
		PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY Elapsed_Seconds) OVER() AS P95_Elapsed_Time
	FROM rpt.vw_LLMRequestAnalysis
	WHERE Include_In_KPI_Calculation = 1
	GROUP BY Elapsed_Seconds
	)
SELECT 
	MAX(Median_Elapsed_Time) AS Median_Elapsed_Time,
	MAX(P95_Elapsed_Time) AS P95_Elapsed_Time
FROM Percentile; 
GO

/* Disclosure: Disclosure: 19,995 records were considered instead of 10,000 due to the absence of a 
primary key for consistent sorting and SQL validation. To ensure the same dataset was compared in 
Excel and SQL, records were matched using the 
minimum and maximum Elapsed Seconds values: 19,440,110 to 19,492,981.*/