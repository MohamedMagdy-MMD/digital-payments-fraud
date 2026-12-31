USE MMD_11_Digital_Payments_Fraud_Intelligence;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
DECLARE @run int=(SELECT MAX(RunID) FROM quality.LoadAudit);
IF EXISTS(SELECT COUNT_BIG(*),SUM(TRY_CONVERT(decimal(16,2),TRY_CONVERT(float,amount))),SUM(TRY_CONVERT(int,isFraud)),SUM(TRY_CONVERT(decimal(16,2),TRY_CONVERT(float,amount))*TRY_CONVERT(int,isFraud)) FROM staging.Payments
 EXCEPT SELECT COUNT_BIG(*),SUM(Amount),SUM(IsFraud),SUM(Amount*IsFraud) FROM core.FactTransactions)
 THROW 51003,'Source to warehouse mismatch',1;
IF EXISTS(SELECT SUM(Transactions),SUM(TotalValue),SUM(FraudTransactions),SUM(FraudAmount) FROM analytics.Activity
 EXCEPT SELECT COUNT_BIG(*),SUM(Amount),SUM(IsFraud),SUM(Amount*IsFraud) FROM core.FactTransactions)
 THROW 51004,'Aggregation mismatch',1;
IF EXISTS(SELECT 1 FROM core.FactTransactions f LEFT JOIN core.DimTime d ON d.StepID=f.StepID
 LEFT JOIN core.DimTransactionType t ON t.TypeID=f.TypeID LEFT JOIN core.DimAmountBand b ON b.BandID=f.BandID
 LEFT JOIN core.DimRiskBand r ON r.RiskID=f.RiskID WHERE d.StepID IS NULL OR t.TypeID IS NULL OR b.BandID IS NULL OR r.RiskID IS NULL)
 THROW 51005,'Orphaned fact key',1;
IF OBJECT_ID('quality.Checks') IS NULL CREATE TABLE quality.Checks(RunID int, CheckName varchar(60), Findings bigint, PRIMARY KEY(RunID,CheckName));
BEGIN TRAN;
DELETE FROM quality.Checks WHERE RunID=@run;
INSERT quality.Checks
 SELECT @run,CheckName,Findings FROM (
 SELECT SUM(IIF(Amount=0,1,0)) ZeroAmounts,SUM(IIF(Amount<0,1,0)) NegativeAmounts,
 SUM(IIF(Amount=0 AND IsFraud=1,1,0)) ZeroFraud,SUM(IIF(IsFraud=1 AND TypeID NOT IN(2,5),1,0)) FraudOutsideScope,
 SUM(IIF(SenderID=ReceiverID,1,0)) SameAccount,SUM(IIF(IsFraud=0 AND IsFlagged=1,1,0)) FalseAlerts,
 MAX(StepID)-MIN(StepID)+1-COUNT(DISTINCT StepID) MissingSteps FROM core.FactTransactions) d
 UNPIVOT(Findings FOR CheckName IN(ZeroAmounts,NegativeAmounts,ZeroFraud,FraudOutsideScope,SameAccount,FalseAlerts,MissingSteps)) u;
INSERT quality.Checks SELECT @run,'Rejected',COUNT_BIG(*) FROM quality.Rejected WHERE RunID=@run;
INSERT quality.Checks SELECT @run,'Extra matching events',COALESCE(SUM(n-1),0) FROM (
 SELECT COUNT_BIG(*) n FROM core.FactTransactions
 GROUP BY StepID,TypeID,Amount,SenderID,OriginBefore,OriginAfter,ReceiverID,DestinationBefore,DestinationAfter,IsFraud,IsFlagged
 HAVING COUNT_BIG(*)>1) d OPTION(MAXDOP 3);
COMMIT;
SELECT * FROM quality.Checks WHERE RunID=@run;
SELECT * FROM quality.BalanceProfile ORDER BY TypeID;
SELECT * FROM analytics.Scenario(200000);
GO
