-- Grain: One row per restaurant.
-- SCD Type 1: retain the latest restaurant attributes.

SELECT
    restaurant_id::BIGINT AS restaurant_key,
    restaurant_id,
    restaurant_name,
    cuisine,
    zip,
    city,
    state,
    commission_rate::NUMERIC(6,4) AS commission_rate,
    is_active

FROM {{ ref('int_restaurants') }}