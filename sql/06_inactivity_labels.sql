CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE TABLE analytics.customer_inactivity_labels AS

WITH config AS (
    SELECT *
    FROM analytics.inactivity_config
),

historical_customers AS (
    SELECT
        co.customer_unique_id,
        MIN(co.order_date) AS first_order_date,
        MAX(co.order_date) AS last_order_date,
        COUNT(DISTINCT co.order_id) AS historical_order_count
    FROM core.customer_orders co
    CROSS JOIN config cfg
    WHERE co.order_date <= cfg.model_cutoff_date
    GROUP BY co.customer_unique_id
),

future_activity AS (
    SELECT
        co.customer_unique_id,
        COUNT(DISTINCT co.order_id) AS future_order_count,
        MIN(co.order_date) AS first_future_order_date,
        MAX(co.order_date) AS last_future_order_date
    FROM core.customer_orders co
    CROSS JOIN config cfg
    WHERE co.order_date > cfg.model_cutoff_date
      AND co.order_date <= cfg.outcome_end_date
    GROUP BY co.customer_unique_id
)

SELECT
    hc.customer_unique_id,

    cfg.model_cutoff_date,
    cfg.outcome_end_date,
    cfg.outcome_horizon_days,

    hc.first_order_date,
    hc.last_order_date,

    DATE_DIFF(
        'day',
        hc.last_order_date,
        cfg.model_cutoff_date
    ) AS recency_at_cutoff_days,

    hc.historical_order_count,

    COALESCE(fa.future_order_count, 0)
        AS future_order_count,

    fa.first_future_order_date,
    fa.last_future_order_date,

    CASE
        WHEN COALESCE(fa.future_order_count, 0) = 0
            THEN 1
        ELSE 0
    END AS inactivity_label

FROM historical_customers hc

CROSS JOIN config cfg

LEFT JOIN future_activity fa
    ON hc.customer_unique_id = fa.customer_unique_id;