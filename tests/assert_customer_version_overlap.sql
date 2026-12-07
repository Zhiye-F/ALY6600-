-- Customer version validity periods must not overlap.
-- Overlapping periods could duplicate fact records
-- during temporal joins.

SELECT
    a.customer_id,
    a.customer_key AS first_version,
    b.customer_key AS second_version

FROM {{ ref('dim_customer') }} a

JOIN {{ ref('dim_customer') }} b
    ON a.customer_id = b.customer_id
    AND a.customer_key < b.customer_key

WHERE a.effective_start_date <
      COALESCE(b.effective_end_date, 'infinity'::TIMESTAMP)

  AND b.effective_start_date <
      COALESCE(a.effective_end_date, 'infinity'::TIMESTAMP)
