with customers as (
    select * from {{ ref('stg_customers_deduped') }}
)

select
    customer_unique_id,
    customer_city,
    customer_state,
    customer_zip_code_prefix
from customers
