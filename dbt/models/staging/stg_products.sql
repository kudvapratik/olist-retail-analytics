with source as (
    select * from {{ source('raw', 'olist_products') }}
),

translation as (
    select * from {{ source('raw', 'product_category_name_translation') }}
),

renamed as (
    select
        p.product_id,
        coalesce(t.product_category_name_english, p.product_category_name)  as product_category,
        p.product_weight_g,
        p.product_length_cm,
        p.product_height_cm,
        p.product_width_cm,
        p.product_photos_qty,
        case
            when p.product_weight_g < 500    then 'Light'
            when p.product_weight_g < 5000   then 'Medium'
            else 'Heavy'
        end                                                      as weight_band

    from source p
    left join translation t
        on p.product_category_name = t.product_category_name
)

select * from renamed
