-- Grain: One row per individual order line.
-- Build the transaction fact table using normalized
-- order headers, order lines and dimensional attributes.

WITH order_lines AS (

    SELECT
        l.order_line_id,
        l.order_id,
        l.item_id,
        l.quantity,
        l.unit_price,
        l.line_total,
        l.discount,

        h.order_datetime,
        h.customer_id,
        h.restaurant_id,
        h.driver_id,
        h.payment_method,
        h.order_status,
        h.tip

    FROM {{ ref('int_order_lines') }} l

    JOIN {{ ref('int_order_headers') }} h
        ON l.order_id = h.order_id

),

numbered_lines AS (

    SELECT
        *,

        COUNT(*) OVER (
            PARTITION BY order_id
        ) AS lines_per_order,

        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_line_id
        ) AS line_number

    FROM order_lines

),

allocated_lines AS (

    SELECT
        *,

        CASE
            WHEN tip IS NULL THEN NULL

            WHEN line_number = lines_per_order THEN
                tip - ROUND(tip / lines_per_order, 6)
                    * (lines_per_order - 1)

            ELSE ROUND(tip / lines_per_order, 6)

        END AS allocated_tip

    FROM numbered_lines

),

customer_versions AS (

    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY effective_start_date, customer_key
        ) AS version_number

    FROM {{ ref('dim_customer') }}

)

SELECT
    a.order_line_id AS order_line_key,
    a.order_id,

    -- Dimension foreign keys
    c.customer_key,
    r.restaurant_key,
    m.item_key,
    d.driver_key,
    dt.date_key,

    -- Transaction attributes
    a.order_datetime,
    a.payment_method,
    a.order_status,

    -- Transaction measures
    a.quantity,
    a.unit_price,
    a.line_total::NUMERIC(14,2) AS gross_sales,
    a.discount,

    (a.line_total - a.discount)
        ::NUMERIC(14,2) AS net_sales,

    a.allocated_tip::NUMERIC(18,6) AS allocated_tip,

    -- Counting measures
    1 AS order_line_count,

    CASE
        WHEN a.line_number = 1 THEN 1
        ELSE 0
    END AS order_count,

    CASE
        WHEN a.line_number = 1
             AND a.order_status = 'cancelled'
        THEN 1
        ELSE 0
    END AS cancelled_order_count,

    -- Data quality flags
    CASE
        WHEN a.quantity > 3 OR a.quantity <= 0
        THEN TRUE
        ELSE FALSE
    END AS quantity_outlier_flag,

    CASE
        WHEN a.restaurant_id <> m.restaurant_id
        THEN TRUE
        ELSE FALSE
    END AS restaurant_item_mismatch_flag

FROM allocated_lines a

LEFT JOIN customer_versions c
    ON a.customer_id = c.customer_id

    AND (
        a.order_datetime >= c.effective_start_date
        OR c.version_number = 1
    )

    AND (
        a.order_datetime < c.effective_end_date
        OR c.effective_end_date IS NULL
    )

LEFT JOIN {{ ref('dim_restaurant') }} r
    ON a.restaurant_id = r.restaurant_id

LEFT JOIN {{ ref('dim_menu_item') }} m
    ON a.item_id = m.item_id

LEFT JOIN {{ ref('dim_driver') }} d
    ON a.driver_id = d.driver_id

LEFT JOIN {{ ref('dim_date') }} dt
    ON a.order_datetime::DATE = dt.calendar_date
