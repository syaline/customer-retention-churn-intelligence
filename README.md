# Customer Retention & Churn Intelligence

An end-to-end customer analytics project using the Brazilian E-Commerce Public Dataset by Olist. The project builds a reproducible analytical pipeline with Python, SQL and DuckDB, develops RFM customer segments and cohort-retention analysis, evaluates statistical associations and predictive models, and delivers an interactive four-page Power BI report.

> **Analytical distinction:** “Churn” is treated as observed inactivity within a defined 90-day outcome window, not confirmed cancellation or permanent customer loss.

## Project at a glance

| Area | Implementation |
|---|---|
| Business domain | Brazilian e-commerce customer retention |
| Data source | Olist Brazilian E-Commerce Public Dataset |
| Data engineering | Python, SQL, DuckDB |
| Customer analytics | RFM segmentation, cohort retention, inactivity labelling |
| Statistics | Mann–Whitney U, Benjamini–Hochberg adjustment, rank-biserial effect size |
| Predictive modelling | Majority-class baseline, Logistic Regression, Random Forest |
| Reporting | Power BI Service, HTML Content visuals, native Power BI visuals |
| Currency | Brazilian real (R$) |

## Business problem

E-commerce businesses need to understand how customers differ in purchasing behaviour, identify segments that may warrant different retention strategies, and assess whether historical transaction patterns can help distinguish customers who make another purchase.

This project addresses that problem through a sequence of descriptive, statistical and predictive analyses. It also translates the findings into a segment-level retention prioritisation framework.

## Key findings

### Business and customer base

- **96,478** delivered orders.
- **93,358** unique customers in the RFM population.
- **R$15,419,773.75** delivered gross revenue, defined as item value plus freight.
- **R$159.83** delivered average order value (gross revenue divided by delivered orders).

### RFM segmentation

The 12-month RFM lookback covers **1 September 2017 to 31 August 2018**, with a reference date of **1 September 2018**.

| Segment | Customers | Customer share | Lookback monetary contribution |
|---|---:|---:|---:|
| Hibernating | 37,080 | 39.72% | 22.09% |
| Potential Loyalists | 36,300 | 38.88% | 50.10% |
| Needs Attention | 18,184 | 19.48% | 23.15% |
| Champions | 899 | 0.96% | 2.66% |
| Loyal Customers | 586 | 0.63% | 1.25% |
| At Risk | 309 | 0.33% | 0.76% |

Monetary contribution is historical 12-month lookback value, not forecast revenue or measured campaign impact. Segment labels are project-specific descriptive classifications.

### 90-day repeat-purchase modelling

The modelling population contains **75,387 customers** with at least one delivered order on or before **31 May 2018**. The outcome window is **1 June to 29 August 2018**. There were **419 repeat purchasers** (approximately **0.56%**).

| Model | Accuracy | Precision | Recall | ROC-AUC | Average Precision |
|---|---:|---:|---:|---:|---:|
| Majority-class baseline | 99.44% | — | 0.00% | — | 0.0056 |
| Logistic Regression | 57.86% | 0.68% | 51.19% | 0.5684 | 0.0253 |
| Random Forest | 91.94% | 0.44% | 5.95% | 0.4661 | 0.0073 |

Logistic Regression was the most promising of the tested models by recall and Average Precision, but its precision was only 0.68%. **The model is not deployment-ready.** Accuracy alone is misleading under the severe class imbalance.

## Analytical workflow

1. **Data audit and business framing** — inspect source tables, grain, data quality and business definitions.
2. **Database staging and core model** — load source CSVs into DuckDB, standardise data and build an order-level core model while avoiding one-to-many join fan-out.
3. **Customer feature engineering and RFM** — calculate customer recency, frequency and monetary value; score with tie-aware percentile ranks; assign rule-based segments.
4. **Cohort retention and inactivity labelling** — calculate calendar-month cohort activity and define a 90-day observed inactivity outcome.
5. **Statistical analysis and predictive modelling** — compare historical feature distributions and evaluate baseline, Logistic Regression and Random Forest models without using post-cutoff information as predictors.
6. **Retention prioritisation** — translate segment evidence into proposed retention actions and measurable KPIs.
7. **Power BI reporting and QA** — prepare aggregated reporting tables and build a four-page interactive report.

## Methodological safeguards

- Eligible purchases are delivered orders.
- Customer identity for repeat-purchase analysis uses `customer_unique_id`; `customer_id` is the order-associated identifier.
- Gross order value is item value plus freight; payment value is maintained separately.
- One-to-many item and payment data are aggregated separately before joining to avoid revenue inflation.
- RFM uses a 12-month lookback ending 31 August 2018.
- Predictive features are restricted to information available on or before 31 May 2018. The September 2018 RFM snapshot is not used as a predictor.
- The 90-day target measures observed repeat purchase/inactivity, not permanent churn.
- Statistical associations and feature importance are not interpreted as causal effects.
- Campaign effectiveness and ROI cannot be calculated from this dataset because campaign exposure, cost and control-group data are unavailable.

