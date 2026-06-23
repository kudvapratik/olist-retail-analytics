with source as (
    select * from {{ source('raw', 'olist_order_items') }}
),

renamed as (
    select
        -- composite key - order_item_id alone is just 1,2,3 within each order,
        -- not globally unique. concatenating gives us a proper surrogate key.
        order_id || '-' || order_item_id                        as order_item_id,
        order_id,
        product_id,
        seller_id,
        shipping_limit_date,
        price                                                    as item_revenue,
        freight_value

    from source
)

select * from renamed
