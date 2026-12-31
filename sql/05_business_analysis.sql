USE MMD_11_Digital_Payments_Fraud_Intelligence;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
CREATE OR ALTER VIEW reporting.FactTransactions AS
SELECT StepID,TypeID,BandID,RiskID,Amount,SenderID,ReceiverID,IsFraud,IsFlagged FROM core.FactTransactions;
GO
CREATE OR ALTER VIEW reporting.DimTime AS SELECT * FROM core.DimTime;
GO
CREATE OR ALTER VIEW reporting.DimTransactionType AS SELECT * FROM core.DimTransactionType;
GO
CREATE OR ALTER VIEW reporting.DimAmountBand AS SELECT * FROM core.DimAmountBand;
GO
CREATE OR ALTER VIEW reporting.DimRiskBand AS SELECT * FROM core.DimRiskBand;
GO
CREATE OR ALTER VIEW reporting.ParamFraudThreshold AS SELECT * FROM core.ParamFraudThreshold;
GO
CREATE OR ALTER VIEW analytics.Activity AS
SELECT t.SimulationDay,t.HourOfDay,x.TransactionType,f.BandID,f.RiskID,COUNT_BIG(*) AS Transactions,SUM(f.Amount) AS TotalValue,
 SUM(f.IsFraud) AS FraudTransactions,SUM(f.Amount*f.IsFraud) AS FraudAmount,SUM(f.IsFlagged) AS Alerts,
 SUM(f.IsFlagged*f.IsFraud) AS TP,SUM(f.Amount*f.IsFraud*(1-f.IsFlagged)) AS MissedValue
FROM core.FactTransactions f JOIN core.DimTime t ON f.StepID=t.StepID JOIN core.DimTransactionType x ON x.TypeID=f.TypeID
GROUP BY t.SimulationDay,t.HourOfDay,x.TransactionType,f.BandID,f.RiskID;
GO
CREATE OR ALTER FUNCTION analytics.Scenario(@Minimum decimal(16,2)) RETURNS TABLE AS RETURN
 (SELECT SUM(Alert) AS Alerts,SUM(Alert*IsFraud) AS TP,SUM(Alert*(1-IsFraud)) AS FP,SUM((1-Alert)*IsFraud) AS FN,
 SUM(Amount*IsFraud*Alert) AS DetectedValue,SUM(Amount*IsFraud*(1-Alert)) AS MissedValue
 FROM core.FactTransactions CROSS APPLY(VALUES(CASE WHEN TypeID IN(2,5) AND Amount>=@Minimum THEN 1 ELSE 0 END)) s(Alert));
GO
CREATE OR ALTER VIEW quality.BalanceProfile AS
SELECT TypeID,COUNT_BIG(*) RowsTested,
 SUM(IIF(ABS(OriginAfter-OriginBefore+IIF(TypeID=1,-Amount,Amount))>0.01,1,0)) OriginDifferences,
 SUM(IIF(ReceiverID>0 AND ABS(DestinationAfter-DestinationBefore-IIF(TypeID=1,-Amount,Amount))>0.01,1,0)) ReceiverDifferences,
 SUM(IIF(ReceiverID<0,1,0)) MerchantBalancesExcluded
 FROM core.FactTransactions GROUP BY TypeID;
GO
