-- Grain: One row per driver.
-- Physical implementation of the normalized driver entity.

SELECT
    driver_id,
    driver_name,
    vehicle_type,
    region,
    hire_date,
    status

FROM {{ ref('stg_drivers') }}
