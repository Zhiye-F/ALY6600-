-- Preserve every normalized order line and ensure
-- that order counting measures are not duplicated.

WITH expected AS (

    SELECT
        l.order_id,
        COUNT(*) AS expected_lines,

        CASE
            WHEN h.order_status = 'cancelled' THEN 1
            ELSE 0
        END AS expected_cancelled_orders

    FROM {{ ref('int_order_lines') }} l

    JOIN {{ ref('int_order_headers') }} h
        ON l.order_id = h.order_id

    GROUP BY l.order_id, h.order_status

),

actual AS (

    SELECT
        order_id,
        COUNT(*) AS actual_lines,
        SUM(order_line_count) AS counted_lines,
        SUM(order_count) AS counted_orders,
        SUM(cancelled_order_count) AS counted_cancelled_orders

    FROM {{ ref('fct_order_line') }}

    GROUP BY order_id

)

SELECT
    e.order_id AS expected_order_id,
    a.order_id AS actual_order_id,
    e.expected_lines,
    a.actual_lines,
    a.counted_orders

FROM expected e

FULL OUTER JOIN actual a
    ON e.order_id = a.order_id

WHERE e.order_id IS NULL
   OR a.order_id IS NULL
   OR e.expected_lines IS DISTINCT FROM a.actual_lines
   OR e.expected_lines IS DISTINCT FROM a.counted_lines
   OR a.counted_orders IS DISTINCT FROM 1
   OR e.expected_cancelled_orders
      IS DISTINCT FROM a.counted_cancelled_orders
