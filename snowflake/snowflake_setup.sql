-- RETAIL_DW setup
use role accountadmin;

create warehouse if not exists dbt_wh
    warehouse_size = 'xsmall'
    auto_suspend = 60
    auto_resume = true
    initially_suspended = true
    comment = 'compute for dbt runs';

create warehouse if not exists bi_wh
    warehouse_size = 'xsmall'
    auto_suspend = 60
    auto_resume = true
    initially_suspended = true
    comment = 'compute for power bi';

create database if not exists retail_dw
    comment = 'olist retail analytics portfolio project';

use database retail_dw;

create schema if not exists raw;        -- manual csv loads land here
create schema if not exists staging;    -- dbt views, light cleanup
create schema if not exists snapshots;  -- scd2 history (snap_customers)
create schema if not exists marts;      -- final tables power bi reads from

create role if not exists dbt_role comment = 'transform role, owns raw/staging/snapshots/marts';
create role if not exists bi_role comment = 'read only, power bi - select on marts only';

grant role dbt_role to role sysadmin;
grant role bi_role to role sysadmin;


grant role sysadmin to user <SNOWFLAKE_USERNAME>;

grant usage on warehouse dbt_wh to role dbt_role;
grant usage on warehouse bi_wh to role bi_role;

grant usage on database retail_dw to role dbt_role;
grant all on schema retail_dw.raw to role dbt_role;
grant all on schema retail_dw.staging to role dbt_role;
grant all on schema retail_dw.snapshots to role dbt_role;
grant all on schema retail_dw.marts to role dbt_role;

-- power bi only ever needs marts 
grant usage on database retail_dw to role bi_role;
grant usage on schema retail_dw.marts to role bi_role;

-- grants for whatever already exists in marts
grant select on all tables in schema retail_dw.marts to role bi_role;
grant select on all views in schema retail_dw.marts to role bi_role;

-- future grants 
grant select on future tables in schema retail_dw.marts to role bi_role;
grant select on future views in schema retail_dw.marts to role bi_role;

grant all on future tables in schema retail_dw.raw to role dbt_role;
grant all on future views in schema retail_dw.staging to role dbt_role;
grant all on future tables in schema retail_dw.snapshots to role dbt_role;
grant all on future tables in schema retail_dw.marts to role dbt_role;
grant all on future views in schema retail_dw.marts to role dbt_role;

-- validate
show warehouses like '%_wh';
show schemas in database retail_dw;
show grants to role dbt_role;
show grants to role bi_role;
show grants of role dbt_role;
show grants of role bi_role;