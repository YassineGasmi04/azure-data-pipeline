-- 03_usp_load_energy.sql
-- Transforms the raw staging table into the clean dw layer.
-- Called by the last activity (load_dw) of the Data Factory pipeline.
-- Full refresh: safe to run any number of times.

CREATE OR ALTER PROCEDURE dw.usp_load_energy
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE dw.fact_electricity;
    TRUNCATE TABLE dw.dim_area;

    -- 1. Dimension: attributes of each area (text flags -> booleans)
    INSERT INTO dw.dim_area (area, iso3, area_type, continent, ember_region, groupe, is_eu, is_oecd, is_g20)
    SELECT f.area,
           MAX(s.[ISO 3 code]), MAX(s.[Area type]), MAX(s.[Continent]), MAX(s.[Ember region]),
           f.groupe,
           MAX(CASE WHEN UPPER(s.[EU member])   = 'TRUE' THEN 1 ELSE 0 END),
           MAX(CASE WHEN UPPER(s.[OECD member]) = 'TRUE' THEN 1 ELSE 0 END),
           MAX(CASE WHEN UPPER(s.[G20 member])  = 'TRUE' THEN 1 ELSE 0 END)
    FROM stg.ember_yearly s
    JOIN dw.focus_area f ON f.area = s.[Area]
    GROUP BY f.area, f.groupe;

    -- 2. Facts: keep the chosen areas and convert text to numbers
    --    (TRY_CONVERT turns bad or empty values into NULL instead of failing)
    INSERT INTO dw.fact_electricity
    SELECT f.area,
           TRY_CONVERT(INT, s.[Year]),
           CAST(s.[Electricity source] AS NVARCHAR(100)),
           CASE WHEN UPPER(s.[Is aggregated source]) = 'TRUE' THEN 1 ELSE 0 END,
           TRY_CONVERT(DECIMAL(18,4), TRY_CONVERT(FLOAT, NULLIF(LTRIM(s.[Generation (TWh)]), ''))),
           TRY_CONVERT(DECIMAL(18,4), TRY_CONVERT(FLOAT, NULLIF(LTRIM(s.[Generation YoY change (%)]), ''))),
           TRY_CONVERT(DECIMAL(18,4), TRY_CONVERT(FLOAT, NULLIF(LTRIM(s.[Share of generation (%)]), ''))),
           TRY_CONVERT(DECIMAL(18,4), TRY_CONVERT(FLOAT, NULLIF(LTRIM(s.[Capacity (GW)]), ''))),
           TRY_CONVERT(DECIMAL(18,4), TRY_CONVERT(FLOAT, NULLIF(LTRIM(s.[Emissions (MtCO2e)]), ''))),
           TRY_CONVERT(DECIMAL(18,4), TRY_CONVERT(FLOAT, NULLIF(LTRIM(s.[Emissions intensity (gCO2e/kWh)]), '')))
    FROM stg.ember_yearly s
    JOIN dw.focus_area f ON f.area = s.[Area]
    WHERE TRY_CONVERT(INT, s.[Year]) IS NOT NULL;
END;
