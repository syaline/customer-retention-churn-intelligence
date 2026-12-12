-- PHASE 2: RAW DATA INGESTION

CREATE OR REPLACE TABLE raw.orders AS
SELECT *
FROM read_csv_auto(
    'data/raw/olist_orders_dataset.csv',
    header = true
);

CREATE OR REPLACE TABLE raw.customers AS
SELECT *
FROM read_csv_auto(
    'data/raw/olist_customers_dataset.csv',
    header = true
);

CREATE OR REPLACE TABLE raw.order_items AS
SELECT *
FROM read_csv_auto(
    'data/raw/olist_order_items_dataset.csv',
    header = true
);

CREATE OR REPLACE TABLE raw.payments AS
SELECT *
FROM read_csv_auto(
    'data/raw/olist_order_payments_dataset.csv',
    header = true
);

CREATE OR REPLACE TABLE raw.reviews AS
SELECT *
FROM read_csv_auto(
    'data/raw/olist_order_reviews_dataset.csv',
    header = true
);

CREATE OR REPLACE TABLE raw.products AS
SELECT *
FROM read_csv_auto(
    'data/raw/olist_products_dataset.csv',
    header = true
);

CREATE OR REPLACE TABLE raw.sellers AS
SELECT *
FROM read_csv_auto(
    'data/raw/olist_sellers_dataset.csv',
    header = true
);

CREATE OR REPLACE TABLE raw.geolocation AS
SELECT *
FROM read_csv_auto(
    'data/raw/olist_geolocation_dataset.csv',
    header = true
);

CREATE OR REPLACE TABLE raw.category_translation AS
SELECT *
FROM read_csv_auto(
    'data/raw/product_category_name_translation.csv',
    header = true
);



-- STAGING: ORDERS

CREATE OR REPLACE TABLE staging.orders AS
SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    LOWER(TRIM(order_status)) AS order_status,

    TRY_CAST(order_purchase_timestamp AS TIMESTAMP)
        AS order_purchase_timestamp,

    TRY_CAST(order_approved_at AS TIMESTAMP)
        AS order_approved_at,

    TRY_CAST(order_delivered_carrier_date AS TIMESTAMP)
        AS order_delivered_carrier_date,

    TRY_CAST(order_delivered_customer_date AS TIMESTAMP)
        AS order_delivered_customer_date,

    TRY_CAST(order_estimated_delivery_date AS TIMESTAMP)
        AS order_estimated_delivery_date

FROM raw.orders;


-- STAGING: CUSTOMERS

CREATE OR REPLACE TABLE staging.customers AS
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_unique_id) AS customer_unique_id,
    TRY_CAST(customer_zip_code_prefix AS INTEGER)
        AS customer_zip_code_prefix,
    NULLIF(LOWER(TRIM(customer_city)), '') AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state
FROM raw.customers;


-- STAGING: ORDER ITEMS

CREATE OR REPLACE TABLE staging.order_items AS
SELECT
    TRIM(order_id) AS order_id,
    TRY_CAST(order_item_id AS INTEGER) AS order_item_id,
    TRIM(product_id) AS product_id,
    TRIM(seller_id) AS seller_id,
    TRY_CAST(shipping_limit_date AS TIMESTAMP)
        AS shipping_limit_date,
    TRY_CAST(price AS DECIMAL(12,2)) AS price,
    TRY_CAST(freight_value AS DECIMAL(12,2))
        AS freight_value
FROM raw.order_items;


-- STAGING: PAYMENTS

CREATE OR REPLACE TABLE staging.payments AS
SELECT
    TRIM(order_id) AS order_id,
    TRY_CAST(payment_sequential AS INTEGER)
        AS payment_sequential,
    LOWER(TRIM(payment_type)) AS payment_type,
    TRY_CAST(payment_installments AS INTEGER)
        AS payment_installments,
    TRY_CAST(payment_value AS DECIMAL(12,2))
        AS payment_value
FROM raw.payments;


-- STAGING: PRODUCTS

CREATE OR REPLACE TABLE staging.products AS
SELECT
    TRIM(product_id) AS product_id,
    NULLIF(TRIM(product_category_name), '')
        AS product_category_name,
    TRY_CAST(product_name_lenght AS INTEGER)
        AS product_name_length,
    TRY_CAST(product_description_lenght AS INTEGER)
        AS product_description_length,
    TRY_CAST(product_photos_qty AS INTEGER)
        AS product_photos_qty,
    TRY_CAST(product_weight_g AS DECIMAL(12,2))
        AS product_weight_g,
    TRY_CAST(product_length_cm AS DECIMAL(12,2))
        AS product_length_cm,
    TRY_CAST(product_height_cm AS DECIMAL(12,2))
        AS product_height_cm,
    TRY_CAST(product_width_cm AS DECIMAL(12,2))
        AS product_width_cm
FROM raw.products;


-- STAGING: SELLERS

CREATE OR REPLACE TABLE staging.sellers AS
SELECT
    TRIM(seller_id) AS seller_id,
    TRY_CAST(seller_zip_code_prefix AS INTEGER)
        AS seller_zip_code_prefix,
    NULLIF(LOWER(TRIM(seller_city)), '') AS seller_city,
    UPPER(TRIM(seller_state)) AS seller_state
FROM raw.sellers;


-- STAGING: REVIEWS

CREATE OR REPLACE TABLE staging.reviews AS
SELECT
    TRIM(review_id) AS review_id,
    TRIM(order_id) AS order_id,
    TRY_CAST(review_score AS INTEGER) AS review_score,
    NULLIF(TRIM(review_comment_title), '')
        AS review_comment_title,
    NULLIF(TRIM(review_comment_message), '')
        AS review_comment_message,
    TRY_CAST(review_creation_date AS TIMESTAMP)
        AS review_creation_date,
    TRY_CAST(review_answer_timestamp AS TIMESTAMP)
        AS review_answer_timestamp
FROM raw.reviews;


-- STAGING: CATEGORY TRANSLATION

CREATE OR REPLACE TABLE staging.category_translation AS
SELECT
    TRIM(product_category_name) AS product_category_name,
    NULLIF(TRIM(product_category_name_english), '')
        AS product_category_name_english
FROM raw.category_translation;


-- STAGING: GEOLOCATION

CREATE OR REPLACE TABLE staging.geolocation AS
SELECT
    TRY_CAST(geolocation_zip_code_prefix AS INTEGER)
        AS geolocation_zip_code_prefix,
    TRY_CAST(geolocation_lat AS DOUBLE) AS geolocation_lat,
    TRY_CAST(geolocation_lng AS DOUBLE) AS geolocation_lng,
    NULLIF(LOWER(TRIM(geolocation_city)), '')
        AS geolocation_city,
    UPPER(TRIM(geolocation_state)) AS geolocation_state
FROM raw.geolocation;