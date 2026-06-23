with source as (
    select * from {{ source('raw', 'olist_customers') }}
),

renamed as (
    select
        customer_id,            -- order-scoped key, used to join orders → customers
        customer_unique_id,     -- real person identifier, used in dims and snapshot
        customer_zip_code_prefix,
        customer_city,
        customer_state
    from source
)

select * from renamed
