-- SQLCMD variable SourceFile must point to the original eleven-column LF-delimited file.
USE MMD_11_Digital_Payments_Fraud_Intelligence;
GO
SET XACT_ABORT ON;
SET NOCOUNT ON;
DECLARE @t datetime2=SYSDATETIME(), @n bigint;
BEGIN TRY
 BEGIN TRAN;
 TRUNCATE TABLE staging.Payments;
 BULK INSERT staging.Payments FROM '$(SourceFile)'
 WITH (FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK, MAXERRORS=0);
 SELECT @n=COUNT_BIG(*) FROM staging.Payments;
 IF @n<>6362620 THROW 51001, 'Source contract failed. Staging changes rolled back.',1;
 INSERT quality.LoadAudit(SourceRows,StagedRows,LoadMs) VALUES (6362620,@n,DATEDIFF(ms,@t,SYSDATETIME()));
 COMMIT;
 SELECT TOP 1 * FROM quality.LoadAudit ORDER BY RunID DESC;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
