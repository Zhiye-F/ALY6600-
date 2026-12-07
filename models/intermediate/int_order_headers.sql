-- Separate order-level attributes from order-line records.
-- Store tip only once per order to prevent double counting.

SELECT
    order_id,
    MAX(order_datetime) AS order_datetime,
    MAX(customer_id) AS customer_id,
    MAX(restaurant_id) AS restaurant_id,
    MAX(driver_id) AS driver_id,
    MAX(payment_method) AS payment_method,
    MAX(order_status) AS order_status,
    MAX(tip) AS tip

FROM {{ ref('stg_orders') }}

GROUP BY order_id
