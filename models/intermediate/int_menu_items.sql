-- Grain: One row per menu item.
-- Preserve the restaurant reference and current menu price.

SELECT
    item_id,
    restaurant_id,
    item_name,
    item_category,
    base_price

FROM {{ ref('stg_menu_items') }}
