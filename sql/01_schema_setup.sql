-- ============================================================================
-- SCRIPT: 01_schema_setup.sql
-- PROJECT: End-to-End Credit Risk Analytics
-- DATABASE: CreditRiskDB
-- TABLE: dbo.[default of credit card clients]
-- PURPOSE: Verify database existence, schema structure, data types, and row volume
-- ============================================================================

USE CreditRiskDB;
GO

-- 1. Verify Table Existence and Metadata
SELECT 
    t.name AS table_name,
    s.name AS schema_name,
    p.rows AS total_row_count,
    t.create_date,
    t.modify_date
FROM sys.tables t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
INNER JOIN sys.partitions p ON t.object_id = p.object_id
WHERE t.name = 'default of credit card clients'
  AND p.index_id IN (0, 1);
GO

-- 2. Inspect Column Specifications and Storage Types
SELECT 
    c.COLUMN_NAME,
    c.ORDINAL_POSITION,
    c.DATA_TYPE,
    c.CHARACTER_MAXIMUM_LENGTH,
    c.IS_NULLABLE,
    c.NUMERIC_PRECISION,
    c.NUMERIC_SCALE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME = 'default of credit card clients'
ORDER BY c.ORDINAL_POSITION;
GO

-- 3. High-level Baseline Volume and Target Balance
-- Note: 'default_payment_next_month' is stored as bit. We use 1.0 * or CAST to FLOAT for rate calculations.
SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN default_payment_next_month = 1 THEN 1 ELSE 0 END) AS total_defaulters,
    SUM(CASE WHEN default_payment_next_month = 0 THEN 1 ELSE 0 END) AS total_non_defaulters,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS overall_default_rate_pct
FROM dbo.[default of credit card clients];
GO