## Project visuals

### Power BI report preview

The following pages are exported from the completed Power BI Service report.

| Page 1 — Cover | Page 2 — Executive Overview |
|---|---|
| ![Power BI cover](powerbi/screenshots/page-01.png) | ![Executive overview](powerbi/screenshots/page-02.png) |

| Page 3 — Customer Retention | Page 4 — Retention Strategy |
|---|---|
| ![Customer retention](powerbi/screenshots/page-03.png) | ![Retention strategy](powerbi/screenshots/page-04.png) |

The complete four-page report is also available as [a PDF preview](powerbi/report-preview.pdf).

### Selected analytical outputs

![Customer segment distribution](outputs/figures/customer_segment_distribution.png)

![Cohort retention heatmap](outputs/figures/cohort_retention_heatmap.png)

![Precision-recall curves](outputs/figures/precision_recall_curves.png)

## Repository structure

```text
customer-retention-churn-intelligence/
├── docs/                         # Six methodology and analysis guides
├── notebooks/                    # Six analysis notebooks (outputs cleared)
├── outputs/
│   ├── figures/                  # Analytical charts
│   └── tables/                   # Aggregate and QA summary CSVs
├── powerbi/
│   ├── screenshots/              # Four exported report pages
│   ├── report-preview.pdf        # Four-page Power BI report preview
│   └── measures_reference.md     # Measure groups and aggregation guidance
├── sql/                          # Ten ordered DuckDB SQL scripts
├── src/                          # Three Python pipeline scripts
├── DATA_SOURCE.md                # Dataset source and attribution
├── requirements.txt
├── .gitignore
└── README.md
```

Raw source CSVs, customer-level exports, local database files, the Power BI authoring file, and report implementation details are intentionally excluded from this public repository.

## Getting started

### 1. Obtain the source dataset

Follow [`DATA_SOURCE.md`](DATA_SOURCE.md) to access the original Olist dataset from Kaggle and review its attribution and licence terms. Place the downloaded source CSVs in the expected local data directory described by the project configuration. The data itself is not included in this repository.

### 2. Create a Python environment and install dependencies

macOS / Linux:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install -r requirements.txt
```

Windows PowerShell:

```powershell
python -m venv .venv
.venv\\Scripts\\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

### 3. Build the analytical database

From the repository root, run:

```bash
python src/build_database.py
```

This builds the local DuckDB database and executes the SQL transformation pipeline.

### 4. Generate the Power BI reporting workbook

Run:

```bash
python src/export_dashboard_data.py
```

This generates the aggregated reporting workbook locally. The workbook and the Power BI semantic model are not published in this repository.

### 5. Explore the notebooks

Open the notebooks in Jupyter and follow their numbered sequence. They are committed without saved cell outputs; run them locally after obtaining the source data and building the required database.

## Power BI report

The report was authored in Power BI Service and contains four pages:

1. **Cover** — project introduction and headline metrics.
2. **Executive Overview** — delivered revenue, order activity, customer composition and cohort-retention overview.
3. **Customer Retention** — RFM segment distribution, monetary contribution, customer behaviour profile and cohort-retention matrix.
4. **Retention Strategy** — retention action framework, predictive model evaluation, statistical evidence and model-readiness assessment.

The PDF and PNGs are presentation exports. The `.pbix` authoring file, hosted semantic model, DAX formulas and HTML/CSS implementation are not included.

## Limitations and responsible interpretation

- The source data covers historical transactions from 2016–2018 and does not represent current Olist operations.
- A missing purchase during the defined 90-day observation window is an inactivity proxy, not proof of permanent churn.
- The repeat-purchase class is extremely small, making model estimates sensitive to the observation period and test sample.
- Logistic Regression has low precision and should not be used as a standalone campaign-targeting system.
- RFM segments describe historical behaviour; they are not calibrated future-propensity scores.
- Retention strategies are recommendations, not experimentally validated interventions.
- Controlled experiments and additional temporal validation would be required before operational deployment.

## Data attribution

**Olist.** *Brazilian E-Commerce Public Dataset by Olist.* Available through Kaggle: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The Kaggle dataset page identifies the dataset licence as **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)**. Review the original dataset terms before any redistribution or commercial use. The source data is not redistributed in this repository.

## Author and project status

Independent Business Analytics portfolio project.

The analytical pipeline, findings and Power BI report were completed as a portfolio project. The model is explicitly assessed as not deployment-ready.
