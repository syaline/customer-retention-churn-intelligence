-- QUALITY CHECK 1
-- Raw table row counts

SELECT 'orders' AS table_name, COUNT(*) AS row_count
FROM raw.orders

UNION ALL

SELECT 'customers', COUNT(*) FROM raw.customers

UNION ALL

SELECT 'order_items', COUNT(*) FROM raw.order_items

UNION ALL

SELECT 'payments', COUNT(*) FROM raw.payments

UNION ALL

SELECT 'reviews', COUNT(*) FROM raw.reviews

UNION ALL

SELECT 'products', COUNT(*) FROM raw.products

UNION ALL

SELECT 'sellers', COUNT(*) FROM raw.sellers

UNION ALL

SELECT 'geolocation', COUNT(*) FROM raw.geolocation

UNION ALL

SELECT 'category_translation',
       COUNT(*) FROM raw.category_translation;


-- QUALITY CHECK 2
-- Core fact uniqueness

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_orders,
    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_order_rows
FROM core.customer_orders;


-- QUALITY CHECK 3
-- Missing customer identities

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE customer_unique_id IS NULL
    ) AS missing_customer_ids
FROM core.customer_orders;


-- QUALITY CHECK 4
-- Missing financial information

SELECT
    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE item_value IS NULL
    ) AS missing_item_values,

    COUNT(*) FILTER (
        WHERE freight_value IS NULL
    ) AS missing_freight_values,

    COUNT(*) FILTER (
        WHERE paid_value IS NULL
    ) AS missing_payment_values

FROM core.customer_orders;


-- QUALITY CHECK 5
-- Order status in core fact

SELECT
    order_status,
    COUNT(*) AS order_count

FROM core.customer_orders

GROUP BY order_status;


-- QUALITY CHECK 6
-- Monetary reconciliation

SELECT
    SUM(i.item_value) AS source_item_value,
    SUM(i.freight_value) AS source_freight_value,
    SUM(i.gross_order_value) AS source_gross_value

FROM core.order_item_totals i

INNER JOIN staging.orders o
    ON i.order_id = o.order_id

WHERE o.order_status = 'delivered';


-- QUALITY CHECK 7
-- Customer-order fact monetary totals

SELECT
    SUM(item_value) AS fact_item_value,
    SUM(freight_value) AS fact_freight_value,
    SUM(gross_order_value) AS fact_gross_value,
    SUM(paid_value) AS fact_paid_value

FROM core.customer_orders;