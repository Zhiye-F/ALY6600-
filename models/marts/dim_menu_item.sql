-- Grain: One row per menu item.
-- Preserve current menu attributes and listed prices.

SELECT
    item_id::BIGINT AS item_key,
    item_id,
    restaurant_id,
    item_name,
    item_category,
    base_price

FROM {{ ref('int_menu_items') }}
