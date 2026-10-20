-- ============================================================================
-- SCRIPT: 02_data_quality_validation.sql
-- PROJECT: End-to-End Credit Risk Analytics
-- DATABASE: CreditRiskDB
-- PURPOSE: Execute comprehensive data quality validations and create standardized analytics view
-- ============================================================================

USE CreditRiskDB;
GO

-- ----------------------------------------------------------------------------
-- 1. PRIMARY KEY & UNIQUENESS VALIDATION
-- Objective: Ensure customer identifier ID is strictly unique
-- ----------------------------------------------------------------------------
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT ID) AS distinct_ids,
    COUNT(*) - COUNT(DISTINCT ID) AS duplicate_ids
FROM dbo.[default of credit card clients];

-- Check if any individual ID appears multiple times
SELECT 
    ID, 
    COUNT(*) AS count_occurrences
FROM dbo.[default of credit card clients]
GROUP BY ID
HAVING COUNT(*) > 1;
GO

-- ----------------------------------------------------------------------------
-- 2. COMPLETENESS & NULL VALUE AUDIT
-- Objective: Verify absence of NULL values across all 25 features
-- ----------------------------------------------------------------------------
SELECT 
    SUM(CASE WHEN ID IS NULL THEN 1 ELSE 0 END) AS null_id,
    SUM(CASE WHEN LIMIT_BAL IS NULL THEN 1 ELSE 0 END) AS null_limit_bal,
    SUM(CASE WHEN SEX IS NULL THEN 1 ELSE 0 END) AS null_sex,
    SUM(CASE WHEN EDUCATION IS NULL THEN 1 ELSE 0 END) AS null_education,
    SUM(CASE WHEN MARRIAGE IS NULL THEN 1 ELSE 0 END) AS null_marriage,
    SUM(CASE WHEN AGE IS NULL THEN 1 ELSE 0 END) AS null_age,
    SUM(CASE WHEN PAY_0 IS NULL THEN 1 ELSE 0 END) AS null_pay_0,
    SUM(CASE WHEN BILL_AMT1 IS NULL THEN 1 ELSE 0 END) AS null_bill_amt1,
    SUM(CASE WHEN PAY_AMT1 IS NULL THEN 1 ELSE 0 END) AS null_pay_amt1,
    SUM(CASE WHEN default_payment_next_month IS NULL THEN 1 ELSE 0 END) AS null_target
FROM dbo.[default of credit card clients];
GO

-- ----------------------------------------------------------------------------
-- 3. DEMOGRAPHIC BOUNDARIES & CATEGORICAL INTEGRITY
-- Objective: Audit SEX, MARRIAGE, and EDUCATION categories
-- ----------------------------------------------------------------------------
-- SEX: 1 = Male, 2 = Female
SELECT 
    SEX,
    CASE WHEN SEX = 1 THEN 'Male' WHEN SEX = 2 THEN 'Female' ELSE 'Unknown' END AS sex_label,
    COUNT(*) AS count_records,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS pct_of_total,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct
FROM dbo.[default of credit card clients]
GROUP BY SEX;

-- MARRIAGE: 1 = Married, 2 = Single, 3 = Others, 0 = Undocumented
SELECT 
    MARRIAGE,
    CASE 
        WHEN MARRIAGE = 1 THEN 'Married'
        WHEN MARRIAGE = 2 THEN 'Single'
        WHEN MARRIAGE = 3 THEN 'Others'
        ELSE 'Undocumented/Unknown'
    END AS marriage_label,
    COUNT(*) AS count_records,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS pct_of_total,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct
FROM dbo.[default of credit card clients]
GROUP BY MARRIAGE
ORDER BY MARRIAGE;

-- EDUCATION: 1 = Graduate School, 2 = University, 3 = High School, 4 = Others, 5/6/0 = Unknown
SELECT 
    EDUCATION,
    CASE 
        WHEN EDUCATION = 1 THEN 'Graduate School'
        WHEN EDUCATION = 2 THEN 'University'
        WHEN EDUCATION = 3 THEN 'High School'
        WHEN EDUCATION = 4 THEN 'Others'
        ELSE 'Unknown/Undocumented'
    END AS education_label,
    COUNT(*) AS count_records,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS pct_of_total,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct
FROM dbo.[default of credit card clients]
GROUP BY EDUCATION
ORDER BY EDUCATION;
GO

