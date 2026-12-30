# OTT Subscription Platform — Customer Churn & Retention Analytics (Excel, SQL, Power BI)

![Excel](https://img.shields.io/badge/Excel_Power_Query-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)
![SQL Server](https://img.shields.io/badge/Microsoft_SQL_Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-0F172A?style=for-the-badge&logo=powerbi&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-0D9488?style=for-the-badge)

## 1. Executive Summary & Business Objective
This end-to-end Business Analytics capstone investigates customer attrition, upgrade behavior, and profitability for a subscription-based OTT platform across **4,000 deduplicated subscribers** and **5 relational tables** (`Customers`, `Subscription`, `Usage`, `Support`, `Churn`), evaluated at a fixed snapshot date of **1 January 2024**.

Of 4,000 customers, **1,961 (49.02%) have churned**, tying up **₹48.77M (48.5%)** of the **₹100.64M** total revenue generated. Rather than assuming churn drivers from raw counts, every hypothesis was tested using **chi-square significance tests (α = 0.05)**—revealing that existing usage, support, payment, city, and tenure fields do **not** significantly separate churners from retained users, while uncovering critical source-data flaws and three directional signals for controlled A/B pilots.

---

## 2. End-to-End 5-Phase Workflow

| Phase | Tool / Deliverable | Key Work Completed |
| :--- | :--- | :--- |
| **Phase 1: Mini BRD** | `Phase1_Mini_BRD.docx` | Defined churn, High-Value criteria (revenue >75th pct, Premium/Standard, ≥15 watch hrs/wk, ≥6 mo tenure), KPI dictionary, 6 stakeholders, and 10 business questions. |
| **Phase 2: Excel Modeling** | `Phase2_OTT_Analysis.xlsx` | Deduplicated and merged 5 raw sheets in **Power Query** into one master table; engineered tenure, engagement, complaint, active, and risk columns; built 5 pivot tables & dashboard. |
| **Phase 3: SQL Analytics** | `Phase3_OTT_Churn_Analysis.sql` | Created clean deduplicated tables in **MS-SQL Server**; wrote 10 analytical T-SQL queries using `RANK()`, CTEs, `DATEDIFF`, `CASE` risk scoring, silent-churn detection, and a master analytical view. |
| **Phase 4: Power BI** | `Phase4_OTT_Analysis_Dashboard.pbix` | Built a 5-table relational model on `CustomerID`, **7 mandatory DAX measures**, and **5 interactive pages** (Executive Overview, Churn Investigation with drill-through, Upgrade Behavior, Revenue & Value, Support & Experience). |
| **Phase 5: Strategy Report** | `Phase5_Insights_and_Recommendations_Report.docx` | Conducted chi-square validation across all churn hypotheses, reconciled KPIs across all tools, designed holdout-group retention pilots, and built a 90-day implementation roadmap. |

---

## 3. Data Quality Audit & Governance Fixes

| Data Quality Issue | Scope | Resolution |
| :--- | :--- | :--- |
| **Exact Duplicate Rows** | 2× in Customers/Subscription/Usage/Support; ~3× in Churn | Removed via `SELECT DISTINCT` (SQL) and Remove Duplicates (Power Query). Prevented a 191,520-row Cartesian explosion. |
| **Invalid Upgrade Acceptances** | 989 customers marked `UpgradeAccepted = Yes` without an offer | Excluded from acceptance denominator; corrected Upgrade Acceptance Rate from **101.4% → 51.93%**. |
| **Post-Snapshot Join Dates** | 349 customers with `JoinDate > 2024-01-01` | Left tenure blank; restricted tenure analysis to 3,651 valid records. |
| **Churn Before Join Date** | 324 customers with `ChurnDate < JoinDate` | Flagged for source-system remediation; retained in churn counts via `Status`. |

---

## 4. Verified Key Metrics & Statistical Findings

| Metric | Verified Value | Key Takeaway |
| :--- | :--- | :--- |
| **Customers Analyzed** | **4,000** | Snapshot date: 1 Jan 2024 across 6 Indian metro cities. |
| **Cumulative Churn Rate** | **49.02% (1,961)** | Steady at 151–178 churn events/month through 2023. |
| **Total Revenue / Churned Rev** | **₹100.64M / ₹48.77M** | ARPU is **₹25,161**; Top 10 customers represent just 0.5% (broad base). |
| **Upgrade Acceptance Rate** | **51.93% (1,038 / 1,999)** | Highest in Premium (54.3%); 617 active Basic/Standard users never offered. |
| **Active / 7-Day Engaged** | **49.8% (1,993) / 13.2% (529)** | Avg watch time: **20.57 hrs/week**; avg rating: **3.75 / 5.0**. |
| **High-Risk Watch List** | **470 (11.8%)** | Score ≥3 churns at 50.9% vs. 48.7% Low-Risk (p = 0.70). |

### Hypothesis Testing Summary (Chi-Square Tests)
* **No Proven Drivers in Existing Fields:** Watch hours (p = 0.72), support tickets (p = 0.81), complaint flag (p = 0.86), payment method (p = 0.82), city (p = 0.83), and tenure (p = 0.59) all show flat churn between **47% and 51%**.
* **Three Directional Signals for Pilots:**
  1. **Recent Login (≤ 7 days):** **45.4%** churn vs. ~49.5% for 8+ days (p = 0.079).
  2. **Premium Subscription Tier:** **46.7%** churn vs. 50.5% Basic / 50.2% Standard (p = 0.086), generating the highest total revenue (**₹35.47M**, 35.2%).
  3. **Low Ratings (≤ 3):** **51.4%** churn vs. 47.9% for ratings >4 (p = 0.26).

---

## 5. Actionable Recommendations & 90-Day Roadmap
1. **Fix Data Capture & Add Exit Surveys (Days 1–30):** Deduplicate at source, block invalid upgrade flags, validate dates, and introduce a mandatory cancellation-reason survey.
2. **Pilot a Login-Recency Nudge (Days 31–60):** Test personalized content reminders on **1,750 active users** who haven't logged in within 7 days.
3. **Pilot Standard-to-Premium Migration (Days 31–60):** Run a randomized offer test on active Standard subscribers to measure true retention lift.
4. **Low-Rating Service Recovery (Days 31–60):** Reach out to **415 active users** with ratings ≤ 3 using a short feedback survey and recovery offer.
5. **Retarget Upgrade Pool with Holdouts (Days 31–90):** Target **617 never-offered** and **480 declined** active users; evaluate every pilot against a randomized control group (~1,600/arm to detect a 5-point lift).

---

## 6. How to Explore This Repository
1. **Executive Summary:** Open `OTT_Customer_Churn_Analysis_Capstone.pptx` or `Phase5_Insights_and_Recommendations_Report.docx`.
2. **Business Requirements:** Review `Phase1_Mini_BRD.docx` for KPI definitions and stakeholder alignment.
3. **SQL Reproducibility:** Import `OTT_Subscription_Capstone_Data.xlsx` sheets into MS-SQL Server and run `Phase3_OTT_Churn_Analysis.sql`.
4. **Interactive Visuals:** Open `Phase4_OTT_Analysis_Dashboard.pbix` in Power BI Desktop or `Phase2_OTT_Analysis.xlsx` in Microsoft Excel.

---

## Author
**Aadya Bharadwaj** — [GitHub Profile](https://github.com/aadyabharadwaj)
