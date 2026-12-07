-- Grain: One row per calendar date.
-- Generate a continuous calendar covering the order period.

WITH date_range AS (

    SELECT
        MIN(order_datetime::DATE) AS start_date,
        MAX(order_datetime::DATE) AS end_date

    FROM {{ ref('int_order_headers') }}

),

calendar AS (

    SELECT
        GENERATE_SERIES(
            start_date::TIMESTAMP,
            end_date::TIMESTAMP,
            INTERVAL '1 day'
        )::DATE AS calendar_date

    FROM date_range

)

SELECT
    TO_CHAR(calendar_date, 'YYYYMMDD')::INTEGER AS date_key,

    calendar_date,

    EXTRACT(YEAR FROM calendar_date)::INTEGER AS year,

    EXTRACT(QUARTER FROM calendar_date)::INTEGER AS quarter,

    EXTRACT(MONTH FROM calendar_date)::INTEGER AS month_number,

    TO_CHAR(calendar_date, 'FMMonth') AS month_name,

    EXTRACT(WEEK FROM calendar_date)::INTEGER AS week_of_year,

    EXTRACT(DAY FROM calendar_date)::INTEGER AS day_of_month,

    EXTRACT(ISODOW FROM calendar_date)::INTEGER AS day_of_week,

    TO_CHAR(calendar_date, 'FMDay') AS day_name,

    CASE
        WHEN EXTRACT(ISODOW FROM calendar_date) IN (6, 7)
        THEN TRUE
        ELSE FALSE
    END AS is_weekend

FROM calendar
