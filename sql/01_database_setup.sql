USE master;
GO
IF DB_ID(N'MMD_11_Digital_Payments_Fraud_Intelligence') IS NULL
BEGIN
    CREATE DATABASE MMD_11_Digital_Payments_Fraud_Intelligence;
    ALTER DATABASE MMD_11_Digital_Payments_Fraud_Intelligence SET RECOVERY SIMPLE;
END;
GO
USE MMD_11_Digital_Payments_Fraud_Intelligence;
GO
IF SCHEMA_ID('staging') IS NULL EXEC('CREATE SCHEMA staging');
IF SCHEMA_ID('core') IS NULL EXEC('CREATE SCHEMA core');
IF SCHEMA_ID('quality') IS NULL EXEC('CREATE SCHEMA quality');
IF SCHEMA_ID('analytics') IS NULL EXEC('CREATE SCHEMA analytics');
IF SCHEMA_ID('reporting') IS NULL EXEC('CREATE SCHEMA reporting');
GO
IF OBJECT_ID('staging.Payments') IS NULL
CREATE TABLE staging.Payments (
 step varchar(20), [type] varchar(32), amount varchar(42), nameOrig varchar(40),
 oldbalanceOrg varchar(42), newbalanceOrig varchar(42), nameDest varchar(40),
 oldbalanceDest varchar(42), newbalanceDest varchar(42), isFraud varchar(10), isFlaggedFraud varchar(10)
);
IF OBJECT_ID('quality.LoadAudit') IS NULL
CREATE TABLE quality.LoadAudit (RunID int identity PRIMARY KEY, LoadedAt datetime2 DEFAULT SYSUTCDATETIME(), SourceRows bigint, StagedRows bigint, LoadMs int);
GO
