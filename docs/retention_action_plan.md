# Customer Retention Prioritisation & Business Action Plan

## 1. Executive Summary

This document translates the analytical findings from the
Olist Customer Retention & Churn Intelligence project into
a customer retention prioritisation framework.

The framework uses RFM segmentation, historical customer
purchasing behaviour, cohort retention analysis and
predictive modelling findings to recommend appropriate
customer engagement strategies.

The objective is to support more informed retention
decisions by identifying customer groups that require
different levels and types of engagement.

## 2. Business Problem

The business faces the challenge of maintaining customer
engagement and encouraging repeat purchases in an
e-commerce environment.

Customer retention strategies should not treat all
customers equally. Customers differ in purchasing
frequency, recency, monetary value and engagement.

The proposed framework addresses this challenge through
customer segmentation and evidence-based prioritisation.

## 3. Analytical Evidence

The project identified 93,358 unique customers through
the RFM segmentation analysis (12-month lookback monetary
total: 11,900,221.76).

The largest segments by customer count and their 12-month
lookback monetary contributions were:

- **Hibernating:** 37,080 customers (39.72% of base) — 2,628,171.11 (22.09% of lookback revenue; avg. 70.88 per customer).
- **Potential Loyalists:** 36,300 customers (38.88% of base) — 5,962,155.96 (50.10% of lookback revenue; avg. 164.25 per customer).
- **Needs Attention:** 18,184 customers (19.48% of base) — 2,754,580.51 (23.15% of lookback revenue; avg. 151.48 per customer).

Smaller, high-frequency segments included:

- **Champions:** 899 customers (0.96% of base) — 316,261.25 (2.66% of lookback revenue; avg. 351.79 per customer).
- **Loyal Customers:** 586 customers (0.63% of base) — 148,524.02 (1.25% of lookback revenue; avg. 253.45 per customer).
- **At Risk:** 309 customers (0.33% of base) — 90,528.91 (0.76% of lookback revenue; avg. 292.97 per customer).

Combining customer counts with monetary contribution
demonstrates that Potential Loyalists represent over half
(50.10%) of total lookback revenue, while Champions and
At Risk customers deliver the highest per-customer spend.

The predictive modelling experiment identified class-weighted
Logistic Regression as the strongest of the evaluated models
(Average Precision = 0.0253 vs. 0.0056 baseline prevalence;
Recall = 51.19%). However, its precision remained low
(0.68%), limiting its immediate operational suitability as
a standalone targeting tool.

## 4. Retention Prioritisation Framework

### Priority 1: Immediate Retention and Growth Opportunities

At Risk:
Focus on targeted re-engagement and preventing further
customer disengagement.

Potential Loyalists:
Focus on developing repeat purchasing behaviour through
relevant recommendations and post-purchase engagement.

### Priority 2: Relationship Development

Loyal Customers:
Protect existing customer relationships through loyalty
benefits and relevant engagement.

Champions:
Encourage advocacy, referrals and continued loyalty.

### Priority 3: Scalable Engagement and Reactivation

Needs Attention:
Investigate potential engagement problems and use
relevant, low-cost engagement initiatives.

Hibernating:
Use selective win-back strategies, prioritising
customers according to historical monetary value.

## 5. Recommended Business Actions

1. Develop targeted retention strategies for each RFM
   segment.
2. Prioritise high-value customers within segments when
   resources are limited.
3. Avoid blanket discounts across the entire customer base.
4. Use relevant product recommendations to encourage
   subsequent purchases.
5. Evaluate retention campaigns through treatment and
   control groups.
6. Monitor customer-level and segment-level KPIs.

## 6. Performance Measurement

Recommended KPIs include:

- Repeat Purchase Rate.
- Reactivation Rate.
- Segment Revenue Contribution.
- Average Order Value.
- Purchase Frequency.
- Campaign Conversion Rate.
- Incremental Repeat Purchase Rate.
- Retention Campaign ROI.

Campaign effectiveness metrics require campaign
exposure, cost and control-group data.

## 7. Implementation Roadmap

Stage 1: Establish baseline customer and segment KPIs.

Stage 2: Select a target segment and design a retention
intervention.

Stage 3: Establish treatment and control groups.

Stage 4: Execute the intervention and collect campaign
data.

Stage 5: Measure incremental repeat purchasing and
financial outcomes.

Stage 6: Refine the intervention based on measured
results.

## 8. Limitations

The analysis uses historical Olist transaction data.
It does not contain a complete record of marketing
campaign exposure, intervention costs or customer
communications.

The RFM segments are descriptive classifications and
should not be interpreted as direct measures of future
purchase probability.

The inactivity label represents a defined 90-day
observation window rather than permanent customer churn.

The predictive model demonstrated limited performance
because of severe class imbalance and should not be
considered deployment-ready.

The recommended retention actions are proposed business
strategies. Their effectiveness has not been experimentally
established using this dataset.

## 9. Conclusion

The proposed retention framework provides a structured
approach to identifying customer groups, prioritising
engagement opportunities and defining measurable
retention initiatives.

Combining customer segmentation, historical purchasing
behaviour and appropriate performance measurement can
support more informed customer retention decisions.

Future implementation should evaluate interventions
through controlled experiments and continuously monitor
their incremental financial impact.