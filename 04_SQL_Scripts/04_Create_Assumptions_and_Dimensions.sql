

USE GenAIOpsPortfolio

/* Create rpt.DimModel: Create a model dimension table when it does not already 
exist to store standardised AI model reference data. */

IF OBJECT_ID(N'rpt.DimModel', N'U') IS NULL
BEGIN 
	CREATE TABLE rpt.DimModel
	(
		Model_Key INT Not Null CONSTRAINT Pk_DimModel PRIMARY KEY,
		Model_Name NVARCHAR(50) NOT NUll CONSTRAINT Uq_DimModel_ModelName UNIQUE,
		Model_Display_Name NVARCHAR(50) NOT NULL
	)
END;
GO


/* Insert or update the predefined model records so the model dimension remains complete 
	and consistent.
*/
MERGE rpt.DimModel AS [Target]
USING (SELECT 0 AS Model_Key, N'Unknown' AS Model_Name, N'Unknown' As Model_Display_Name
		UNION ALL
		SELECT 1 AS Model_Key, N'ChatGPT' AS Model_Name, N'ChatGPT' As Model_Display_Name
		UNION ALL
		SELECT 2 AS Model_Key, N'GPT-4' AS Model_Name, N'GPT-4' As Model_Display_Name)
	AS [Source]
ON [Target].Model_Key = [Source].Model_Key
WHEN MATCHED THEN
	UPDATE SET [Target].Model_Name = [Source].Model_Name, 
		[Target].Model_Display_Name = [Source].Model_Display_Name
WHEN NOT MATCHED THEN
	INSERT (Model_Key, Model_Name, Model_Display_Name)
				VALUES([SOURCE].Model_Key, [SOURCE].Model_Name, [SOURCE].Model_Display_Name);
GO

SELECT * FROM rpt.DimModel;
GO


/*Create a log-type dimension table when it does not already exist to store standardised 
  log classifications. */

  IF OBJECT_ID(N'rpt.DimLogType', N'U') IS NULL
  BEGIN
	CREATE TABLE rpt.DimLogType
		(
		Log_Type_Key INT CONSTRAINT pK_DimLogType PRIMARY KEY,
		Log_Type_Name	NVARCHAR(50) CONSTRAINT uq_DimLogType UNIQUE NOT NULL,
		Log_Type_Display_Name NVARCHAR(50) NOT NULL
		)
  END;

 /* Insert or update the predefined log-type records so the log-type dimension remains 
	complete and consistent. */

MERGE rpt.DimLogType AS [Target]
USING 
	(SELECT 0 AS Log_Type_Key, 'Unknown' AS Log_Type_Name, 'Unknown' AS Log_Type_Display_Name
	UNION ALL
	SELECT 1 AS Log_Type_Key, 'Conversation Log' AS Log_Type_Name, 'Conversation Log' AS Log_Type_Display_Name
	UNION ALL
	SELECT 2 AS Log_Type_Key, 'API Log' AS Log_Type_Name, 'API Log' AS Log_Type_Display_Name)
AS [Source]
ON [Target].Log_Type_Key = [Source].Log_Type_Key
WHEN MATCHED THEN
	UPDATE SET
		[Target].Log_Type_Name = [Source].Log_Type_Name,
		[Target].Log_Type_Display_Name = [Source].Log_Type_Display_Name
WHEN NOT MATCHED THEN
	INSERT (Log_Type_Key, Log_Type_Name, Log_Type_Display_Name)
	VALUES([Source].Log_Type_Key, [Source].Log_Type_Name, [Source].Log_Type_Display_Name);
GO

SELECT * FROM rpt.DimLogType;
GO

/*Create an assumption table to store fictional input and output token pricing for each AI model.
*/ 

