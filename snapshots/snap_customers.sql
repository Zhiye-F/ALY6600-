{% snapshot snap_customers %}

{{
    config(
        target_schema='metroeats_dw',
        unique_key='customer_id',
        strategy='check',
        check_cols=[
            'zip',
            'city',
            'state',
            'loyalty_tier'
        ]
    )
}}

-- Track historical changes in customer location
-- and loyalty membership.

SELECT
    customer_id,
    zip,
    city,
    state,
    loyalty_tier

FROM {{ ref('int_customers') }}

{% endsnapshot %}
