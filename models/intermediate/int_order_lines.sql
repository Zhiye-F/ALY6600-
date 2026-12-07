-- Preserve the original order-line grain.
-- Generate a surrogate identifier because order_id and item_id
-- do not form a unique composite key.

SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            order_id,
            item_id,
            quantity,
            unit_price,
            line_total,
            discount
    ) AS order_line_id,

    order_id,
    item_id,
    quantity,
    unit_price,
    line_total,
    discount

FROM {{ ref('stg_orders') }}
