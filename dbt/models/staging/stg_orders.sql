with source as (
    select * from {{ source('raw', 'olist_orders') }}
),

renamed as (
    select
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp::date                           as order_date,
        order_approved_at,
        order_delivered_carrier_date,
        order_delivered_customer_date,
        order_estimated_delivery_date,

        -- actual delivery days from purchase to customer receipt
        datediff(
            'day',
            order_purchase_timestamp,
            order_delivered_customer_date
        )                                                        as actual_delivery_days,

        -- on time if delivered on or before estimated date
        case
            when order_delivered_customer_date is null then null
            when order_delivered_customer_date <= order_estimated_delivery_date then true
            else false
        end                                                      as is_on_time

    from source
)

select * from renamed