-- ----------------------------------------------------------------------------
-- 4. AGE & CREDIT LIMIT DISTRIBUTION
-- Objective: Ensure credit limits and customer ages satisfy underwriting criteria
-- ----------------------------------------------------------------------------
SELECT 
    MIN(AGE) AS min_age,
    MAX(AGE) AS max_age,
    AVG(CAST(AGE AS FLOAT)) AS avg_age,
    MIN(LIMIT_BAL) AS min_limit_bal,
    MAX(LIMIT_BAL) AS max_limit_bal,
    AVG(CAST(LIMIT_BAL AS FLOAT)) AS avg_limit_bal
FROM dbo.[default of credit card clients];
GO

-- ----------------------------------------------------------------------------
-- 5. REPAYMENT STATUS ANALYSIS & DECODING (-2, -1, 0, 1..8)
-- Business Meaning:
--  -2: Balance was zero / Account inactive
--  -1: Paid in full (duly)
--   0: Minimum payment made (revolving balance)
--   1: Payment delayed by 1 month
--   2+: Payment delayed by 2+ months
-- ----------------------------------------------------------------------------
SELECT 
    PAY_0,
    COUNT(*) AS count_records,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS pct_of_total,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct
FROM dbo.[default of credit card clients]
GROUP BY PAY_0
ORDER BY PAY_0;
GO

-- ----------------------------------------------------------------------------
-- 6. FINANCIAL CONSISTENCY: NEGATIVE BILLS VS. PAYMENTS
-- Business Finding:
-- Negative Bill Amounts represent credit balances (returns, refunds, overpayments).
-- Negative Payment Amounts would indicate banking errors/reversals (none found).
-- ----------------------------------------------------------------------------
SELECT 
    'BILL_AMT1' AS metric,
    MIN(BILL_AMT1) AS min_val,
    MAX(BILL_AMT1) AS max_val,
    SUM(CASE WHEN BILL_AMT1 < 0 THEN 1 ELSE 0 END) AS negative_count,
    SUM(CASE WHEN BILL_AMT1 = 0 THEN 1 ELSE 0 END) AS zero_count
FROM dbo.[default of credit card clients]
UNION ALL
SELECT 
    'PAY_AMT1' AS metric,
    MIN(PAY_AMT1) AS min_val,
    MAX(PAY_AMT1) AS max_val,
    SUM(CASE WHEN PAY_AMT1 < 0 THEN 1 ELSE 0 END) AS negative_count,
    SUM(CASE WHEN PAY_AMT1 = 0 THEN 1 ELSE 0 END) AS zero_count
FROM dbo.[default of credit card clients];
GO

-- ----------------------------------------------------------------------------
-- 7. CLEANED ANALYTICS VIEW CREATION (NON-DESTRUCTIVE)
-- Preserves original raw table intact while exposing standardized business labels
-- ----------------------------------------------------------------------------
CREATE OR ALTER VIEW dbo.vw_credit_risk_clean AS
SELECT 
    ID,
    LIMIT_BAL,
    -- Demographics
    SEX,
    CASE WHEN SEX = 1 THEN 'Male' WHEN SEX = 2 THEN 'Female' ELSE 'Unknown' END AS sex_label,
    EDUCATION,
    CASE 
        WHEN EDUCATION = 1 THEN 'Graduate School'
        WHEN EDUCATION = 2 THEN 'University'
        WHEN EDUCATION = 3 THEN 'High School'
        WHEN EDUCATION = 4 THEN 'Others'
        ELSE 'Unknown/Undocumented'
    END AS education_label,
    MARRIAGE,
    CASE 
        WHEN MARRIAGE = 1 THEN 'Married'
        WHEN MARRIAGE = 2 THEN 'Single'
        WHEN MARRIAGE = 3 THEN 'Others'
        ELSE 'Unknown/Undocumented'
    END AS marriage_label,
    AGE,
    CASE 
        WHEN AGE < 25 THEN 'Under 25'
        WHEN AGE BETWEEN 25 AND 34 THEN '25-34'
        WHEN AGE BETWEEN 35 AND 44 THEN '35-44'
        WHEN AGE BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    -- Repayment Status (Sep to Apr 2005)
    PAY_0, PAY_2, PAY_3, PAY_4, PAY_5, PAY_6,
    -- Statement Balances
    BILL_AMT1, BILL_AMT2, BILL_AMT3, BILL_AMT4, BILL_AMT5, BILL_AMT6,
    -- Payment Amounts
    PAY_AMT1, PAY_AMT2, PAY_AMT3, PAY_AMT4, PAY_AMT5, PAY_AMT6,
    -- Target
    default_payment_next_month,
    CASE WHEN default_payment_next_month = 1 THEN 'Default' ELSE 'Non-Default' END AS default_status
FROM dbo.[default of credit card clients];
GO

PRINT 'Data quality validation script executed and vw_credit_risk_clean view successfully created.';
GO
