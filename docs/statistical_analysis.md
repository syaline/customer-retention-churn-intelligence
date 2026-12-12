# Phase 5: Statistical Analysis and Predictive Modelling

## 1. Objective

Phase 5 investigates historical customer characteristics associated
with repeat purchasing and evaluates whether these characteristics
can distinguish customers who make another delivered purchase
within the defined 90-day outcome window.

## 2. Modelling Population

The modelling population consists of customers with at least one
eligible delivered order on or before 31 May 2018.

The outcome window runs from 1 June to 29 August 2018.

The target variable is:

- `repeat_purchase_label = 1`: At least one delivered order
  during the outcome window.
- `repeat_purchase_label = 0`: No delivered order during
  the outcome window.

This target is the inverse of the original Phase 4
`inactivity_label`.

## 3. Feature Engineering

Predictors are calculated exclusively from eligible historical orders on or before 31 May 2018.

Features include:

- Recency
- Customer tenure
- Historical order frequency
- Historical monetary value
- Average and maximum order value
- Historical active months
- Average and median interpurchase intervals
- Recent order counts
- Recent historical revenue

For customers with only one historical order, interpurchase
intervals cannot be calculated and are preserved as missing
(`NULL`) rather than replaced with zero. These missing values
are handled via training-set median imputation inside the
modelling pipelines.

The Phase 3 September RFM table is not used as a predictor
because it includes information after the modelling cutoff.

Future order counts and dates are excluded from the predictor
set and used only for outcome validation.

## 4. Statistical Analysis

Mann–Whitney U tests compare historical customer features
between repeat-purchase and non-repeat-purchase groups.

The Benjamini–Hochberg procedure adjusts p-values to account
for multiple hypothesis testing.

Rank-biserial effect sizes are reported alongside statistical
significance.

Statistical associations are not interpreted as causal effects.

## 5. Predictive Models

The following models are evaluated:

1. Majority-class baseline.
2. Class-weighted logistic regression.
3. Class-weighted random forest.

A stratified 80/20 train/test split is used, with a fixed
random seed for reproducibility.

The test set is reserved for model evaluation.

## 6. Evaluation Metrics

Model performance is evaluated using:

- Accuracy
- Precision
- Recall
- F1-score
- ROC-AUC
- Average Precision (AP)
- Confusion matrices
- Precision-recall curves

Accuracy is not used as the primary model-selection metric
because the repeat-purchase class is highly imbalanced.

## 7. Class Imbalance

The Phase 4 outcome contains a small repeat-purchase class.
Class weighting is applied to the supervised models.

The observed class distribution is retained. Synthetic
oversampling and other resampling methods are not applied
to the test set.

## 8. Limitations

- The dataset contains a limited number of repeat purchasers
  in the 90-day outcome window.
- Historical purchasing patterns may not capture all factors
  influencing customer behaviour.
- The outcome measures observed delivered-order activity,
  not confirmed permanent churn.
- Model results may be sensitive to the small positive class
  and the selected observation period.
- Statistical associations and model feature importance do
  not establish causality.
- Model performance on this dataset does not guarantee
  performance in another time period or business environment.