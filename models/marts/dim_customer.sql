-- Grain: One row per historical customer version.
-- Combine SCD Type 2 history with current Type 1 attributes.

SELECT
    ('x' || SUBSTRING(s.dbt_scd_id, 1, 15))
        ::BIT(60)::BIGINT AS customer_key,

    s.customer_id,

    -- Type 1 attributes
    c.first_name,
    c.last_name,
    c.email,
    c.phone,

    -- Type 2 attributes
    s.zip,
    s.city,
    s.state,
    s.loyalty_tier,

    -- Type 0 attribute
    c.signup_date,

    -- SCD administrative columns
    s.dbt_valid_from::TIMESTAMP AS effective_start_date,
    s.dbt_valid_to::TIMESTAMP AS effective_end_date,

    CASE
        WHEN s.dbt_valid_to IS NULL THEN TRUE
        ELSE FALSE
    END AS is_current

FROM {{ ref('snap_customers') }} s

JOIN {{ ref('int_customers') }} c
    ON s.customer_id = c.customer_id
