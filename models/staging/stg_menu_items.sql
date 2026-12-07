-- Grain: One row per menu item.
-- Standardize item attributes and numeric data types.

SELECT
    item_id::INTEGER AS item_id,
    restaurant_id::INTEGER AS restaurant_id,
    TRIM(item_name) AS item_name,
    LOWER(TRIM(item_category)) AS item_category,
    base_price::NUMERIC(12,2) AS base_price

FROM {{ source('metroeats', 'menu_items') }}
