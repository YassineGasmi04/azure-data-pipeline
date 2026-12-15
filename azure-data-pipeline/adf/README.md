# Azure Data Factory

Put the exported Data Factory template here.

**How to export:** Data Factory Studio > Manage (toolbox icon) > ARM template > Export ARM template.
Unzip it and add `ARMTemplateForFactory.json` and `ARMTemplateParametersForFactory.json` to this folder.

Before committing, open both files and check that no password, account key or connection string appears in them
(secrets are exported as empty parameters, but check anyway).

## Pipeline `pl_ingest_ember`

| # | Activity | Type | From | To |
|---|---|---|---|---|
| 1 | `copy_from_ember` | Copy data (binary) | Ember CSV over HTTPS (`ds_ember_http`) | ADLS Gen2 `raw/ember/ember_yearly_global.csv` |
| 2 | `copy_to_staging` | Copy data (delimited text) | `ds_raw_ember_csv` | Azure SQL `stg.ember_yearly` (truncated first, auto-created) |
| 3 | `load_dw` | Stored procedure | `dw.usp_load_energy` | Azure SQL `dw.dim_area`, `dw.fact_electricity` |
