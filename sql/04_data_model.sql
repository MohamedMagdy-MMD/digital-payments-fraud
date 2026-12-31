USE MMD_11_Digital_Payments_Fraud_Intelligence;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
IF OBJECT_ID('core.DimTime') IS NULL
BEGIN
 CREATE TABLE core.DimTime(StepID smallint PRIMARY KEY, SimulationDay tinyint, HourOfDay tinyint, HourLabel char(5));
 CREATE TABLE core.DimTransactionType(TypeID tinyint PRIMARY KEY, TransactionType varchar(12));
 CREATE TABLE core.DimAmountBand(BandID tinyint PRIMARY KEY, AmountBand varchar(24));
 CREATE TABLE core.DimRiskBand(RiskID tinyint PRIMARY KEY, RiskBand varchar(25));
 CREATE TABLE core.ParamFraudThreshold(ThresholdAmount int PRIMARY KEY);
 INSERT core.DimTransactionType VALUES(1,'Cash in'),(2,'Cash out'),(3,'Debit'),(4,'Payment'),(5,'Transfer');
 INSERT core.DimAmountBand VALUES(1,'< 1K'),(2,'1K – <10K'),(3,'10K – <50K'),(4,'50K – <100K'),(5,'100K – <200K'),(6,'200K – <500K'),(7,'500K – <1M'),(8,'1M+');
 INSERT core.DimRiskBand VALUES(1,'Other types'),(2,'In scope <200K'),(3,'In scope 200K+');
 INSERT core.ParamFraudThreshold SELECT value FROM GENERATE_SERIES(0,1000000,25000)
 UNION ALL SELECT value FROM GENERATE_SERIES(1250000,10000000,250000);
 CREATE TABLE core.FactTransactions(
 TransactionID int IDENTITY(1,1) NOT NULL, StepID smallint NOT NULL, TypeID tinyint NOT NULL, BandID tinyint NOT NULL, RiskID tinyint NOT NULL,
 Amount decimal(16,2) NOT NULL, SenderID int NOT NULL, ReceiverID int NOT NULL,
 OriginBefore decimal(16,2), OriginAfter decimal(16,2), DestinationBefore decimal(16,2), DestinationAfter decimal(16,2),
 IsFraud tinyint NOT NULL, IsFlagged tinyint NOT NULL, INDEX CCI_Transactions CLUSTERED COLUMNSTORE);
END;
GO
BEGIN TRY
 BEGIN TRAN;
 TRUNCATE TABLE core.FactTransactions;
 DELETE core.DimTime;
 INSERT core.FactTransactions WITH(TABLOCK) (StepID,TypeID,BandID,RiskID,Amount,SenderID,ReceiverID,OriginBefore,OriginAfter,DestinationBefore,DestinationAfter,IsFraud,IsFlagged)
 SELECT StepID, TypeID, CASE WHEN AmountDue<1000 THEN 1 WHEN AmountDue<10000 THEN 2 WHEN AmountDue<50000 THEN 3 WHEN AmountDue<100000 THEN 4 WHEN AmountDue<200000 THEN 5 WHEN AmountDue<500000 THEN 6 WHEN AmountDue<1000000 THEN 7 ELSE 8 END,
 CASE WHEN TypeID NOT IN(2,5) THEN 1 WHEN AmountDue<200000 THEN 2 ELSE 3 END,AmountDue,Sender,Receiver*ReceiverSign,OrigBefore,OrigAfter,DestBefore,DestAfter,Fraud,Flag
 FROM staging.Parsed WHERE RejectReason IS NULL OPTION(MAXDOP 4);
 INSERT core.DimTime SELECT DISTINCT StepID,(StepID-1)/24+1,(StepID-1)%24,RIGHT('0'+CAST((StepID-1)%24 AS varchar(2)),2)+':00' FROM core.FactTransactions;
 IF (SELECT COUNT_BIG(*) FROM core.FactTransactions)+(SELECT COUNT_BIG(*) FROM quality.Rejected WHERE RunID=(SELECT MAX(RunID) FROM quality.LoadAudit))<>(SELECT COUNT_BIG(*) FROM staging.Payments)
 THROW 51002,'Warehouse count mismatch',1;
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
SELECT COUNT_BIG(*) AS Loaded, SUM(Amount) AS TotalValue, SUM(IsFraud) AS Frauds, SUM(Amount*IsFraud) AS Exposure FROM core.FactTransactions;
GO
