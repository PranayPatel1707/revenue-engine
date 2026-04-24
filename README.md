# Revenue Engine
### End-to-End Customer Churn & Lifetime Value Analytics

![Python](https://img.shields.io/badge/Python-3.12-blue)
![SQL](https://img.shields.io/badge/SQL-SQLite-lightgrey)
![XGBoost](https://img.shields.io/badge/Model-XGBoost-orange)
![Tableau](https://img.shields.io/badge/Dashboard-Tableau%20Public-blue)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen)

---

## Project Overview

Revenue Engine is an end-to-end churn analytics system built on IBM Telco Customer data (7,043 customers). The project goes beyond standard churn prediction by combining SQL-first feature engineering, unsupervised customer segmentation, survival analysis, and a CLV-weighted retention ROI framework — translating model outputs into concrete revenue decisions.

**The business problem:** A telecom company is losing 1 in 4 customers, with the bleeding concentrated among new, high-paying, month-to-month subscribers. These customers have the highest future value but the lowest commitment. The goal is to identify who is leaving, when they leave, and how much it costs — then quantify the ROI of fixing it.

---

## Key Results

| Metric | Value |
|---|---|
| Overall churn rate | 26.5% (1,869 / 7,043 customers) |
| XGBoost ROC-AUC | 0.8574 vs LR baseline 0.8534 |
| Churned recall at threshold 0.35 | 96.3% |
| Total annual revenue at risk | $3.95M |
| Retention net ROI | $952K on $232K investment |
| Overall ROI multiple | 5.1x |
| High-Value Defector median survival | 25 months |

---

## Dashboard

🔗 **[View Live Tableau Dashboard](https://public.tableau.com/app/profile/pranay.patel4579/viz/RevenueEngine/RevenueEngine)**

![Dashboard Preview](reports/dashboard_preview.png)

---

## Project Structure

```
revenue-engine/
│
├── data/
│   ├── WA_Fn-UseC_-Telco-Customer-Churn.csv   # Raw IBM Telco dataset
│   ├── feature_store.csv                        # Engineered features (7,043 × 44)
│   ├── cluster_summary.csv                      # Segment-level summary
│   ├── retention_roi.csv                        # ROI framework results
│   └── top_priority_customers.csv               # Top 300 retention targets
│
├── notebooks/
│   ├── 01_sql_feature_store.ipynb              # Phase 1: SQL feature engineering
│   ├── 02_eda_cohort_analysis.ipynb            # Phase 2: EDA & cohort analysis
│   ├── 03_customer_segmentation.ipynb          # Phase 3: K-Means clustering
│   ├── 04_churn_model.ipynb                    # Phase 4: XGBoost + survival analysis
│   └── 05_business_impact.ipynb               # Phase 5: CLV & retention ROI
│
├── sql/
│   ├── 01_feature_store.sql                    # Master feature store query
│   ├── 02_cohort_analysis.sql                  # Cohort revenue risk analysis
│   └── 03_window_functions.sql                 # Advanced window functions showcase
│
├── models/
│   └── xgb_churn_model.pkl                     # Trained XGBoost model
│
├── reports/
│   ├── fig01_churn_overview.png
│   ├── fig02_churn_by_contract.png
│   ├── fig03_churn_by_tenure.png
│   ├── fig04_churn_by_charge_tier.png
│   ├── fig05_cohort_retention_heatmap.png
│   ├── fig06_revenue_at_risk_by_cohort.png
│   ├── fig07_clv_distribution.png
│   ├── fig08_elbow_silhouette.png
│   ├── fig09_cluster_pca.png
│   ├── fig10_cluster_bubble.png
│   ├── fig11_model_performance.png
│   ├── fig12_shap_importance.png
│   ├── fig13_shap_summary.png
│   ├── fig14_survival_curves.png
│   └── fig15_retention_strategy.png
│
├── dashboard/
│   └── revenue_engine.twbx                     # Tableau workbook
│
├── .gitignore
├── requirements.txt
└── README.md
```

---

## Technical Stack

| Layer | Tools |
|---|---|
| Language | Python 3.12 |
| Database | SQLite |
| SQL | CTEs, Window Functions, Cohort Analysis |
| ML — Classification | XGBoost, Logistic Regression |
| ML — Clustering | K-Means (scikit-learn) |
| ML — Survival | Kaplan-Meier (lifelines) |
| Explainability | SHAP |
| Visualization | Matplotlib, Seaborn |
| Dashboard | Tableau Public |
| Environment | venv |

---

## Phase Breakdown

### Phase 1 — SQL Feature Store
Built the entire analytical foundation in SQL before any Python modeling. The feature store uses chained CTEs, window functions (RANK, NTILE, LAG, LEAD, AVG OVER, running totals), cohort logic, and business encoding to engineer 32 features from 21 raw columns.

Key SQL concepts demonstrated:
- Multi-CTE pipelines with intermediate transformations
- RANK vs DENSE_RANK vs ROW_NUMBER — when to use each
- PARTITION BY for group-level benchmarking without collapsing rows
- NTILE for global spend percentile assignment
- LAG/LEAD for sequential value comparison within contract groups

### Phase 2 — EDA & Cohort Analysis
Translated SQL findings into 7 business-focused visualizations. The cohort retention heatmap (churn rate by cohort × contract type) is the signature visual of this phase — immediately showing where retention intervention is most urgent.

Key findings:
- 51.4% churn rate for Cohort 1 Month-to-month customers
- Two-year contracts show 0% churn in Cohorts 1 and 2
- Churned customers have 2× the CLV of retained customers ($3,828 vs $1,861)
- Premium customers generate $865K in annual revenue at risk

### Phase 3 — Customer Segmentation
K-Means clustering (k=4, selected by silhouette score) on 12 behavioral features produced four distinct customer personas:

| Segment | Size | Churn Rate | Avg CLV | Priority |
|---|---|---|---|---|
| High-Value Defectors | 2,688 | 48.3% | $4,368 | 🔴 Critical |
| Premium Loyalists | 1,844 | 14.2% | $1,136 | 🟡 Monitor |
| Fence Sitters | 682 | 24.9% | $1,530 | 🟡 Engage |
| Loyal Budgeters | 1,829 | 7.7% | $1,041 | 🟢 Stable |

### Phase 4 — Churn Prediction Model
XGBoost trained with class weight adjustment (`scale_pos_weight`) to handle 73.5/26.5 class imbalance. Threshold tuned to 0.35 to maximize recall — missing a churner costs far more than a false alarm.

| Metric | Logistic Regression | XGBoost (t=0.35) |
|---|---|---|
| ROC-AUC | 0.8534 | 0.8574 |
| Churned Recall | 51% | 96.3% |
| Churned Precision | 68% | 39.2% |

**Top SHAP features:** Contract, contract_risk_score, tenure, OnlineSecurity, charge_vs_cohort_avg

**Survival analysis (Kaplan-Meier):**
- Month-to-month median survival: 35 months
- High-Value Defectors median survival: 25 months
- One-year and Two-year contracts: never reach 50% churn within observed window

### Phase 5 — Business Impact & CLV Analysis
Translated model outputs into revenue figures and an actionable retention ROI framework.

| Segment | Annual Loss | Intervention Cost | Revenue Saved | Net ROI | Multiple |
|---|---|---|---|---|---|
| High-Value Defectors | $2.41M | $130K | $723K | $593K | 5.6x |
| Premium Loyalists | $1.13M | $51K | $340K | $289K | 6.7x |
| Fence Sitters | $208K | $21K | $63K | $42K | 3.0x |
| Loyal Budgeters | $195K | $30K | $59K | $28K | 1.9x |

**Assumptions:** $50 intervention cost per customer, 30% success rate (telecom industry benchmark)

CLV-weighted retention priority scores assigned to all 7,043 customers — enabling the retention team to work top-down by urgency rather than segment alone.

---

## Key Visualizations

### Cohort Retention Heatmap
![Cohort Heatmap](reports/fig05_cohort_retention_heatmap.png)

### Customer Segment Bubble Chart
![Segment Bubble](reports/fig10_cluster_bubble.png)

### SHAP Feature Importance
![SHAP](reports/fig12_shap_importance.png)

### Survival Curves
![Survival](reports/fig14_survival_curves.png)

### Retention Strategy
![Retention](reports/fig15_retention_strategy.png)

---

## Setup & Reproduction

```bash
# Clone the repository
git clone https://github.com/PranayPatel1707/revenue-engine.git
cd revenue-engine

# Create virtual environment
python -m venv revenue-engine-env
revenue-engine-env\Scripts\activate      # Windows
source revenue-engine-env/bin/activate   # Mac/Linux

# Install dependencies
pip install -r requirements.txt

# Run notebooks in order
# 1. notebooks/01_sql_feature_store.ipynb
# 2. notebooks/02_eda_cohort_analysis.ipynb
# 3. notebooks/03_customer_segmentation.ipynb
# 4. notebooks/04_churn_model.ipynb
# 5. notebooks/05_business_impact.ipynb
```

**Note:** Download the raw dataset from [Kaggle — IBM Telco Customer Churn](https://www.kaggle.com/datasets/blastchar/telco-customer-churn) and place it in the `data/` folder before running notebooks.

---

## Dataset

**Source:** IBM Telco Customer Churn (via Kaggle)
**Rows:** 7,043 customers
**Raw features:** 21 columns
**Engineered features:** 44 columns after Phase 1-5 processing

---

## Author

**Pranay Patel**
[LinkedIn](https://linkedin.com/in/pranay-patel-102b4220b) · [GitHub](https://github.com/PranayPatel1707)