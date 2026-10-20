# Power BI Credit Risk Analytics & Portfolio Surveillance Dashboard
**Complete Architecture, Visual Hierarchy, Data Modeling & Implementation Guide**

---

## 1. Executive Dashboard Architecture

The dashboard is structured into **three cohesive, high-impact reporting pages** designed to address executive risk committees, credit underwriters, and model risk auditors:

```
[Power BI Dashboard: Credit Risk Intelligence]
 │
 ├── Page 1: Portfolio Executive Overview & Delinquency Surveillance
 │    ├── Executive KPI Ribbon (Exposure, Delinquency Rate, Avg Score, Loss Risk)
 │    ├── Monthly Delinquency Escalation (April - September 2005 Area Chart)
 │    ├── Credit Exposure vs. Default Rate by Balance Tier (Bar & Line Combo)
 │    └── Interactive Slicers: Gender, Education, Age Group, Marital Status
 │
 ├── Page 2: Customer Behavioral Risk & Delinquency Profiling
 │    ├── Repayment Status Matrix (PAY_0 to PAY_6 Heatmap)
 │    ├── Credit Utilization vs. Default Rate Scatter/Distribution
 │    ├── Payment-to-Bill Burden Analysis (Zero Pay vs Full Pay)
 │    └── Delinquency Persistence Histogram (0 to 6 Delinquent Months)
 │
 └── Page 3: Machine Learning Model Performance & Fair Lending Monitor
      ├── Model Performance Cards (AUC: 0.7808, KS: 42.6%, PR-AUC: 0.5584)
      ├── Credit Risk Score Distribution (FICO-scale 300 to 850)
      ├── Underwriting Policy Recommendations (Auto-Approve, Review, Decline Donut)
      └── Fair Lending Parity Monitor (Approval vs Default Rate by Demographics)
```

---

## 2. Step-by-Step Power BI Setup Instructions

### Step 1: Ingesting the Scored Dataset
1. Open **Power BI Desktop**.
2. Click **Get Data** > **Text/CSV**.
3. Select `data/credit_risk_scored_portfolio.csv` located inside your project folder:
   `c:\Users\abhir\Desktop\credit-score-analysis\data\credit_risk_scored_portfolio.csv`
4. In the Power Query preview window:
   - Verify `ID` is set to `Whole Number`.
   - Verify `credit_risk_score` is `Whole Number`.
   - Verify `predicted_default_prob` is `Decimal Number`.
   - Verify `LIMIT_BAL`, `BILL_AMT1..6`, `PAY_AMT1..6` are `Fixed decimal number` (Currency) or `Whole Number`.
5. Click **Close & Apply**.

### Step 2: Creating a Dedicated Measures Table
For professional organization, keep all DAX calculations in a dedicated table:
1. Under the **Modeling** ribbon, click **New Table**.
2. Type:
   ```dax
   _Measures = ROW("Description", "Credit Risk Analytics KPI Measure Store")
   ```
3. Copy and paste each measure from `power_bi/Credit_Risk_DAX_Measures.dax` into this table.
4. Format:
   - `Portfolio Default Rate` -> Format as **Percentage (2 decimal places)**.
   - `Average Credit Risk Score` -> Format as **Whole Number (0 decimals)**.
   - `Total Credit Exposure` -> Format as **Currency / Whole Number**.

---

## 3. Visual Layout Specifications

### Page 1: Portfolio Executive Overview & Delinquency Surveillance
* **Top KPI Cards (4 Cards side-by-side):**
  1. `Total Credit Exposure` (Display as $5.02B NTD)
  2. `Total Customers` (30,000)
  3. `Portfolio Default Rate` (22.12%) with dynamic conditional alert color
  4. `Average Credit Score` (728 / 850)
* **Visual 1 (Area / Line Chart - Delinquency Trend):**
  - X-Axis: Month (April 2005 to September 2005)
  - Y-Axis: `Delinquency Rate (%)`
  - Insight: Demonstrates portfolio risk escalating from 10.26% in April to 22.73% in September.
* **Visual 2 (Clustered Column & Line Chart):**
  - X-Axis: `credit_limit_tier` (Under 50K, 50K-100K, 100K-200K, 200K-350K, 350K-500K, 500K+)
  - Column Y-Axis: `Total Customers`
  - Line Y-Axis: `Portfolio Default Rate`
  - Insight: Visualizes the inverse relationship between credit limit and default probability.
* **Slicers (Top Right):**
  - `sex_label`, `education_label`, `age_group`, `marriage_label`.

### Page 2: Customer Behavioral Risk & Delinquency Profiling
* **Visual 1 (Bar Chart - Repayment Delinquency Cascade):**
  - Y-Axis: `delinquency_tier` (No consumption, Paid in full, Minimum paid, 1-Month, 2-Month, 3+ Month)
  - X-Axis: `Portfolio Default Rate`
  - Insight: Illustrates the threshold effect where 2-month delinquency increases default probability to 69.14%.
* **Visual 2 (Column Chart - Delinquency Persistence):**
  - X-Axis: `DELINQUENT_MONTHS_COUNT` (0 to 6 months)
  - Y-Axis: `Portfolio Default Rate`
  - Insight: Borrowers with 0 delayed months have an 11.7% default rate; those with 6 months jump to 70.3%.
* **Visual 3 (Donut Chart - Payment Coverage):**
  - Legend: `payment_ratio_bucket` (Zero Pay, Under 20%, 20-99%, 100%+)
  - Values: `Total Customers`

### Page 3: Machine Learning Model Performance & Fair Lending Monitor
* **Top Metric Badges:**
  - `Model AUC: 0.7808` | `Separation (KS): 42.60%` | `Optimal Cutoff: 0.56`
* **Visual 1 (Histogram / Column Chart - Credit Score Distribution):**
  - X-Axis: `credit_risk_score` (binned in 25-point increments from 300 to 850)
  - Y-Axis: `Total Customers`
  - Color Legend: `default_status` (Red for Default, Blue for Non-Default)
* **Visual 2 (Donut Chart - Actionable Underwriting Policy):**
  - Legend: `underwriting_action`
  - Values: `Total Customers`
  - Segments: Auto-Approve (42.4%), Standard Review (31.7%), Restricted Line (18.1%), Decline (7.8%).
* **Visual 3 (Clustered Bar Chart - Fair Lending Parity):**
  - Categories: `sex_label` and `age_group`
  - Metrics: `Approval Rate (%)` vs `Observed Default Rate (%)`
  - Regulatory Insight: Confirms that approval rates track risk differentials without disparate impact.
