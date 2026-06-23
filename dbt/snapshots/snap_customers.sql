{% snapshot snap_customers %}

{{
    config(
        target_schema='snapshots',
        unique_key='customer_unique_id',
        strategy='check',
        check_cols=['customer_city', 'customer_state', 'customer_zip_code_prefix'],
    )
}}

select * from {{ ref('stg_customers_deduped') }}

{% endsnapshot %}
