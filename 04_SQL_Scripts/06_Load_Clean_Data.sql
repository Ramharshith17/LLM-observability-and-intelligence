USE GenAIOpsPortfolio;
GO

/* Delete the existing clean rows (if any) and rebuild the clean table from staging. */
DELETE FROM clean.LLMRequest;

/* Resets the identity so the next inserted record starts from 1 again. */
DBCC CHECKIDENT ('clean.LLMRequest', RESEED, 0);

/* The data uses a relative timestamp, so defining an artificial or synthetic starting time.*/
Declare @Synthetic_Base_Date_Time DATETIME2(0) = '2025-01-01 00:00:00';

/*Load the clean table from raw staging with conversions and flags. */
WITH RawPrepared AS 
(
SELECT 
	r.Row_ID,
	r.[Timestamp],
	r.[Session_ID],
	r.Elapsed_Time,
	r.Model,
	r.Request_tokens,
	r.Response_tokens,
	r.Total_tokens,
	r.Log_type,
	NULLIF(TRIM(r.[SESSION_ID]), '') AS Clean_Session_ID,
	TRY_CAST (r.[TIMESTAMP] AS DECIMAL(18,6)) AS Relative_Timestamp_Seconds,
	TRY_CAST(r.Elapsed_Time AS DECIMAL (18,6)) AS Elapsed_Seconds,
	TRY_CAST(r.Request_Tokens AS INT) AS Cleaned_Request_Tokens,
	TRY_CAST(r.Response_Tokens AS INT) AS Cleaned_Response_Tokens,
	TRY_CAST(r.Total_Tokens AS INT) AS Source_Total_Tokens,
	CASE 
		WHEN UPPER(REPLACE(REPLACE(r.Model, CHAR(160), ''), ' ', '')) = N'CHATGPT' THEN N'CHATGPT'
		WHEN UPPER(REPLACE(REPLACE(r.Model, CHAR(160), ''), ' ', '')) = N'GPT-4' THEN N'GPT-4'
		ELSE N'Unknown'
	END AS Clean_Model_Name,
	CASE 
		WHEN UPPER(REPLACE(REPLACE(r.Log_type, CHAR(160), ''), ' ', '')) = N'CONVERSATIONLOG' THEN N'Conversation Log'
		WHEN UPPER(REPLACE(REPLACE(r.Log_type, CHAR(160), ''), ' ', '')) = N'APILOG' THEN N'API Log'
		ELSE N'Unknown'
	END AS Clean_Log_Type_Name,
	ROW_NUMBER() OVER
        (
            PARTITION BY
                r.[Timestamp],
				r.[Session_ID],
				r.Elapsed_Time,
				r.Model,
				r.Request_tokens,
				r.Response_tokens,
				r.Total_tokens,
				r.Log_type
            ORDER BY r.Row_ID
        ) AS Duplicate_Sequence
FROM stg.LLMRequestRaw AS r
),
Flagged AS
(
SELECT 
	p.*,
	CASE WHEN p.Cleaned_Request_Tokens IS NULL OR p.Cleaned_Response_Tokens IS NULL THEN NULL
		ELSE p.Cleaned_Request_Tokens + p.Cleaned_Response_Tokens
	END AS Recalculated_Total_Tokens,
	CASE WHEN p.Relative_Timestamp_Seconds IS NULL 
		OR p.Elapsed_Seconds IS NULL
		OR p.Cleaned_Request_Tokens IS NULL
		OR p.Cleaned_Response_Tokens IS NULL
		OR p.Source_Total_Tokens IS NULL
		THEN 1 ELSE 0
	END AS Has_Conversion_Error,
	CASE WHEN p.Elapsed_Seconds < 0 
		OR p.Cleaned_Request_Tokens  < 0
		OR p.Cleaned_Response_Tokens < 0
		OR p.Source_Total_Tokens < 0
		THEN 1 ELSE 0
	END AS Has_Invalid_Numeric_Value,
	CASE WHEN p.Cleaned_Response_Tokens = 0
		THEN 1 ELSE 0
	END AS Is_Failure,
	CASE WHEN p.Cleaned_Request_Tokens IS NULL 
		AND p.Cleaned_Response_Tokens IS NULL
		AND p.Source_Total_Tokens IS NULL
		AND p.Cleaned_Request_Tokens + p.Cleaned_Response_Tokens <> p.Source_Total_Tokens
		THEN 1 ElSE 0
	END AS Is_Token_Mismatch,
	CASE WHEN p.Duplicate_Sequence = 1 THEN 0 ELSE 1
	END AS Is_Duplicate,
	CASE WHEN Clean_Log_Type_Name = 'Conversation Log' AND Clean_Session_ID IS NULL
		THEN 1 ELSE 0
	END AS Missing_Conversation_Session
FROM RawPrepared AS p
),
ReadyToLoad AS 
(
	SELECT
	f.*,
	COALESCE(dm.Model_Key, 0) AS Model_Key,
	COALESCE(lt.Log_Type_Key, 0) AS Log_Type_Key,
	CASE WHEN f.Has_Conversion_Error = 0
		AND f.Has_Invalid_Numeric_Value = 0
		AND f.Is_Duplicate = 0
		AND f.Clean_Model_Name <> 'Unknown'
		And f.Clean_Log_Type_Name <> 'Unknown'
		THEN 1
		ELSE 0
	END AS Include_In_KPI_FLAG
	FROM Flagged AS f
	LEFT JOIN rpt.DimModel AS dm
		ON f.Clean_Model_Name = dm.Model_Name
	LEFT JOIN rpt.DimLogType AS lt
		ON f.Clean_Log_Type_Name = lt.Log_Type_Name
)	
INSERT INTO clean.LLMRequest
	(Staging_Row_ID,
	Relative_Timestamp_Seconds,
	Analysis_Date_Time,
	Date_Key,
	Trace_Day_Number,
	Trace_Week_Number,
	[Session_ID],
	Model_Key,
	Log_Type_Key,
	Model_Name,
	Log_Type_Name,
	Elapsed_Seconds,
	Request_Tokens,
	Response_Tokens,
	Source_Total_Tokens,
	Recalculated_Total_Tokens,
	Is_Failure,
	Is_Token_Mismatch,
	Is_Duplicate,
	Has_Conversion_Error,
	Has_Invalid_Numeric_Value,
	Missing_Conversation_Session,
	Include_In_KPI_Calculation)
