-- ============================================================================
-- SCRIPT: 03_business_risk_analysis.sql
-- PROJECT: End-to-End Credit Risk Analytics
-- DATABASE: CreditRiskDB
-- PURPOSE: Execute comprehensive portfolio risk, delinquency, and segmentation analytics
-- ============================================================================

USE CreditRiskDB;
GO

-- ----------------------------------------------------------------------------
-- 1. OVERALL PORTFOLIO BENCHMARK
-- Business Question: What is the current portfolio baseline default rate and volume?
-- ----------------------------------------------------------------------------
SELECT 
    COUNT(*) AS total_borrowers,
    SUM(CASE WHEN default_payment_next_month = 1 THEN 1 ELSE 0 END) AS default_count,
    SUM(CASE WHEN default_payment_next_month = 0 THEN 1 ELSE 0 END) AS non_default_count,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS portfolio_default_rate_pct
FROM dbo.vw_credit_risk_clean;
GO

-- ----------------------------------------------------------------------------
-- 2. DEMOGRAPHIC RISK PROFILES: AGE, SEX, MARRIAGE, EDUCATION
-- Business Question: How does credit risk vary across demographic segments?
-- Underwriting note: Used for risk benchmarking and fair-lending disparate impact review.
-- ----------------------------------------------------------------------------
-- 2A. Age Cohorts
SELECT 
    age_group,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS portfolio_share_pct,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct,
    ROUND(AVG(CAST(LIMIT_BAL AS FLOAT)), 0) AS avg_credit_limit
FROM dbo.vw_credit_risk_clean
GROUP BY age_group
ORDER BY 
    CASE age_group 
        WHEN 'Under 25' THEN 1 
        WHEN '25-34' THEN 2 
        WHEN '35-44' THEN 3 
        WHEN '45-54' THEN 4 
        ELSE 5 
    END;

-- 2B. Gender and Marital Status Combined
SELECT 
    sex_label,
    marriage_label,
    COUNT(*) AS customer_count,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct,
    ROUND(AVG(CAST(LIMIT_BAL AS FLOAT)), 0) AS avg_credit_limit
FROM dbo.vw_credit_risk_clean
WHERE marriage_label IN ('Married', 'Single', 'Others')
GROUP BY sex_label, marriage_label
ORDER BY sex_label, default_rate_pct DESC;

-- 2C. Education Segment
SELECT 
    education_label,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS portfolio_share_pct,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct
FROM dbo.vw_credit_risk_clean
GROUP BY education_label
ORDER BY default_rate_pct DESC;
GO

-- ----------------------------------------------------------------------------
-- 3. REPAYMENT DELINQUENCY CASCADE (PAY_0)
-- Business Question: At what stage of delinquency does default risk become critical?
-- ----------------------------------------------------------------------------
SELECT 
    PAY_0 AS payment_status_sep,
    CASE 
        WHEN PAY_0 = -2 THEN 'No consumption / inactive'
        WHEN PAY_0 = -1 THEN 'Paid in full'
        WHEN PAY_0 = 0  THEN 'Paid minimum (revolving)'
        WHEN PAY_0 = 1  THEN '1 Month Delay'
        WHEN PAY_0 = 2  THEN '2 Months Delay'
        WHEN PAY_0 >= 3 THEN '3+ Months Severe Delay'
    END AS delinquency_tier,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS portfolio_share_pct,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct
FROM dbo.vw_credit_risk_clean
GROUP BY 
    PAY_0,
    CASE 
        WHEN PAY_0 = -2 THEN 'No consumption / inactive'
        WHEN PAY_0 = -1 THEN 'Paid in full'
        WHEN PAY_0 = 0  THEN 'Paid minimum (revolving)'
        WHEN PAY_0 = 1  THEN '1 Month Delay'
        WHEN PAY_0 = 2  THEN '2 Months Delay'
        WHEN PAY_0 >= 3 THEN '3+ Months Severe Delay'
    END
ORDER BY PAY_0;
GO

