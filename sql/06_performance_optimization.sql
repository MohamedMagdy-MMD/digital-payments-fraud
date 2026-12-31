USE MMD_11_Digital_Payments_Fraud_Intelligence;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('core.FactTransactions') AND name='UX_TransactionID')
 CREATE UNIQUE NONCLUSTERED INDEX UX_TransactionID ON core.FactTransactions(TransactionID) WITH (DATA_COMPRESSION=PAGE,MAXDOP=2);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('core.FactTransactions') AND name='IX_FraudReview')
 CREATE INDEX IX_FraudReview ON core.FactTransactions(ReceiverID,StepID) INCLUDE (Amount,IsFlagged,TypeID) WHERE IsFraud=1;
UPDATE STATISTICS core.FactTransactions;
GO
DECLARE @t datetime2=SYSDATETIME();
SELECT SimulationDay,SUM(Transactions) Transactions,SUM(FraudAmount) FraudAmount FROM analytics.Activity GROUP BY SimulationDay ORDER BY SimulationDay;
SELECT DATEDIFF_BIG(millisecond,@t,SYSDATETIME()) AS ActivityMs;
GO
