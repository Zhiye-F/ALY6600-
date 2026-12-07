-- Grain: One row per driver.
-- SCD Type 1: retain current operational attributes.

SELECT
    driver_id::BIGINT AS driver_key,
    driver_id,
    driver_name,
    vehicle_type,
    region,
    hire_date,
    status

FROM {{ ref('int_drivers') }}
