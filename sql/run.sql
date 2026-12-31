-- Execute from the sql directory in SQLCMD mode with SourceFile defined.
:ON ERROR EXIT
:r 01_database_setup.sql
:r 02_data_ingestion.sql
:r 03_data_quality.sql
:r 04_data_model.sql
:r 05_business_analysis.sql
:r 06_performance_optimization.sql
:r 07_validation.sql
