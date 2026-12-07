-- Allocated tips must reconcile to the original
-- order-level tip for every individual order.

WITH fact_tips AS (

    SELECT
        order_id,
        COUNT(*) AS line_count,
        COUNT(allocated_tip) AS known_tip_count,
        SUM(allocated_tip) AS total_allocated_tip

    FROM {{ ref('fct_order_line') }}

    GROUP BY order_id

)

SELECT
    h.order_id,
    h.tip AS original_tip,
    f.total_allocated_tip

FROM {{ ref('int_order_headers') }} h

FULL OUTER JOIN fact_tips f
    ON h.order_id = f.order_id

WHERE h.order_id IS NULL
   OR f.order_id IS NULL

   OR h.tip IS DISTINCT FROM f.total_allocated_tip

   OR (
       h.tip IS NOT NULL
       AND f.known_tip_count <> f.line_count
   )