-- ----------------------------------------------------------------------------
-- 4. MONTHLY DELINQUENCY TREND (APRIL TO SEPTEMBER 2005)
-- Business Question: Is delinquency increasing across the portfolio over time?
-- ----------------------------------------------------------------------------
SELECT 'September (PAY_0)' AS month_name, 
       SUM(CASE WHEN PAY_0 > 0 THEN 1 ELSE 0 END) AS delinquent_accounts,
       ROUND(100.0 * SUM(CASE WHEN PAY_0 > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS delinquency_rate_pct
FROM dbo.vw_credit_risk_clean
UNION ALL
SELECT 'August (PAY_2)' AS month_name, 
       SUM(CASE WHEN PAY_2 > 0 THEN 1 ELSE 0 END) AS delinquent_accounts,
       ROUND(100.0 * SUM(CASE WHEN PAY_2 > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS delinquency_rate_pct
FROM dbo.vw_credit_risk_clean
UNION ALL
SELECT 'July (PAY_3)' AS month_name, 
       SUM(CASE WHEN PAY_3 > 0 THEN 1 ELSE 0 END) AS delinquent_accounts,
       ROUND(100.0 * SUM(CASE WHEN PAY_3 > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS delinquency_rate_pct
FROM dbo.vw_credit_risk_clean
UNION ALL
SELECT 'June (PAY_4)' AS month_name, 
       SUM(CASE WHEN PAY_4 > 0 THEN 1 ELSE 0 END) AS delinquent_accounts,
       ROUND(100.0 * SUM(CASE WHEN PAY_4 > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS delinquency_rate_pct
FROM dbo.vw_credit_risk_clean
UNION ALL
SELECT 'May (PAY_5)' AS month_name, 
       SUM(CASE WHEN PAY_5 > 0 THEN 1 ELSE 0 END) AS delinquent_accounts,
       ROUND(100.0 * SUM(CASE WHEN PAY_5 > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS delinquency_rate_pct
FROM dbo.vw_credit_risk_clean
UNION ALL
SELECT 'April (PAY_6)' AS month_name, 
       SUM(CASE WHEN PAY_6 > 0 THEN 1 ELSE 0 END) AS delinquent_accounts,
       ROUND(100.0 * SUM(CASE WHEN PAY_6 > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS delinquency_rate_pct
FROM dbo.vw_credit_risk_clean;
GO

-- ----------------------------------------------------------------------------
-- 5. CREDIT LIMIT BANDING (EXPOSURE TIERS)
-- Business Question: Does granting higher credit limits correlate with lower default risk?
-- ----------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN LIMIT_BAL < 50000 THEN '1. Under 50K'
        WHEN LIMIT_BAL BETWEEN 50000 AND 99999 THEN '2. 50K - 100K'
        WHEN LIMIT_BAL BETWEEN 100000 AND 199999 THEN '3. 100K - 200K'
        WHEN LIMIT_BAL BETWEEN 200000 AND 349999 THEN '4. 200K - 350K'
        WHEN LIMIT_BAL BETWEEN 350000 AND 499999 THEN '5. 350K - 500K'
        ELSE '6. 500K+'
    END AS credit_limit_tier,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS portfolio_share_pct,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct,
    ROUND(AVG(CAST(BILL_AMT1 AS FLOAT)), 0) AS avg_bill_amt1
FROM dbo.vw_credit_risk_clean
GROUP BY 
    CASE 
        WHEN LIMIT_BAL < 50000 THEN '1. Under 50K'
        WHEN LIMIT_BAL BETWEEN 50000 AND 99999 THEN '2. 50K - 100K'
        WHEN LIMIT_BAL BETWEEN 100000 AND 199999 THEN '3. 100K - 200K'
        WHEN LIMIT_BAL BETWEEN 200000 AND 349999 THEN '4. 200K - 350K'
        WHEN LIMIT_BAL BETWEEN 350000 AND 499999 THEN '5. 350K - 500K'
        ELSE '6. 500K+'
    END
ORDER BY credit_limit_tier;
GO

-- ----------------------------------------------------------------------------
-- 6. PAYMENT-TO-BILL RATIO (BURDEN & PAYMENT COVERAGE)
-- Business Question: How does payment coverage of prior statement predict default?
-- Note: When previous bill <= 0, payment ratio is not constrained by debt.
-- ----------------------------------------------------------------------------
SELECT 
    payment_ratio_bucket,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS portfolio_share_pct,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct
FROM (
    SELECT 
        ID,
        default_payment_next_month,
        CASE 
            WHEN BILL_AMT2 <= 0 THEN 'No Bill / Credit Balance'
            WHEN PAY_AMT1 = 0 THEN 'Zero Payment (0%)'
            WHEN (1.0 * PAY_AMT1 / BILL_AMT2) < 0.20 THEN 'Under 20% (Partial)'
            WHEN (1.0 * PAY_AMT1 / BILL_AMT2) BETWEEN 0.20 AND 0.999 THEN '20% - 99% (Substantial)'
            ELSE '100%+ (Full / Overpaid)'
        END AS payment_ratio_bucket
    FROM dbo.vw_credit_risk_clean
) sub
GROUP BY payment_ratio_bucket
ORDER BY default_rate_pct DESC;
GO

-- ----------------------------------------------------------------------------
-- 7. REPEATED DELINQUENCY STREAK (MULTI-MONTH PERSISTENCE)
-- Business Question: What happens when a borrower has multiple delinquent months in 6 months?
-- ----------------------------------------------------------------------------
SELECT 
    delinquent_months_count,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS portfolio_share_pct,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS default_rate_pct
FROM (
    SELECT 
        ID,
        default_payment_next_month,
        (CASE WHEN PAY_0 > 0 THEN 1 ELSE 0 END +
         CASE WHEN PAY_2 > 0 THEN 1 ELSE 0 END +
         CASE WHEN PAY_3 > 0 THEN 1 ELSE 0 END +
         CASE WHEN PAY_4 > 0 THEN 1 ELSE 0 END +
         CASE WHEN PAY_5 > 0 THEN 1 ELSE 0 END +
         CASE WHEN PAY_6 > 0 THEN 1 ELSE 0 END) AS delinquent_months_count
    FROM dbo.vw_credit_risk_clean
) sub
GROUP BY delinquent_months_count
ORDER BY delinquent_months_count;
GO

-- ----------------------------------------------------------------------------
-- 8. COMPOSITE RISK SEGMENTATION MATRIX
-- Business Question: How can we segment the entire portfolio into actionable risk tiers
-- for credit line management, early collections, and automated underwriting?
-- ----------------------------------------------------------------------------
SELECT 
    risk_segment,
    COUNT(*) AS total_customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS portfolio_pct,
    SUM(CASE WHEN default_payment_next_month = 1 THEN 1 ELSE 0 END) AS default_count,
    ROUND(100.0 * AVG(CAST(default_payment_next_month AS FLOAT)), 2) AS segment_default_rate_pct,
    ROUND(AVG(CAST(LIMIT_BAL AS FLOAT)), 0) AS avg_limit_bal,
    ROUND(AVG(CAST(BILL_AMT1 AS FLOAT)), 0) AS avg_current_balance
FROM (
    SELECT 
        ID,
        LIMIT_BAL,
        BILL_AMT1,
        default_payment_next_month,
        CASE 
            WHEN PAY_0 >= 2 OR PAY_2 >= 2 THEN 'Tier 1 - Critical Risk (2+ Months Past Due)'
            WHEN PAY_0 = 1 OR PAY_2 = 1 THEN 'Tier 2 - Elevated Risk (30 Days Past Due)'
            WHEN LIMIT_BAL < 50000 AND (BILL_AMT1 * 1.0 / NULLIF(LIMIT_BAL, 0)) > 0.80 THEN 'Tier 3 - Stressed Revolvers (High Utilization)'
            WHEN PAY_0 <= 0 AND PAY_2 <= 0 AND LIMIT_BAL >= 150000 THEN 'Tier 4 - Prime / Low Risk'
            ELSE 'Tier 5 - Standard / Moderate Risk'
        END AS risk_segment
    FROM dbo.vw_credit_risk_clean
) seg
GROUP BY risk_segment
ORDER BY segment_default_rate_pct DESC;
GO
