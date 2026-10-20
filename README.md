# 💳 End-to-End Credit Risk Scoring & Delinquency Surveillance System

[![Python 3.10](https://img.shields.io/badge/Python-3.10-blue.svg)](https://www.python.org/)
[![SQL Server](https://img.shields.io/badge/Database-SQL%20Server-CC292B.svg)](https://www.microsoft.com/sql-server)
[![Model](https://img.shields.io/badge/Model-LightGBM%20%7C%20Logistic%20Regression-green.svg)](https://lightgbm.readthedocs.io/)
[![Power BI](https://img.shields.io/badge/BI-Power%20BI%20Desktop-F2C811.svg)](https://powerbi.microsoft.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

An enterprise-grade, portfolio-ready credit risk analytics project that simulates a bank's credit card portfolio surveillance system. It demonstrates data engineering in **Microsoft SQL Server**, statistical risk segmentation, predictive machine learning using **Logistic Regression** and **LightGBM**, regulatory fair-lending auditing, and executive business intelligence in **Power BI**.

---

## 📌 Executive Summary & Key Results

* **Portfolio Analyzed:** 30,000 active credit card accounts from the UCI Credit Card Clients dataset.
* **Target Objective:** Predict next-month payment delinquency (`default_payment_next_month`). Baseline portfolio default rate is **22.12%** (6,636 defaults vs. 23,364 non-defaults).
* **Champion Model:** **LightGBM GBDT** outclassed the baseline Logistic Regression:
  * **ROC-AUC:** `0.7808` vs. `0.7481` (baseline)
  * **KS Statistic (Separation Power):** `42.60%` (Peak separation captured in the top 31.4% highest-risk accounts; industry benchmark for strong rating models is >40%)
  * **PR-AUC (Average Precision):** `0.5584` (over 2.5x higher than random chance baseline of 22.12%)
  * **Brier Score (Calibration):** `0.1766`
* **Underwriting & Business Impact:**
  * Borrowers with a **2-month payment delay (`PAY_0 = 2`)** exhibit a **69.14% default rate** (more than 3x the baseline rate).
  * Segmenting accounts into **Tier 1 Critical Risk** isolates **57.80% default rate** across 18% of portfolio volume, capturing nearly 50% of all future default losses.
  * Re-calibrating decision threshold to `0.5631` maximizes the F1-score and limits expensive False Negatives.

---

## 🏛️ Domain Clarification: Credit Card Delinquency vs. Installment Loan Default

> **Important Interview Distinction:**
> * **Installment Loans (Personal, Auto, Mortgage):** Fixed monthly payment schedules with fixed amortization terms. A "default" typically indicates severe delinquency (90–120+ days past due) resulting in loan charge-off.
> * **Revolving Credit (Credit Cards):** Unsecured revolving debt with variable balances and minimum required payments. This project predicts **next-month 30+ day delinquency** (failure to pay the minimum balance due in October 2005).
> * **Limitations:** The dataset does not contain debt-to-income (DTI) ratio, employment duration, or credit bureau FICO scores. When presenting, describe it specifically as a **short-term behavioral delinquency scoring model**.

---

## 📂 Project Repository Structure

```
credit-score-analysis/
├── .gitignore                          # Standard git ignore rules
├── requirements.txt                    # Python environment dependencies
├── README.md                           # Comprehensive documentation & results
├── default of credit card clients.csv  # Raw source data (UCI dataset)
│
├── sql/                                # Production SQL Server Scripts
│   ├── 01_schema_setup.sql             # Database & schema verification
│   ├── 02_data_quality_validation.sql  # Duplicates, ranges, anomalies & clean view
│   └── 03_business_risk_analysis.sql   # 8 core SQL portfolio surveillance queries
│
├── src/                                # Modular Python ML Pipeline
│   └── credit_risk_pipeline.py         # End-to-end ingestion, FE, training & export
│
├── data/                               # Processed & Scored Datasets
│   └── credit_risk_scored_portfolio.csv# 30,000 customers scored with FICO & PD
│
├── reports/                            # Performance Reports & Visual Artifacts
│   ├── model_metrics_summary.json      # Structured JSON metrics
│   └── figures/                        # High-resolution 300 DPI evaluation figures
│       ├── 01_roc_curves.png
│       ├── 02_precision_recall_curves.png
│       ├── 03_confusion_matrices.png
│       ├── 04_feature_importance.png
│       ├── 05_calibration_curves.png
│       ├── 06_ks_statistic_chart.png
│       ├── 07_portfolio_risk_segments.png
│       └── 08_fairness_disparate_impact.png
│
└── power_bi/                           # Power BI Analytics Assets
    ├── Credit_Risk_Dashboard_Guide.md  # 3-Page dashboard implementation blueprint
    ├── Credit_Risk_DAX_Measures.dax    # Ready-to-use DAX measure formulas
    └── dashboard_mockup.html           # Interactive HTML5/Chart.js visual dashboard
```

---

## ⚙️ Technical Architecture & Pipeline

```
[Raw CSV / Excel]
       │
       ▼
[Microsoft SQL Server (CreditRiskDB)]
       ├── 01: Data Quality Audit (Zero duplicates, audit of negative bill balances)
       ├── 02: Standardization View (dbo.vw_credit_risk_clean)
       └── 03: Risk Segmentation Queries (Delinquency cascade, utilization, limit tiers)
       │
       ▼
[Python ML Pipeline (credit_risk_pipeline.py)]
       ├── SQL Server Direct pyodbc Connection
       ├── Feature Engineering (Utilization ratios, debt growth velocity, delinquency persistence)
       ├── Stratified 80/20 Train/Test Partitioning (Zero leakage)
       ├── Model Training: Logistic Regression vs. LightGBM GBDT
       ├── Risk Metrics Evaluation (ROC-AUC, PR-AUC, KS Statistic, Brier Score)
       ├── FICO-Scale Credit Score Generation (300 - 850)
       └── Scored Portfolio Export (credit_risk_scored_portfolio.csv)
       │
       ▼
[Power BI Executive Dashboard]
       ├── Page 1: Portfolio Executive Overview & Delinquency Surveillance
       ├── Page 2: Customer Behavioral Risk & Delinquency Profiling
       └── Page 3: Model Performance, Credit Scores & Fair Lending Parity
```

---

## 📊 Model Evaluation & Benchmark Summary

| Evaluation Metric | Baseline Logistic Regression | Champion LightGBM Classifier | Business & Modeling Interpretation |
| :--- | :---: | :---: | :--- |
| **ROC-AUC Score** | `0.7481` | **`0.7808`** | Measures overall discriminative ranking power across all cutoffs. |
| **PR-AUC (Avg Precision)** | `0.4979` | **`0.5584`** | Primary metric for class-imbalanced credit datasets (baseline is 0.2212). |
| **KS Statistic** | `39.14%` | **`42.60%`** | Measures maximum vertical distance between cumulative good vs bad distributions. Strong industry separation. |
| **Brier Score** | `0.1934` | **`0.1766`** | Evaluates probability calibration (lower is better; closer to true frequencies). |
| **Optimal Cutoff** | `0.5000` | **`0.5631`** | Cost-tuned threshold optimizing F1 balance between missed defaults and false alarms. |

---

## 🔍 Key Data Insights & Underwriting Takeaways

1. **Repayment Status is King (`PAY_0`):**
   * Accounts with `PAY_0 <= 0` (paid full or revolving minimum) have default rates under `13.5%`.
   * At `PAY_0 = 1` (30 days late), default rate jumps to **`33.95%`**.
   * At `PAY_0 = 2` (60 days late), default rate jumps to **`69.14%`**.
2. **Negative Statement Balances are Valid Business Credits:**
   * 590 accounts have negative `BILL_AMT1` balances (down to -NT\$165,580). These represent account credits, returns, or overpayments—not corrupt data. No records exhibited negative payment amounts.
3. **Credit Limit Inversion:**
   * Borrowers with credit limits < NT\$50,000 exhibit a **`36.07%`** default rate, whereas accounts with limits > NT\$500,000 exhibit an **`11.21%`** default rate.
4. **Fair Lending & Parity Audit:**
   * Male cardholders have an observed default rate of `24.17%` (approval rate `76.5%`), while females have `20.78%` (approval rate `80.8%`). Model approval decisions track underlying risk without disparate demographic impact.

---

## 🚀 How to Run & Reproduce

### 1. Database Setup (SQL Server)
1. Open SSMS and ensure `CreditRiskDB` is selected.
2. Execute in sequence:
   - `sql/01_schema_setup.sql`
   - `sql/02_data_quality_validation.sql` (Creates view `dbo.vw_credit_risk_clean`)
   - `sql/03_business_risk_analysis.sql`

### 2. Python Machine Learning Pipeline
1. Clone the repository and install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
2. Run the end-to-end Python pipeline:
   ```bash
   python src/credit_risk_pipeline.py
   ```
3. Generated charts will be saved to `reports/figures/` and the scored portfolio exported to `data/credit_risk_scored_portfolio.csv`.

### 3. Power BI Dashboard & Visual Mockup
* **Interactive HTML Mockup:** Open `power_bi/dashboard_mockup.html` directly in any web browser to explore interactive charts, KPI metrics, and segmentation tables.
* **Power BI Desktop:** Follow the step-by-step setup in `power_bi/Credit_Risk_Dashboard_Guide.md` and import `power_bi/Credit_Risk_DAX_Measures.dax`.

---

## 📜 License & Acknowledgments
* Dataset: [UCI Machine Learning Repository - Default of Credit Card Clients Dataset](https://archive.ics.uci.edu/dataset/350/default+of+credit+card+clients) (Yeh, I-Cheng, 2009).
* Project developed for credit risk analytics portfolio demonstrations and interview preparation.
