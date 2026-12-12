
## Database Architecture

The database uses four logical schemas:

- raw
- staging
- core
- analytics

## Raw Layer

Original Olist CSV tables are loaded into DuckDB.
The original source files remain unchanged.

## Staging Layer

Data types are standardised.
Dates are converted to timestamps.
Numeric fields are explicitly cast.
Text fields are trimmed and standardised.

## Core Layer

Order items are aggregated separately from payment
records before joining to orders.

This prevents one-to-many join fan-out from
inflating monetary values.

## Customer Identity

customer_unique_id represents the underlying
customer identity.

customer_id is retained as the source
order-associated customer identifier.

## Eligible Orders

Delivered orders are used as the initial eligible
purchase population.

## Revenue Definition

Gross order value = item value + freight value.

Payment value is maintained separately.

## Database Reproducibility

The database is rebuilt using the Python script:

src/build_database.py

SQL transformations are stored in the sql directory.



## Phase 3: Customer Feature Engineering

The customer feature table is built from eligible delivered orders.

The underlying customer identifier is customer_unique_id.

The reference date is 2018-09-01.

The lookback window covers 2017-09-01 to 2018-08-31.

The customer population includes all underlying customers with at least one eligible historical purchase before the reference date.

## RFM Segmentation

Customers are scored from 1 to 5 on each
RFM dimension using percentile ranks.

Higher scores indicate more favourable behaviour.

Identical metric values receive identical scores.

Customer segments are assigned using explicit
rule-based conditions.

Segment labels are project-specific and are
not universal industry classifications.

## Phase 4: Cohort Retention and Inactivity Labelling

### Cohort Retention

Customers are assigned to acquisition cohorts based on the
calendar month of their first eligible delivered purchase.

Monthly retention is calculated as the number of distinct
customers from an original cohort who place at least one
eligible delivered order in a given subsequent calendar month,
divided by the original cohort size.

Period 0 represents the initial purchase month.

Only observed cohort periods are included. Unobserved future
periods are not treated as zero retention.

### 90-Day Inactivity Labelling

A separate modelling cutoff of 31 May 2018 is used to allow
a complete 90-day outcome window ending 29 August 2018.

The modelling population consists of customers with at least
one eligible delivered order on or before the cutoff.

Customers with no subsequent delivered order during the
outcome window receive an inactivity label of 1.
Customers with at least one subsequent delivered order
receive a label of 0.

Historical information and future outcome information are
kept separate to prevent target leakage.

The label represents observed 90-day inactivity rather than
confirmed or permanent churn.

## Phase 5: Statistical Analysis and Predictive Modelling

A separate customer modelling dataset is constructed using
historical delivered-order information available on or before
31 May 2018.

This cutoff matches the Phase 4 inactivity-label definition.
The September 2018 RFM snapshot is excluded from predictive
features to prevent future information leakage.

Historical customer features include purchasing recency,
frequency, monetary value, tenure, active months and recent
purchasing activity.

Mann–Whitney U tests are used to compare feature distributions
between customers who did and did not make a delivered purchase
during the subsequent 90-day outcome window. P-values are
adjusted using the Benjamini–Hochberg procedure, and
rank-biserial effect sizes are reported.

A majority-class baseline, class-weighted logistic regression
and class-weighted random forest are evaluated using a
stratified train/test split.

Because repeat purchasers represent a small minority of the
modelling population, precision, recall, F1-score and
precision-recall performance receive particular attention.
Accuracy is not treated as sufficient evidence of model quality.

All statistical findings are interpreted as associations.
The analysis does not establish that any customer feature
causes repeat purchasing.