-- Validate financial calculations and preserve
-- unknown discounts as NULL.

SELECT
    order_line_key,
    quantity,
    unit_price,
    gross_sales,
    discount,
    net_sales

FROM {{ ref('fct_order_line') }}

WHERE gross_sales IS DISTINCT FROM quantity * unit_price

   OR net_sales IS DISTINCT FROM gross_sales - discount
