# RFM Segment Definitions

The project uses six principal customer segments
and one residual segment.

## 1. Champions

R score >= 4
F score >= 4
M score >= 4

Customers with recent purchasing activity,
high purchase frequency and high monetary value.

## 2. Loyal Customers

R score >= 3
F score >= 3

Customers demonstrating relatively consistent
purchasing activity.

## 3. Potential Loyalists

R score >= 4
F score between 2 and 3

Recently active customers with opportunities
to develop into more frequent buyers.

## 4. New Customers

R score = 5
F score = 1

Recently active customers with one eligible
purchase during the lookback window.

## 5. At Risk

R score <= 2
F score >= 3

Historically frequent purchasers whose
recent purchasing activity has declined.

## 6. Hibernating

R score <= 2
F score <= 2

Customers with relatively low recency
performance and purchasing frequency.

## 7. Needs Attention

Customers who do not satisfy the preceding
segment conditions.

This is a residual classification and requires
further interpretation.

## Important Note

Segment labels are descriptive classifications
based on historical purchasing behaviour.

They do not establish confirmed churn or
predict future customer behaviour.