IF OBJECT_ID(N'clean.ModelPricingAssumption', N'U') IS NULL
BEGIN
	CREATE TABLE clean.ModelPricingAssumption 
	(
	Model_Name NVARCHAR(50) CONSTRAINT pk_ModelPricingAssumption PRIMARY KEY,
	Input_Cost_Per_Million_Tokens DECIMAL(10,2) NOT NULL,
	Output_Cost_Per_Million_Tokens DECIMAL(10,2) NOT NULL,
	Currency_Code NVARCHAR(50) NOT NULL,
	)
END;
GO

/* Insert or update fictional model-pricing assumptions and their related disclosure information.*/

MERGE clean.ModelPricingAssumption AS [Target]
USING (SELECT 'ChatGPT' AS Model_Name, 500 AS Input_Cost_Per_Million_Tokens, 700 
		AS Output_Cost_Per_Million_Tokens, 'USD' AS Currency_Code
		UNION ALL
		SELECT 'GPT-4' AS Model_Name, 600 AS Input_Cost_Per_Million_Tokens, 800 
		AS Output_Cost_Per_Million_Tokens, 'USD' AS Currency_Code)
AS [Source]
ON [Target].Model_Name = [Source].Model_Name
WHEN MATCHED THEN
		UPDATE SET 
		[Target].Input_Cost_Per_Million_Tokens = [Source].Input_Cost_Per_Million_Tokens,
		[Target].Output_Cost_Per_Million_Tokens = [Source].Output_Cost_Per_Million_Tokens,
		[Target].Currency_Code = [Source].Currency_Code
WHEN NOT MATCHED THEN
		INSERT (Model_Name, Input_Cost_Per_Million_Tokens, Output_Cost_Per_Million_Tokens, 
				Currency_Code)
		VALUES	([Source].Model_Name, [Source].Input_Cost_Per_Million_Tokens, 
				[Source].Output_Cost_Per_Million_Tokens, [Source].Currency_Code);
GO

SELECT * FROM clean.ModelPricingAssumption;
GO

/*Create an assumption table to store fictional maximum 
	response-time targets by model and log type.*/
	select * from clean.SLATargetAssumption

IF OBJECT_ID(N'clean.SLATargetAssumption', N'U') IS NULL
BEGIN
	CREATE TABLE clean.SLATargetAssumption
		(Model_Name NVARCHAR(50) NOT NULL,
		Log_Type_Name NVARCHAR(50) NOT NULL,
		Maximum_Elapsed_Seconds INT NOT NULL
		CONSTRAINT pk_SLATargetAssumption PRIMARY KEY (Model_Name, Log_Type_Name))
END;

GO
/* Insert or update fictional SLA targets for every supported model and log-type combination.
*/
MERGE INTO clean.SLATargetAssumption AS [Target]
USING (SELECT 'ChatGPT' AS Model_Name, 'Conversation log' AS Log_Type_Name, 15 AS Maximum_Elapsed_Seconds
		UNION ALL
		SELECT 'ChatGPT' AS Model_Name, 'API log' AS Log_Type_Name, 60 AS Maximum_Elapsed_Seconds
		UNION ALL
		SELECT 'GPT-4' AS Model_Name, 'Conversation log' AS Log_Type_Name, 30 AS Maximum_Elapsed_Seconds
		UNION ALL
		SELECT 'GPT-4' AS Model_Name, 'API log' AS Log_Type_Name, 90 AS Maximum_Elapsed_Seconds)
AS [Source]
ON [Target].Model_Name = [Source].Model_Name
	AND [Target].Log_Type_Name = [Source].Log_Type_Name
WHEN MATCHED THEN 
		UPDATE SET [Target].Maximum_Elapsed_Seconds = [Source].Maximum_Elapsed_Seconds
WHEN NOT MATCHED THEN
	INSERT(Model_Name, Log_Type_Name, Maximum_Elapsed_Seconds)
	Values([Source].Model_Name, [Source].Log_Type_Name, [Source].Maximum_Elapsed_Seconds);
GO

SELECT * FROM clean.SLATargetAssumption;
GO

SELECT TOP 10 *
FROM rpt.vw_LLMRequestAnalysis;