-- 02_tables.sql
-- Clean layer (dw). The staging table stg.ember_yearly is created
-- automatically by the Data Factory copy activity.

-- Areas to analyse: add a country or region here, then rerun the pipeline.
CREATE TABLE dw.focus_area (
    area   NVARCHAR(100) PRIMARY KEY,
    groupe NVARCHAR(50)  NOT NULL
);

INSERT INTO dw.focus_area (area, groupe) VALUES
 ('Tunisia','Maghreb'), ('Morocco','Maghreb'), ('Algeria','Maghreb'), ('Libya','Maghreb'),
 ('Egypt','Afrique du Nord'),
 ('France','Europe'), ('Italy','Europe'), ('Spain','Europe'), ('Germany','Europe'),
 ('EU','Référence'), ('Africa','Référence'), ('World','Référence');

-- Dimension: one row per country or region
CREATE TABLE dw.dim_area (
    area         NVARCHAR(100) PRIMARY KEY,
    iso3         NVARCHAR(10)  NULL,
    area_type    NVARCHAR(50)  NULL,
    continent    NVARCHAR(50)  NULL,
    ember_region NVARCHAR(100) NULL,
    groupe       NVARCHAR(50)  NULL,
    is_eu   BIT, is_oecd BIT, is_g20 BIT
);

-- Fact: one row per area, year and electricity source
CREATE TABLE dw.fact_electricity (
    area                     NVARCHAR(100) NOT NULL,
    year                     INT           NOT NULL,
    source                   NVARCHAR(100) NOT NULL,
    is_aggregated            BIT,
    generation_twh           DECIMAL(18,4),
    generation_yoy_pct       DECIMAL(18,4),
    share_pct                DECIMAL(18,4),
    capacity_gw              DECIMAL(18,4),
    emissions_mtco2e         DECIMAL(18,4),
    emissions_intensity_gkwh DECIMAL(18,4),
    CONSTRAINT pk_fact_electricity PRIMARY KEY (area, year, source)
);
