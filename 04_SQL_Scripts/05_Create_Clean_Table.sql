/*
Script: 05_Create_Clean_Table.sql
Purpose: Create the cleaned request table.
*/


IF OBJECT_ID(N'clean.LLMRequest', N'U') IS NULL
BEGIN
	CREATE TABLE clean.LLMRequest
	(
	Request_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT pk_LLMRequest PRIMARY KEY,
	Staging_Row_ID INT NOT NULL CONSTRAINT uq_LLMRequest_Staging_Row_ID UNIQUE,
	Relative_Timestamp_Seconds DECIMAL(18,6) NULL,
	Analysis_Date_Time DATETIME NULL,
	Date_Key INT NULL,
	Trace_Day_Number INT NULL,
	Trace_Week_Number TINYINT NULL,
	[Session_ID] NVARCHAR(100) NULL,
	Model_Key INT NOT NULL,
	Log_Type_Key INT NOT NULL,
	Model_Name NVARCHAR(50) NOT NULL,
	Log_Type_Name NVARCHAR(50) NOT NULL,
	Elapsed_Seconds DECIMAL(18,6) NOT NULL,
	Request_Tokens INT NOT NULL,
	Response_Tokens INT NOT NULL,
	Source_Total_Tokens INT NOT NULL,
	Recalculated_Total_Tokens INT NOT NULL,
	Is_Failure BIT NOT NULL,
	Is_Token_Mismatch BIT NOT NULL,
	Is_Duplicate BIT NOT NULL,
	Has_Conversion_Error BIT NOT NULL,
	Has_Invalid_Numeric_Value BIT NOT NULL,
	Missing_Conversation_Session BIT NOT NULL,
	Include_In_KPI_Calculation BIT NOT NULL,
	CONSTRAINT fk_LLMRequest_DimModel FOREIGN KEY(Model_Key) REFERENCES rpt.DimModel(Model_Key),
	CONSTRAINT fk_LLMRequest_DimLogType FOREIGN KEY(Log_Type_Key) REFERENCES rpt.DimLogType(Log_Type_Key)
	)
END;
GO

SELECT * FROM clean.LLMRequest;
GO

/* Display every column in clean.LLMRequest, along with its data type, maximum length, and nullability,*/

SELECT c.name AS Column_Name,
		TYPE_NAME(c.user_type_id) AS Data_Type,
		c.is_nullable AS Is_Nullable,
		c.max_length AS Max_Length
FROM sys.columns AS c
WHERE c.object_id = OBJECT_ID(N'clean.LLMRequest')
ORDER BY c.column_id;
GO
