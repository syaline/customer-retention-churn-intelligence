CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE TABLE analytics.customer_model_features AS

WITH config AS (
    SELECT model_cutoff_date
    FROM analytics.inactivity_config
),

historical_orders AS (
    SELECT
        co.customer_unique_id,
        co.order_id,
        co.order_date,
        co.gross_order_value
    FROM core.customer_orders co
    CROSS JOIN config cfg
    WHERE co.order_date <= cfg.model_cutoff_date
),

order_gaps AS (
    SELECT
        customer_unique_id,
        order_date,
        DATE_DIFF(
            'day',
            LAG(order_date) OVER (
                PARTITION BY customer_unique_id
                ORDER BY order_date, order_id
            ),
            order_date
        ) AS days_since_previous_order
    FROM historical_orders
),

customer_features AS (
    SELECT
        customer_unique_id,

        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date,

        COUNT(DISTINCT order_id) AS historical_frequency,

        SUM(gross_order_value) AS historical_monetary_value,

        AVG(gross_order_value) AS historical_average_order_value,

        MAX(gross_order_value) AS historical_max_order_value,

        COUNT(DISTINCT DATE_TRUNC('month', order_date))
            AS historical_active_months,

        COUNT(DISTINCT CASE
            WHEN order_date > cfg.model_cutoff_date - INTERVAL '30 days'
            THEN order_id
        END) AS orders_last_30_days,

        COUNT(DISTINCT CASE
            WHEN order_date > cfg.model_cutoff_date - INTERVAL '90 days'
            THEN order_id
        END) AS orders_last_90_days,

        SUM(CASE
            WHEN order_date > cfg.model_cutoff_date - INTERVAL '90 days'
            THEN gross_order_value
            ELSE 0
        END) AS revenue_last_90_days,

        COUNT(DISTINCT CASE
            WHEN order_date > cfg.model_cutoff_date - INTERVAL '180 days'
            THEN order_id
        END) AS orders_last_180_days

    FROM historical_orders
    CROSS JOIN config cfg
    GROUP BY customer_unique_id
),

gap_features AS (
    SELECT
        customer_unique_id,
        AVG(days_since_previous_order)
            AS average_days_between_orders,
        MEDIAN(days_since_previous_order)
            AS median_days_between_orders
    FROM order_gaps
    WHERE days_since_previous_order IS NOT NULL
    GROUP BY customer_unique_id
)

SELECT
    cf.customer_unique_id,

    cfg.model_cutoff_date,

    cf.first_order_date,
    cf.last_order_date,

    DATE_DIFF(
        'day',
        cf.last_order_date,
        cfg.model_cutoff_date
    ) AS recency_days,

    DATE_DIFF(
        'day',
        cf.first_order_date,
        cfg.model_cutoff_date
    ) AS customer_tenure_days,

    cf.historical_frequency,
    cf.historical_monetary_value,
    cf.historical_average_order_value,
    cf.historical_max_order_value,
    cf.historical_active_months,

    gf.average_days_between_orders
        AS average_days_between_orders,

    gf.median_days_between_orders
        AS median_days_between_orders,

    cf.orders_last_30_days,
    cf.orders_last_90_days,
    cf.orders_last_180_days,
    cf.revenue_last_90_days

FROM customer_features cf

CROSS JOIN config cfg

LEFT JOIN gap_features gf
    ON cf.customer_unique_id = gf.customer_unique_id;


CREATE OR REPLACE TABLE analytics.customer_modeling_dataset AS

SELECT
    f.*,

    l.inactivity_label,

    1 - l.inactivity_label AS repeat_purchase_label,

    l.future_order_count

FROM analytics.customer_model_features f

INNER JOIN analytics.customer_inactivity_labels l
    ON f.customer_unique_id = l.customer_unique_id;