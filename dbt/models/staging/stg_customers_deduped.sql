-- deduped to one row per real person (customer_unique_id) for use in
-- dim_customers and snap_customers. keeping this separate from stg_customers

with customers as (
    select * from {{ ref('stg_customers') }}
),

deduped as (
    select
        customer_unique_id,
        customer_zip_code_prefix,
        customer_city,
        customer_state,
        row_number() over (
            partition by customer_unique_id
            order by customer_id  -- arbitrary but deterministic tiebreak
        )                                                        as rn
    from customers
)

select
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
from deduped
where rn = 1
