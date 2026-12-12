CREATE SCHEMA IF NOT EXISTS analytics;

-- =========================================================
-- 1. CUSTOMER SEGMENT RETENTION OPPORTUNITY SUMMARY
-- =========================================================

CREATE OR REPLACE TABLE analytics.retention_segment_summary AS

WITH segment_metrics AS (

    SELECT
        s.customer_segment AS segment,

        COUNT(DISTINCT s.customer_unique_id)
            AS customer_count,

        AVG(f.recency_days)
            AS average_recency_days,

        MEDIAN(f.recency_days)
            AS median_recency_days,

        AVG(f.frequency)
            AS average_frequency,

        MEDIAN(f.frequency)
            AS median_frequency,

        SUM(f.monetary_value)
            AS segment_monetary_value,

        AVG(f.monetary_value)
            AS average_monetary_value,

        MEDIAN(f.monetary_value)
            AS median_monetary_value,

        AVG(f.average_order_value)
            AS average_order_value

    FROM analytics.customer_segments s

    INNER JOIN analytics.customer_features f
        ON s.customer_unique_id = f.customer_unique_id

    GROUP BY s.customer_segment
)

SELECT
    *,

    ROUND(
        100.0 * customer_count
        / SUM(customer_count) OVER (),
        2
    ) AS customer_share_pct,

    ROUND(
        100.0 * segment_monetary_value
        / NULLIF(
            SUM(segment_monetary_value) OVER (),
            0
        ),
        2
    ) AS monetary_contribution_pct

FROM segment_metrics;


-- =========================================================
-- 2. CUSTOMER-LEVEL RETENTION ACTION CANDIDATES
-- =========================================================

CREATE OR REPLACE TABLE analytics.retention_action_candidates AS

SELECT
    s.customer_unique_id,
    s.customer_segment AS segment,

    f.recency_days,
    f.frequency,
    f.monetary_value,
    f.average_order_value,

    CASE

        WHEN s.customer_segment = 'At Risk'
            THEN 'P1 - Urgent attention'

        WHEN s.customer_segment = 'Potential Loyalists'
            THEN 'P1 - Growth opportunity'

        WHEN s.customer_segment = 'Loyal Customers'
            THEN 'P2 - Relationship protection'

        WHEN s.customer_segment = 'Champions'
            THEN 'P2 - Advocacy and loyalty'

        WHEN s.customer_segment = 'Needs Attention'
            THEN 'P3 - Engagement improvement'

        WHEN s.customer_segment = 'Hibernating'
            THEN 'P3 - Reactivation opportunity'

        ELSE 'P3 - Review required'

    END AS priority_category,

    CASE

        WHEN s.customer_segment = 'At Risk'
            THEN 'Targeted re-engagement'

        WHEN s.customer_segment = 'Potential Loyalists'
            THEN 'Second and subsequent purchase development'

        WHEN s.customer_segment = 'Loyal Customers'
            THEN 'Loyalty and relationship strengthening'

        WHEN s.customer_segment = 'Champions'
            THEN 'Advocacy and referral development'

        WHEN s.customer_segment = 'Needs Attention'
            THEN 'Customer engagement diagnosis'

        WHEN s.customer_segment = 'Hibernating'
            THEN 'Low-cost win-back campaign'

        ELSE 'Further customer analysis'

    END AS recommended_strategy,

    CASE

        WHEN s.customer_segment = 'At Risk'
            THEN 'Repeat purchase rate and reactivation rate'

        WHEN s.customer_segment = 'Potential Loyalists'
            THEN 'Repeat purchase conversion rate'

        WHEN s.customer_segment = 'Loyal Customers'
            THEN 'Repeat purchase rate and customer value'

        WHEN s.customer_segment = 'Champions'
            THEN 'Referral participation and retained customer value'

        WHEN s.customer_segment = 'Needs Attention'
            THEN 'Engagement rate and subsequent purchase rate'

        WHEN s.customer_segment = 'Hibernating'
            THEN 'Win-back conversion rate and campaign ROI'

        ELSE 'Subsequent purchase rate'

    END AS success_kpi

FROM analytics.customer_segments s

INNER JOIN analytics.customer_features f
    ON s.customer_unique_id = f.customer_unique_id;