SELECT
	r.Row_ID,
	r.Relative_Timestamp_Seconds,
	DATEADD 
		(
		Second, 
		TRY_CONVERT(INT, FLOOR(r.Relative_Timestamp_Seconds)), 
		@Synthetic_Base_Date_Time
		) 
		AS Analysis_Date_Time,
	CONVERT
		(CHAR(8),
			DATEADD(
			SECOND, 
			TRY_CONVERT(INT, FLOOR(r.Relative_Timestamp_Seconds)), 
			@Synthetic_Base_Date_Time),112)
	AS Date_Key,
	TRY_CONVERT(INT, FLOOR (r.Relative_Timestamp_Seconds/(24*60*60)))
	AS Trace_Day_Number,
	TRY_CONVERT(INT, FLOOR (r.Relative_Timestamp_Seconds/(7*24*60*60)))
	AS Trace_Week_Number,
	r.Clean_Session_ID,
    r.Model_Key,
    r.Log_Type_Key,
    r.Clean_Model_Name,
    r.Clean_Log_Type_Name,
    r.Elapsed_Seconds,
    r.Request_tokens,
    r.Response_tokens,
    r.Source_Total_Tokens,
    r.Recalculated_Total_Tokens,
	r.Is_Failure,
	r.Is_Token_Mismatch,
	r.Is_Duplicate,
	r.Has_Conversion_Error,
	r.Has_Invalid_Numeric_Value,
	r.Missing_Conversation_Session,
	r.Include_In_KPI_Flag
FROM ReadyToLoad AS r
ORDER BY r.Row_ID;

/*Validating the above query*/
SELECT COUNT(*)
FROM clean.LLMRequest
UNION ALL
SELECT COUNT(*)
FROM stg.LLMRequestRaw;

SELECT
    COUNT_BIG(*) AS CleanRows,
    SUM(CASE WHEN Include_In_KPI_Calculation = 1 THEN 1 ELSE 0 END) AS IncludedRows,
    SUM(CASE WHEN Include_In_KPI_Calculation = 0 THEN 1 ELSE 0 END) AS ExcludedRows
FROM clean.LLMRequest; 







	