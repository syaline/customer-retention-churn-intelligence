-- =====================================================
-- PHASE 3: CUSTOMER FEATURE ENGINEERING
-- =====================================================

-- 1. Historical customer behaviour
-- One row per underlying customer

CREATE OR REPLACE TABLE analytics.customer_features AS

WITH config AS (

    SELECT
        reference_date,
        lookback_start_date

    FROM analytics.project_config

),

customer_history AS (

    SELECT

        customer_unique_id,

        MIN(order_date) AS first_order_date,

        MAX(order_date) AS last_order_date,

        COUNT(DISTINCT order_id) AS lifetime_orders

    FROM core.customer_orders

    CROSS JOIN config

    WHERE order_date < reference_date

    GROUP BY customer_unique_id

),

lookback_features AS (

    SELECT

        co.customer_unique_id,

        COUNT(DISTINCT co.order_id) AS frequency,

        SUM(co.gross_order_value) AS monetary_value,

        AVG(co.gross_order_value) AS average_order_value,

        COUNT(
            DISTINCT DATE_TRUNC('month', co.order_date)
        ) AS active_months,

        MIN(co.order_date) AS first_lookback_order,

        MAX(co.order_date) AS last_lookback_order,

        SUM(co.item_count) AS total_items_purchased

    FROM core.customer_orders co

    CROSS JOIN config cfg

    WHERE co.order_date >= cfg.lookback_start_date
      AND co.order_date < cfg.reference_date

    GROUP BY co.customer_unique_id

)

SELECT

    h.customer_unique_id,

    h.first_order_date,

    h.last_order_date,

    cfg.reference_date,

    cfg.lookback_start_date,

    -- RECENCY

    DATE_DIFF(
        'day',
        h.last_order_date,
        cfg.reference_date
    ) AS recency_days,

    -- FREQUENCY

    COALESCE(l.frequency, 0) AS frequency,

    -- MONETARY

    COALESCE(l.monetary_value, 0) AS monetary_value,

    COALESCE(l.average_order_value, 0)
        AS average_order_value,

    -- CUSTOMER TENURE

    DATE_DIFF(
        'day',
        h.first_order_date,
        cfg.reference_date
    ) AS tenure_days,

    -- LIFETIME ORDER COUNT

    h.lifetime_orders,

    -- ACTIVE MONTHS

    COALESCE(l.active_months, 0) AS active_months,

    -- AVERAGE DAYS BETWEEN LOOKBACK ORDERS

    CASE

        WHEN l.frequency > 1 THEN

            DATE_DIFF(
                'day',
                l.first_lookback_order,
                l.last_lookback_order
            ) * 1.0 / (l.frequency - 1)

        ELSE NULL

    END AS average_days_between_orders,

    -- TOTAL ITEMS PURCHASED

    COALESCE(l.total_items_purchased, 0)
        AS total_items_purchased

FROM customer_history h

CROSS JOIN config cfg

LEFT JOIN lookback_features l

    ON h.customer_unique_id = l.customer_unique_id;


-- =====================================================
-- 2. TIE-AWARE PERCENTILE RANKING AND RFM SCORING
-- =====================================================

CREATE OR REPLACE TABLE analytics.customer_rfm AS

WITH ranked AS (

    SELECT

        f.*,

        -- Higher percentile = better recency
        PERCENT_RANK() OVER (
            ORDER BY recency_days DESC
        ) AS r_percentile,

        -- Higher percentile = better frequency
        PERCENT_RANK() OVER (
            ORDER BY frequency ASC
        ) AS f_percentile,

        -- Higher percentile = better monetary value
        PERCENT_RANK() OVER (
            ORDER BY monetary_value ASC
        ) AS m_percentile

    FROM analytics.customer_features f

),

scored AS (

    SELECT

        *,

        CASE
            WHEN r_percentile <= 0.2 THEN 1
            WHEN r_percentile <= 0.4 THEN 2
            WHEN r_percentile <= 0.6 THEN 3
            WHEN r_percentile <= 0.8 THEN 4
            ELSE 5
        END AS r_score,

        CASE
            WHEN f_percentile <= 0.2 THEN 1
            WHEN f_percentile <= 0.4 THEN 2
            WHEN f_percentile <= 0.6 THEN 3
            WHEN f_percentile <= 0.8 THEN 4
            ELSE 5
        END AS f_score,

        CASE
            WHEN m_percentile <= 0.2 THEN 1
            WHEN m_percentile <= 0.4 THEN 2
            WHEN m_percentile <= 0.6 THEN 3
            WHEN m_percentile <= 0.8 THEN 4
            ELSE 5
        END AS m_score

    FROM ranked

)

SELECT

    *,

    r_score + f_score + m_score AS rfm_score,

    CAST(r_score AS VARCHAR)
        || CAST(f_score AS VARCHAR)
        || CAST(m_score AS VARCHAR)
        AS rfm_segment_code

FROM scored;


-- =====================================================
-- 3. CUSTOMER SEGMENT CLASSIFICATION
-- =====================================================

CREATE OR REPLACE TABLE analytics.customer_segments AS

SELECT

    *,

    CASE

        WHEN r_score >= 4
         AND f_score >= 4
         AND m_score >= 4

            THEN 'Champions'

        WHEN r_score >= 3
         AND f_score >= 3

            THEN 'Loyal Customers'

        WHEN r_score >= 4
         AND f_score BETWEEN 2 AND 3

            THEN 'Potential Loyalists'

        WHEN r_score = 5
         AND f_score = 1

            THEN 'New Customers'

        WHEN r_score <= 2
         AND f_score >= 3

            THEN 'At Risk'

        WHEN r_score <= 2
         AND f_score <= 2

            THEN 'Hibernating'

        ELSE 'Needs Attention'

    END AS customer_segment

FROM analytics.customer_rfm;