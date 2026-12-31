USE MMD_11_Digital_Payments_Fraud_Intelligence;
GO
SELECT TypeID, COUNT_BIG(*) AS Transactions, SUM(Amount) AS TotalValue,
       SUM(IsFraud) AS FraudCases, SUM(Amount*IsFraud) AS Exposure
FROM core.FactTransactions GROUP BY TypeID ORDER BY TypeID;
SELECT TransactionType,HourOfDay,SUM(Transactions) AS Transactions,
       SUM(FraudTransactions) AS FraudCases
FROM analytics.Activity GROUP BY TransactionType,HourOfDay ORDER BY TransactionType,HourOfDay;
SELECT t.MinimumAmount,q.*
FROM (VALUES (0),(100000),(200000),(500000),(1000000),(10000000)) AS t(MinimumAmount)
CROSS APPLY analytics.Scenario(t.MinimumAmount) q ORDER BY t.MinimumAmount;
GO
