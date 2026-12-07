-- Grain: One row per restaurant.
-- Physical implementation of the normalized restaurant entity.

SELECT
    restaurant_id,
    restaurant_name,
    cuisine,
    zip,
    city,
    state,
    commission_rate,
    is_active

FROM {{ ref('stg_restaurants') }}
