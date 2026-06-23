with products as (
    select * from {{ ref('stg_products') }}
)

select
    product_id,
    product_category,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    product_photos_qty,
    weight_band
from products
