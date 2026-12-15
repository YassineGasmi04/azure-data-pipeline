-- 01_schemas.sql
-- Run each statement on its own in the Azure SQL query editor
-- (CREATE SCHEMA must be the only statement in its batch).

CREATE SCHEMA stg;   -- raw data, loaded as-is by Data Factory (all text)
CREATE SCHEMA dw;    -- clean, typed tables for Power BI
