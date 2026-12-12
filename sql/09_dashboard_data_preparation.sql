-- =============================================================
-- PHASE 7: POWER BI REPORTING TABLES
-- Source of truth remains the existing core and analytics tables.
-- These are aggregated reporting tables; customer-level IDs are
-- deliberately excluded from the Power BI export.
-- =============================================================

CREATE SCHEMA IF NOT EXISTS dashboard;

-- 1. Monthly delivered-order revenue trend (full delivered dataset)
CREATE OR REPLACE TABLE dashboard.monthly_revenue AS
SELECT
    DATE_TRUNC('month', order_date)::DATE AS order_month,
    COUNT(DISTINCT order_id) AS delivered_orders,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    SUM(item_value) AS item_revenue,
    SUM(freight_value) AS freight_revenue,
    SUM(gross_order_value) AS gross_revenue
FROM core.customer_orders
GROUP BY 1
ORDER BY 1;

-- 2. RFM segment summary (12-month lookback ending 2018-08-31)
CREATE OR REPLACE TABLE dashboard.segment_summary AS
SELECT
    segment,
    customer_count,
    average_recency_days,
    median_recency_days,
    average_frequency,
    median_frequency,
    segment_monetary_value,
    average_monetary_value,
    median_monetary_value,
    average_order_value,
    customer_share_pct,
    monetary_contribution_pct
FROM analytics.retention_segment_summary;

-- 3. Cohort retention (calendar-month activity, not cumulative retention)
CREATE OR REPLACE TABLE dashboard.cohort_retention AS
SELECT
    cohort_month,
    activity_month,
    period_number,
    cohort_size,
    active_customers,
    retention_rate
FROM analytics.cohort_retention;

-- 4. Aggregated retention action opportunities; no customer identifiers
CREATE OR REPLACE TABLE dashboard.retention_action_summary AS
SELECT
    segment,
    priority_category,
    recommended_strategy,
    success_kpi,
    COUNT(*) AS candidate_customers,
    AVG(recency_days) AS average_recency_days,
    AVG(frequency) AS average_lookback_frequency,
    SUM(monetary_value) AS lookback_monetary_value
FROM analytics.retention_action_candidates
GROUP BY
    segment,
    priority_category,
    recommended_strategy,
    success_kpi;

-- 5. Project-level KPI snapshot with explicitly separated populations
CREATE OR REPLACE TABLE dashboard.customer_kpis AS
WITH delivered AS (
    SELECT
        COUNT(DISTINCT order_id) AS delivered_orders,
        COUNT(DISTINCT customer_unique_id) AS delivered_customers,
        SUM(gross_order_value) AS delivered_gross_revenue,
        SUM(item_value) AS delivered_item_revenue,
        SUM(freight_value) AS delivered_freight_revenue,
        MIN(order_date) AS first_delivered_order_date,
        MAX(order_date) AS latest_delivered_order_date
    FROM core.customer_orders
),
rfm AS (
    SELECT
        COUNT(DISTINCT customer_unique_id) AS rfm_customer_count,
        COUNT(DISTINCT CASE WHEN frequency > 0 THEN customer_unique_id END)
            AS customers_with_lookback_orders,
        SUM(monetary_value) AS rfm_lookback_gross_revenue,
        MAX(reference_date) AS rfm_reference_date,
        MAX(lookback_start_date) AS rfm_lookback_start_date
    FROM analytics.customer_features
),
labels AS (
    SELECT
        COUNT(DISTINCT customer_unique_id) AS labelled_customer_count,
        SUM(CASE WHEN inactivity_label = 0 THEN 1 ELSE 0 END)
            AS repeat_purchase_customers,
        SUM(CASE WHEN inactivity_label = 1 THEN 1 ELSE 0 END)
            AS inactive_customers,
        MAX(model_cutoff_date) AS model_cutoff_date,
        MAX(outcome_end_date) AS outcome_end_date,
        MAX(outcome_horizon_days) AS outcome_horizon_days
    FROM analytics.customer_inactivity_labels
)
SELECT
    d.delivered_orders,
    d.delivered_customers,
    d.delivered_gross_revenue,
    d.delivered_item_revenue,
    d.delivered_freight_revenue,
    d.first_delivered_order_date,
    d.latest_delivered_order_date,
    r.rfm_customer_count,
    r.customers_with_lookback_orders,
    r.rfm_customer_count - r.customers_with_lookback_orders
        AS customers_without_lookback_orders,
    r.rfm_lookback_gross_revenue,
    r.rfm_lookback_start_date,
    r.rfm_reference_date,
    l.labelled_customer_count,
    l.repeat_purchase_customers,
    l.inactive_customers,
    1.0 * l.repeat_purchase_customers
        / NULLIF(l.labelled_customer_count, 0) AS observed_90d_repeat_purchase_rate,
    l.model_cutoff_date,
    l.outcome_end_date,
    l.outcome_horizon_days
FROM delivered d
CROSS JOIN rfm r
CROSS JOIN labels l;
