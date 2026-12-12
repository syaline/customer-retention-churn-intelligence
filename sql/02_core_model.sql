-- CORE: ITEM TOTALS
-- One row per order

CREATE OR REPLACE TABLE core.order_item_totals AS

SELECT
    order_id,

    COUNT(*) AS item_count,

    COUNT(DISTINCT product_id) AS distinct_products,

    SUM(price) AS item_value,

    SUM(freight_value) AS freight_value,

    SUM(price + freight_value) AS gross_order_value

FROM staging.order_items

GROUP BY order_id;



-- CORE: PAYMENT TOTALS
-- One row per order

CREATE OR REPLACE TABLE core.order_payment_totals AS

SELECT
    order_id,

    SUM(payment_value) AS paid_value,

    COUNT(*) AS payment_record_count,

    COUNT(DISTINCT payment_type) AS payment_type_count

FROM staging.payments

GROUP BY order_id;



-- CORE: CUSTOMER ORDER FACT
-- One row per eligible customer order
-- Initial eligibility rule: delivered orders

CREATE OR REPLACE TABLE core.customer_orders AS

SELECT
    o.order_id,

    o.customer_id AS source_customer_id,

    c.customer_unique_id,

    o.order_purchase_timestamp,

    CAST(o.order_purchase_timestamp AS DATE)
        AS order_date,

    o.order_status,

    i.item_count,

    i.distinct_products,

    i.item_value,

    i.freight_value,

    i.gross_order_value,

    p.paid_value,

    p.payment_record_count,

    p.payment_type_count

FROM staging.orders o

INNER JOIN staging.customers c
    ON o.customer_id = c.customer_id

LEFT JOIN core.order_item_totals i
    ON o.order_id = i.order_id

LEFT JOIN core.order_payment_totals p
    ON o.order_id = p.order_id

WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp IS NOT NULL;



-- CORE: CUSTOMER RECORDS

CREATE OR REPLACE TABLE core.customer_records AS

SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state

FROM staging.customers;


-- CORE: PRODUCTS

CREATE OR REPLACE TABLE core.products AS

SELECT
    p.product_id,
    p.product_category_name,
    t.product_category_name_english,
    p.product_name_length,
    p.product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm

FROM staging.products p

LEFT JOIN staging.category_translation t
    ON p.product_category_name =
       t.product_category_name;


-- CORE: SELLERS

CREATE OR REPLACE TABLE core.sellers AS

SELECT *
FROM staging.sellers;