-- Grain: One row per customer.
-- Standardize customer attributes and preserve missing contact values.

SELECT
    customer_id::INTEGER AS customer_id,
    TRIM(first_name) AS first_name,
    TRIM(last_name) AS last_name,
    NULLIF(LOWER(TRIM(email)), '') AS email,
    NULLIF(TRIM(phone::TEXT), '') AS phone,
    LPAD(TRIM(zip::TEXT), 5, '0') AS zip,
    TRIM(city) AS city,
    UPPER(TRIM(state)) AS state,
    LOWER(TRIM(loyalty_tier)) AS loyalty_tier,
    signup_date::DATE AS signup_date

FROM {{ source('metroeats', 'customers') }}
