-- Verify that order-level attributes are consistent
-- across all lines belonging to the same order.
-- Conflicting values would make order-header aggregation
-- unreliable and could distort tip calculations.

SELECT
    order_id

FROM {{ ref('stg_orders') }}

GROUP BY order_id

HAVING
       COUNT(DISTINCT order_datetime) > 1
    OR COUNT(DISTINCT customer_id) > 1
    OR COUNT(DISTINCT restaurant_id) > 1
    OR COUNT(DISTINCT driver_id) > 1
    OR COUNT(DISTINCT payment_method) > 1
    OR COUNT(DISTINCT order_status) > 1
    OR COUNT(DISTINCT tip) > 1
    OR (
        COUNT(tip) > 0
        AND COUNT(tip) < COUNT(*)
    )
