-- Grain: One row per restaurant.
-- Standardize cuisine, location and restaurant attributes.

SELECT
    restaurant_id::INTEGER AS restaurant_id,
    TRIM(restaurant_name) AS restaurant_name,
    LOWER(TRIM(cuisine)) AS cuisine,
    LPAD(TRIM(zip::TEXT), 5, '0') AS zip,
    TRIM(city) AS city,
    UPPER(TRIM(state)) AS state,
    commission_rate::NUMERIC(5,4) AS commission_rate,
    is_active::BOOLEAN AS is_active

FROM {{ source('metroeats', 'restaurants') }}
