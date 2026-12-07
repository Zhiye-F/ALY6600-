-- Each snapshotted customer must have exactly one current version.
-- Multiple current versions could cause duplicate fact rows
-- and inflate customer-level sales.

SELECT
    customer_id

FROM {{ ref('snap_customers') }}

GROUP BY customer_id

HAVING COUNT(*) FILTER (
    WHERE dbt_valid_to IS NULL
) <> 1
