CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE TABLE analytics.cohort_retention AS

WITH first_purchase AS (
    SELECT
        customer_unique_id,
        MIN(order_date) AS first_order_date,
        DATE_TRUNC('month', MIN(order_date))::DATE AS cohort_month
    FROM core.customer_orders
    GROUP BY customer_unique_id
),

customer_activity AS (
    SELECT DISTINCT
        customer_unique_id,
        DATE_TRUNC('month', order_date)::DATE AS activity_month
    FROM core.customer_orders
),

cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_unique_id) AS cohort_size
    FROM first_purchase
    GROUP BY cohort_month
),

activity_counts AS (
    SELECT
        fp.cohort_month,
        ca.activity_month,
        DATE_DIFF(
            'month',
            fp.cohort_month,
            ca.activity_month
        ) AS period_number,
        COUNT(DISTINCT fp.customer_unique_id) AS active_customers
    FROM first_purchase fp
    INNER JOIN customer_activity ca
        ON fp.customer_unique_id = ca.customer_unique_id
    WHERE ca.activity_month >= fp.cohort_month
    GROUP BY
        fp.cohort_month,
        ca.activity_month
),

data_bounds AS (
    SELECT
        DATE_TRUNC('month', MAX(order_date))::DATE
            AS last_activity_month
    FROM core.customer_orders
),

cohort_periods AS (
    SELECT
        cs.cohort_month,
        cs.cohort_size,
        gs.period_number,
        (
            cs.cohort_month
            + gs.period_number * INTERVAL '1 month'
        )::DATE AS activity_month
    FROM cohort_sizes cs
    CROSS JOIN data_bounds db
    CROSS JOIN LATERAL GENERATE_SERIES(
        0,
        DATE_DIFF(
            'month',
            cs.cohort_month,
            db.last_activity_month
        )
    ) AS gs(period_number)
)

SELECT
    cp.cohort_month,
    cp.activity_month,
    cp.period_number,
    cp.cohort_size,

    COALESCE(ac.active_customers, 0)
        AS active_customers,

    ROUND(
        COALESCE(ac.active_customers, 0) * 1.0
        / NULLIF(cp.cohort_size, 0),
        4
    ) AS retention_rate

FROM cohort_periods cp

LEFT JOIN activity_counts ac
    ON cp.cohort_month = ac.cohort_month
    AND cp.activity_month = ac.activity_month

ORDER BY
    cp.cohort_month,
    cp.period_number;