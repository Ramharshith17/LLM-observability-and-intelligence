--Business Analyses--

/*Analysis 1: How many valid requests are included?*/
SELECT 
	COUNT_BIG(*) AS Request_Count
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1;
GO

/*Analysis 2: How are requests divided by Model and Log Type*/
SELECT 
	Model_Name, 
	Log_Type_Name, 
	COUNT_BIG(*) AS Request_Count,
	CAST(100.0 * COUNT_BIG(*) / SUM(COUNT_BIG(*)) OVER () AS DECIMAL(10,2)) 
		AS RequestPercent
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1
GROUP BY 
	Model_Name, 
	Log_Type_Name
ORDER BY Request_Count DESC;
GO

/*Analysis 3: How many request, response and total tokens were processed?*/
SELECT
	SUM(CAST(Request_Tokens AS BIGINT)) AS Total_Request_Tokens,
	SUM(CAST(Response_Tokens AS BIGINT)) AS Total_Response_Tokens,
	SUM(CAST(Recalculated_Total_Tokens AS BIGINT)) AS Total_Total_Tokens
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1;
GO

/*Analysis 4: How did request volume change by Trace Week?*/
SELECT Trace_Week_Number,
	COUNT(*) AS Request_Volume
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1
GROUP BY Trace_Week_Number
ORDER BY Trace_Week_Number;
GO

/*Analysis 5: What are the average, median and P95 end-to-end elapsed times?*/
WITH Percentile AS
(
SELECT
	AVG(Elapsed_Seconds) OVER() AS Avg_Elapsed_Time,
	PERCENTILE_CONT(0.5) 
		WITHIN GROUP (ORDER BY Elapsed_Seconds)
		OVER() AS Median_Elapsed_Time,
	PERCENTILE_CONT(0.95) 
		WITHIN GROUP (ORDER BY Elapsed_Seconds)
		OVER() AS P95_Elapsed_Time
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1
)
SELECT
	MAX(Avg_Elapsed_Time) AS Avg_Elapsed_Time,
	MAX(Median_Elapsed_Time) AS Median_Elapsed_Time,
	MAX(P95_Elapsed_Time) AS P95_Elapsed_Time
FROM Percentile;
GO

/* Analysis 6: How is fictional assumed cost distributed by Model? */
SELECT 
	Model_Name, 
	SUM(Assumed_Total_Cost) AS Total_Cost,
	CAST(100 * SUM(Assumed_Total_Cost) / SUM(SUM(Assumed_Total_Cost)) OVER() AS DECIMAL (18,2)) 
	AS Total_Cost_Percentage
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1
GROUP BY Model_Name;
GO

/*Analysis 7: What percentage of requests breached the fictional SLA? */
SELECT 
	Model_Name,
    Log_Type_Name,
	SUM(IS_SLA_Breach) AS Total_SLA_Breach,
	CAST(
		100.0 * SUM(IS_SLA_Breach) / COUNT(*) 
		AS Decimal (10,2)
		)AS Percent_of_SLA_Breach
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1
GROUP BY Model_Name, Log_Type_Name
ORDER BY Percent_of_SLA_Breach DESC;
GO

/*Analysis 8: What percentage of requests met the supported failure definition?
 Failure means zero response tokens. 
 The dataset does not explain why failures occurred.*/
SELECT
	SUM(Is_Failure) AS Failed_Request,
	CAST(
		100.0 * SUM(Is_Failure) / COUNT(*)
		AS DECIMAL (10,2)
		) AS Failure_Percent
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1
GO

/*Analysis 9: Average Tokens Per Request*/
SELECT
	SUM(CAST(Recalculated_Total_Tokens AS BIGINT))/COUNT(*)
FROM rpt.vw_LLMRequestAnalysis
WHERE Include_In_KPI_Calculation = 1
