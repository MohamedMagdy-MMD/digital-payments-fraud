# Digital payments and fraud detection

**Mohamed Magdy** · SQL Server · Power BI · DAX

The existing control flagged 16 of 8,213 fraudulent payments. Every flag was correct, yet 99.81% of labelled fraud went undetected. This case examines the trade-off between detection coverage and review workload.

## Project files

- [dax/measures.dax](<dax/measures.dax>)
- [sql/01_database_setup.sql](<sql/01_database_setup.sql>)
- [sql/02_data_ingestion.sql](<sql/02_data_ingestion.sql>)
- [sql/03_data_quality.sql](<sql/03_data_quality.sql>)
- [sql/04_data_model.sql](<sql/04_data_model.sql>)
- [sql/05_business_analysis.sql](<sql/05_business_analysis.sql>)
- [sql/06_performance_optimization.sql](<sql/06_performance_optimization.sql>)
- [sql/07_validation.sql](<sql/07_validation.sql>)
- [sql/run.sql](<sql/run.sql>)
- [validation/reconcile.sql](<validation/reconcile.sql>)
- [validation/scenarios.dax](<validation/scenarios.dax>)

## Working with the code

The SQL scripts target SQL Server. Review schema names and input requirements in a separate development database before running any setup scripts. DAX definitions and checks depend on matching tables and relationships in Power BI.

This public edition contains selected analysis code. Source records, local connections, imported report files and query outputs are excluded. The scripts require the corresponding dataset and model to run.

## Power BI report layout

[Download the PBIR report definition](power-bi/report-pbir.zip) · 2 report pages · 217 visual definitions

This archive contains the report layout and field bindings. It excludes the semantic model, imported data, external images and custom branding. To render the visuals in Power BI Desktop, extract the archive and place a compatible model in a sibling folder named `digital-payments-fraud.SemanticModel`. Open `definition.pbir` inside the report folder. The layout alone cannot display live values.
