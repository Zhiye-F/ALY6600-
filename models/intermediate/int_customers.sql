-- Grain: One row per customer.
-- Physical implementation of the normalized customer entity.

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    zip,
    city,
    state,
    loyalty_tier,
    signup_date

FROM {{ ref('stg_customers') }}
