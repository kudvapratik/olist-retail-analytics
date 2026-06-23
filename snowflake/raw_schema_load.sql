use role accountadmin;

create storage integration if not exists s3_olist_int
    type = external_stage
    storage_provider = 's3'
    enabled = true
    //storage_aws_role_arn = 'arn:aws:iam::<YOUR_ACCOUNT_ID>:role/retail-dw-snowflake-s3-role'
	storage_allowed_locations = ('s3://retail-dw-olist-portfolio/olist/');


desc storage integration s3_olist_int;

grant usage on integration s3_olist_int to role dbt_role;

use role dbt_role;
use warehouse dbt_wh;
use database retail_dw;
use schema raw;

create file format if not exists raw.olist_csv_format
    type = 'csv'
    field_delimiter = ','
    skip_header = 1
    field_optionally_enclosed_by = '"'
    null_if = ('', 'NULL', 'null')
    empty_field_as_null = true
    compression = 'auto';

-- external stage 
create stage if not exists raw.olist_stage
    storage_integration = s3_olist_int
    url = 's3://retail-dw-olist-portfolio/olist/'
    file_format = raw.olist_csv_format;

-- validate
list @raw.olist_stage;


-- ddl

create or replace table raw.olist_orders (
    order_id                       varchar,
    customer_id                    varchar,
    order_status                   varchar,
    order_purchase_timestamp       timestamp_ntz,
    order_approved_at              timestamp_ntz,
    order_delivered_carrier_date   timestamp_ntz,
    order_delivered_customer_date  timestamp_ntz,
    order_estimated_delivery_date  timestamp_ntz
);

create or replace table raw.olist_order_items (
    order_id            varchar,
    order_item_id        varchar,  
    product_id           varchar,
    seller_id             varchar,
    shipping_limit_date   timestamp_ntz,
    price                 number(10,2),
    freight_value         number(10,2)
);

create or replace table raw.olist_customers (
    customer_id                varchar,
    customer_unique_id         varchar,  
    customer_zip_code_prefix   varchar,
    customer_city               varchar,
    customer_state               varchar
);

create or replace table raw.olist_products (
    product_id                    varchar,
    product_category_name         varchar, 
    product_name_lenght            number,   -- as is from file
    product_description_lenght     number,
    product_photos_qty             number,
    product_weight_g                number,
    product_length_cm               number,
    product_height_cm               number,
    product_width_cm                number
);

create or replace table raw.olist_sellers (
    seller_id                varchar,
    seller_zip_code_prefix   varchar,
    seller_city               varchar,
    seller_state               varchar
);

create or replace table raw.product_category_name_translation (
    product_category_name           varchar,
    product_category_name_english   varchar
);

--load data

copy into raw.olist_orders
    from @raw.olist_stage/olist_orders_dataset.csv
    file_format = (format_name = raw.olist_csv_format)
    on_error = 'abort_statement';

copy into raw.olist_order_items
    from @raw.olist_stage/olist_order_items_dataset.csv
    file_format = (format_name = raw.olist_csv_format)
    on_error = 'abort_statement';

copy into raw.olist_customers
    from @raw.olist_stage/olist_customers_dataset.csv
    file_format = (format_name = raw.olist_csv_format)
    on_error = 'abort_statement';

copy into raw.olist_products
    from @raw.olist_stage/olist_products_dataset.csv
    file_format = (format_name = raw.olist_csv_format)
    on_error = 'abort_statement';

copy into raw.olist_sellers
    from @raw.olist_stage/olist_sellers_dataset.csv
    file_format = (format_name = raw.olist_csv_format)
    on_error = 'abort_statement';

copy into raw.product_category_name_translation
    from @raw.olist_stage/product_category_name_translation.csv
    file_format = (format_name = raw.olist_csv_format)
    on_error = 'abort_statement';

-- validate
select 'olist_orders' as tbl, count(*) as row_count from raw.olist_orders
union all
select 'olist_order_items', count(*) from raw.olist_order_items
union all
select 'olist_customers', count(*) from raw.olist_customers
union all
select 'olist_products', count(*) from raw.olist_products
union all
select 'olist_sellers', count(*) from raw.olist_sellers
union all
select 'product_category_name_translation', count(*) from raw.product_category_name_translation;