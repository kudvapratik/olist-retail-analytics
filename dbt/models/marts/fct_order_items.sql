{{
    config(
        materialized='incremental',
        unique_key='order_item_id',
        incremental_strategy='merge',
    )
}}

with order_items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

sellers as (
    select * from {{ ref('stg_sellers') }}
),

-- using stg_customers (not deduped) so we can join on customer_id.

customers as (
    select * from {{ ref('stg_customers') }}
),

final as (
    select
        oi.order_item_id,
        oi.order_id,
        oi.product_id,
        oi.seller_id,
        c.customer_unique_id                                     as customer_id,
        o.order_date,
        o.order_status,
        o.is_on_time,
        o.actual_delivery_days,
        oi.item_revenue,
        oi.freight_value,
        oi.item_revenue + oi.freight_value                       as total_value,
        round(oi.item_revenue * 0.35, 2)                        as estimated_profit,
        p.product_category,
        s.seller_state,
        s.seller_city

    from order_items oi
    left join orders o
        on oi.order_id = o.order_id
    left join products p
        on oi.product_id = p.product_id
    left join sellers s
        on oi.seller_id = s.seller_id
    left join customers c
        on o.customer_id = c.customer_id

    {% if is_incremental() %}
        -- on incremental runs only process rows newer than what's already
        -- in the table. uses order_date as the watermark.
        where o.order_date > (select max(order_date) from {{ this }})
    {% endif %}
)

select * from final
