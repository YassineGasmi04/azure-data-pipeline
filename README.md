# Tunisia's electricity transition: an end-to-end Azure data pipeline

An automated Azure pipeline that ingests global electricity data from [Ember](https://ember-energy.org/data/yearly-electricity-data/),
cleans it in Azure SQL, and feeds a Power BI dashboard comparing Tunisia with its neighbours and Europe.

> **Key finding:** In 2025 Tunisia still generated **92% of its electricity from gas**.
> Solar grew from **0.3% in 2015 to 5.7% in 2025 (about ×18)**, while wind fell from 2.3% to 1.3%.
> Carbon intensity: **545 gCO₂/kWh**.

![Dashboard: Tunisia](docs/screenshots/dashboard-tunisie.png)

## Architecture

```mermaid
flowchart LR
    A["Ember open data<br/>(CSV over HTTPS)"] -->|copy_from_ember| B[("ADLS Gen2<br/>raw/ember")]
    B -->|copy_to_staging| C[("Azure SQL<br/>stg.ember_yearly")]
    C -->|load_dw<br/>dw.usp_load_energy| D[("Azure SQL<br/>dw.dim_area<br/>dw.fact_electricity")]
    D -->|Import| E["Power BI<br/>dashboard"]
```

All three steps run in one Azure Data Factory pipeline (`pl_ingest_ember`): one click, or a schedule, refreshes everything.

## Stack

| Layer | Service | Role |
|---|---|---|
| Ingestion | Azure Data Factory | Downloads the Ember CSV and orchestrates every step |
| Storage | Azure Data Lake Storage Gen2 | Raw zone: the source file, untouched |
| Transformation | Azure SQL Database + T-SQL stored procedure | Staging → clean star schema (ELT) |
| Visualisation | Power BI Desktop | Two-page report with DAX measures |

## How it works

1. **Ingest** — `copy_from_ember` copies Ember's yearly global dataset (200+ countries, 24 columns) into the data lake as-is.
2. **Stage** — `copy_to_staging` loads the CSV into `stg.ember_yearly`. The table is truncated first, so reruns never duplicate rows.
3. **Transform** — `load_dw` calls [`dw.usp_load_energy`](sql/03_usp_load_energy.sql), which:
   - keeps only the areas listed in the `dw.focus_area` configuration table (12 countries and regions),
   - converts text to numbers with `TRY_CONVERT` (bad values become `NULL` instead of failing the load),
   - builds a small star schema: `dw.dim_area` (one row per area) and `dw.fact_electricity` (one row per area, year and source).
4. **Serve** — Power BI imports the `dw` tables. [DAX measures](powerbi/measures.dax) pick either a detailed source or one of Ember's totals, so nothing is counted twice.

## Dashboard

**Page 1 – Tunisia:** key figures for the latest year, the generation mix by source since 2000, and the rise of solar.

**Page 2 – Comparison:** share of renewables over time and carbon intensity for the Maghreb, Egypt, the EU and the world.

![Dashboard: comparison](docs/screenshots/dashboard-comparaison.png)

## Design decisions

- **ELT with T-SQL instead of Data Factory data flows:** data flows start a Spark cluster for every run; a stored procedure on a small database does the same job for a fraction of the cost and keeps the logic in plain, reviewable SQL.
- **Typed in the clean layer, not in staging:** staging stores everything as text so the copy never fails on an unexpected value; types are enforced once, in one place.
- **Configuration table for scope:** adding a country is one `INSERT` into `dw.focus_area`, with no code change.
- **Full refresh:** the source is small (a few MB), so truncate-and-reload is simpler and safer than incremental logic.
- **Data quality checks:** [`sql/04_checks.sql`](sql/04_checks.sql) verifies that every configured area was matched in the source.

## What I learned

- Building and debugging a multi-step Data Factory pipeline (linked services, datasets, activity dependencies).
- Working within real cloud constraints: a subscription policy limited deployments to five regions, and the free Azure SQL offer was not available there, so I chose the Basic tier and planned its deletion.
- Modelling data for BI (staging vs clean layer, star schema) and writing DAX that avoids double counting.
- Controlling cloud costs with budgets, alerts and resource groups that are deleted at the end of a project.

## Cost

Total Azure spend for the project: **~$X.XX** (Azure for Students credit). <!-- fill in from Cost Management -->
All resources were in one resource group, deleted once the project was finished.

## Run it yourself

1. Create a resource group, an ADLS Gen2 storage account (container `raw`), an Azure Data Factory and an Azure SQL database.
2. In the database, run [`sql/01_schemas.sql`](sql/01_schemas.sql), [`02_tables.sql`](sql/02_tables.sql) and [`03_usp_load_energy.sql`](sql/03_usp_load_energy.sql).
3. Import the Data Factory template from [`adf/`](adf/) and set your own connection details.
4. Run `pl_ingest_ember`, then open [`powerbi/energy-dashboard.pbix`](powerbi/) and refresh.

## Data source and licence

Electricity data: **Ember**, *Yearly Electricity Data*, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
Code in this repository: MIT licence.
