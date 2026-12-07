-- Grain: One row per original order line.
-- Clean transactional data while preserving all source records.

SELECT
    order_id::INTEGER AS order_id,
    order_datetime::TIMESTAMP AS order_datetime,

    -- Customer attributes
    customer_id::INTEGER AS customer_id,
    TRIM(customer_name) AS customer_name,
    NULLIF(LOWER(TRIM(customer_email)), '') AS customer_email,
    TRIM(customer_city) AS customer_city,
    LPAD(TRIM(customer_zip::TEXT), 5, '0') AS customer_zip,
    UPPER(TRIM(customer_state)) AS customer_state,

    -- Restaurant attributes
    restaurant_id::INTEGER AS restaurant_id,
    TRIM(restaurant_name) AS restaurant_name,
    LOWER(TRIM(restaurant_cuisine)) AS restaurant_cuisine,

    -- Driver and menu item attributes
    driver_id::INTEGER AS driver_id,
    item_id::INTEGER AS item_id,
    TRIM(item_name) AS item_name,
    LOWER(TRIM(item_category)) AS item_category,

    -- Transaction measures
    unit_price::NUMERIC(12,2) AS unit_price,
    quantity::INTEGER AS quantity,
    line_total::NUMERIC(14,2) AS line_total,

    NULLIF(TRIM(discount::TEXT), '')::NUMERIC(12,2)
        AS discount,

    NULLIF(TRIM(tip::TEXT), '')::NUMERIC(12,2)
        AS tip,

    -- Order attributes
    LOWER(TRIM(payment_method)) AS payment_method,
    LOWER(TRIM(order_status)) AS order_status

FROM {{ source('metroeats', 'orders') }}
