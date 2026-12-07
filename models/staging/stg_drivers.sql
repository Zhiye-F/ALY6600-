-- Grain: One row per driver.
-- Standardize driver attributes and data types.

SELECT
    driver_id::INTEGER AS driver_id,
    TRIM(driver_name) AS driver_name,
    LOWER(TRIM(vehicle_type)) AS vehicle_type,
    LOWER(TRIM(region)) AS region,
    hire_date::DATE AS hire_date,
    LOWER(TRIM(status)) AS status

FROM {{ source('metroeats', 'drivers') }}
