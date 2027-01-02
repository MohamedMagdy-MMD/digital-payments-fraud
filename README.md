# Digital payments and fraud detection

**Mohamed Magdy** · SQL Server · Power BI · DAX

**The existing flag caught only 16 of 8,213 fraudulent transactions in PaySim.**

[![Digital payments and fraud detection · Transaction mix and value](previews/overview.png)](previews/overview.png)

## Key insights

- The synthetic dataset contains 6,362,620 transactions. Transfers account for 42.41% of value, while cash-outs lead by count.
- Every flagged case was fraud, yet 8,197 cases went undetected. A simulated rule covering transfers and cash-outs of at least 200,000 units raised recall to 66.61%.

## Business impact

That rule would generate 1,197,669 alerts including 1,192,198 false positives. Pilot a ranked queue sized to analyst capacity and compare fraud value detected per review hour before expanding coverage.

## Dataset & resources

[Open the project dataset on Kaggle](https://www.kaggle.com/datasets/ealaxi/paysim1) · [Power BI layout](power-bi/report-pbir.zip)

Load the PaySim log `PS_20174392719_1491204439457_log.csv`. Check for 6,362,620 simulated transactions. Keep the fraud label separate from the existing detection flag.

Select **Download** on Kaggle. Sign-in may be required. The published version may change.

---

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

[View Mohamed Magdy’s portfolio](https://github.com/MohamedMagdy-MMD)
