USE MMD_11_Digital_Payments_Fraud_Intelligence;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
CREATE OR ALTER VIEW staging.Parsed AS
SELECT p.*,CASE
 WHEN NULLIF(LTRIM(RTRIM([type])),'') IS NULL OR StepID IS NULL OR AmountDue IS NULL OR OrigBefore IS NULL OR OrigAfter IS NULL OR DestBefore IS NULL OR DestAfter IS NULL OR Fraud IS NULL OR Flag IS NULL OR Sender IS NULL OR Receiver IS NULL THEN 'Missing or malformed field'
 WHEN StepID NOT BETWEEN 1 AND 744 THEN 'Invalid simulation step'
 WHEN TypeID IS NULL THEN 'Invalid transaction type'
 WHEN AmountDue<0 THEN 'Negative amount'
 WHEN Fraud NOT IN (0,1) OR Flag NOT IN (0,1) THEN 'Non-binary flag'
 WHEN LEFT(nameOrig,1)<>'C' OR LEFT(nameDest,1) NOT IN ('C','M') OR Sender<=0 OR Receiver<=0 THEN 'Invalid account'
 END AS RejectReason
FROM staging.Payments s CROSS APPLY (VALUES(
 TRY_CONVERT(int,NULLIF(step,'')),
 CASE [type] WHEN 'CASH_IN' THEN 1 WHEN 'CASH_OUT' THEN 2 WHEN 'DEBIT' THEN 3 WHEN 'PAYMENT' THEN 4 WHEN 'TRANSFER' THEN 5 END,
 TRY_CONVERT(decimal(16,2),TRY_CONVERT(float,NULLIF(amount,''))), TRY_CONVERT(int,SUBSTRING(nameOrig,2,40)), TRY_CONVERT(int,SUBSTRING(nameDest,2,40)),
 IIF(LEFT(nameDest,1)='M',-1,1), TRY_CONVERT(decimal(16,2),TRY_CONVERT(float,NULLIF(oldbalanceOrg,''))),TRY_CONVERT(decimal(16,2),TRY_CONVERT(float,NULLIF(newbalanceOrig,''))),
 TRY_CONVERT(decimal(16,2),TRY_CONVERT(float,NULLIF(oldbalanceDest,''))),TRY_CONVERT(decimal(16,2),TRY_CONVERT(float,NULLIF(newbalanceDest,''))),
 TRY_CONVERT(int,NULLIF(isFraud,'')),TRY_CONVERT(int,NULLIF(isFlaggedFraud,''))
)) p(StepID,TypeID,AmountDue,Sender,Receiver,ReceiverSign,OrigBefore,OrigAfter,DestBefore,DestAfter,Fraud,Flag);
GO
IF OBJECT_ID('quality.Rejected') IS NULL
 SELECT TOP (0) CAST(0 AS int) AS RunID, * INTO quality.Rejected FROM staging.Parsed;
DECLARE @run int=(SELECT MAX(RunID) FROM quality.LoadAudit);
BEGIN TRAN;
DELETE quality.Rejected WHERE RunID=@run;
INSERT quality.Rejected SELECT @run,* FROM staging.Parsed WHERE RejectReason IS NOT NULL;
COMMIT;
SELECT COUNT_BIG(*) AS Rejected FROM quality.Rejected WHERE RunID=@run;
GO
