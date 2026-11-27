/*Create one Power BI-ready view that joins clean records to pricing 
	and SLA assumptions.
*/
SELECT * FROM clean.ModelPricingAssumption;

SELECT * FROM clean.SLATargetAssumption;

CREATE OR ALTER VIEW rpt.vw_LLMRequestAnalysis
AS
SELECT 
	r.Request_ID,
	r.Staging_Row_ID,
	r.Relative_Timestamp_Seconds,
	r.Analysis_Date_Time,
	r.Date_Key,
	r.Trace_Day_Number,
	r.Trace_Week_Number,
	r.[Session_ID],
	r.Model_Key,
	r.Log_Type_Key,
	r.Model_Name,
	r.Log_Type_Name,
	r.Elapsed_Seconds,
	r.Request_Tokens,
	r.Response_Tokens,
	r.Source_Total_Tokens,
	r.Recalculated_Total_Tokens,
	CONVERT(INT, r.Is_Failure) AS Is_Failure,
	CONVERT(INT, r.Is_Token_Mismatch) AS Is_Token_Mismatch,
	CONVERT(INT, r.Is_Duplicate) AS Is_Duplicate,
	CONVERT(INT, r.Has_Conversion_Error) AS Has_Conversion_Error,
	CONVERT(INT, r.Has_Invalid_Numeric_Value) AS Has_Invalid_Numeric_Value,
	CONVERT(INT, r.Missing_Conversation_Session) AS Missing_Conversation_Session,
	CONVERT(INT, r.Include_In_KPI_Calculation) AS Include_In_KPI_Calculation,
	p.Input_Cost_Per_Million_Tokens,
	p.Output_Cost_Per_Million_Tokens,
	p.Currency_Code,
	CASE WHEN r.Include_In_KPI_Calculation = 1 AND p.Model_Name IS NOT NULL 
	THEN 
		(
		CONVERT(DECIMAL(18,2),(r.Request_Tokens/1000000.0) * 
		(p.Input_Cost_Per_Million_Tokens)) 
		+
		CONVERT(DECIMAL(18,2),(r.Response_Tokens/1000000.0) * 
		(p.Output_Cost_Per_Million_Tokens))  
		)
	ELSE NULL
	END AS Assumed_Total_Cost,
	CASE WHEN 
		r.Include_In_KPI_Calculation = 1
		AND r.Model_Name <> 'Unknown'
		AND p.Model_Name IS NULL
	THEN 1 ELSE 0
	END AS Missing_Pricing_Flag,
	s.Maximum_Elapsed_Seconds,
	CASE WHEN 
		r.Include_In_KPI_Calculation = 1
		AND r.Model_Name <> 'Unknown'
		AND r.Log_Type_Name <> 'Unknown'
		AND s.Model_Name IS NULL
		AND s.Log_Type_Name IS NULL
	THEN 1 ELSE 0
	END AS Missing_SLA_Target,
	CASE WHEN 
		r.Include_In_KPI_Calculation = 1
        AND s.Maximum_Elapsed_Seconds IS NOT NULL
		AND r.Elapsed_Seconds > s.Maximum_Elapsed_Seconds
		THEN 1 ELSE 0
	END AS IS_SLA_Breach
FROM clean.LLMRequest AS r
LEFT JOIN clean.ModelPricingAssumption AS p
ON r.Model_Name = p.Model_Name
LEFT JOIN clean.SLATargetAssumption AS s
ON s.Model_Name = r.Model_Name
AND s.Log_Type_Name = r.Log_Type_Name;
GO

SELECT TOP (100)
    Request_ID,
    Model_Name,
    Log_Type_Name,
    Request_Tokens,
    Response_Tokens,
    Recalculated_Total_Tokens,
    Assumed_Total_Cost,
    Maximum_Elapsed_Seconds,
    Is_SLA_Breach
FROM rpt.vw_LLMRequestAnalysis
ORDER BY Request_ID;
GO

