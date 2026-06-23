# Olist Retail Analytics

A project built around the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) - roughly 112k order line items across ~99k orders. The goal was to build something interview-ready across the full analytics stack: Snowflake for warehousing, dbt Core for transformation, and Power BI as the reporting layer (in progress).

**Stack:** Snowflake · dbt Core · Power BI (coming soon)

---

## How it fits together

```
Kaggle CSVs (Olist)
      │
      ▼  S3 → COPY INTO
Snowflake RAW schema
      │
      ▼  dbt Core
Snowflake STAGING (views) → SNAPSHOTS (SCD2) → MARTS (tables)
      │
      ▼
Power BI — composite model, DAX, RLS/CLS (in progress)
```

---

## Snowflake

Database `RETAIL_DW` with four schemas: `RAW`, `STAGING`, `MARTS`, `SNAPSHOTS`.

Two separate warehouses - `DBT_WH` for dbt runs and `BI_WH` for Power BI - so a heavy transformation job doesn't compete with a live DirectQuery report for compute. Both are XS with 60s auto-suspend, so cost stays near zero when idle.

RBAC is set up with `DBT_ROLE` (full access across all schemas) and `BI_ROLE` (SELECT on MARTS only - no visibility into RAW or STAGING at all, not just restricted access). Both roles roll up into `SYSADMIN` rather than being granted directly to a user, which makes it straightforward to hand them to a service account later without restructuring anything. Future grants on MARTS mean new dbt models are automatically visible to Power BI without a manual re-grant after each run.

Setup scripts → [`snowflake/`](snowflake/)

---

## dbt

dbt Core CLI with `dbt-snowflake`. Runs as a dedicated service account (`DBT_SVC_USER`) using key-pair auth 

### Layers

| Layer | Materialisation | Schema |
|---|---|---|
| Staging | View | STAGING |
| Dims | Table | MARTS |
| Fact | Incremental (merge) | MARTS |
| Snapshot | Snapshot | SNAPSHOTS |

### Models

**Staging:**
- `stg_orders` - timestamp casts, delivery day calculation, `is_on_time` flag
- `stg_order_items` - composite key (`order_id || '-' || order_item_id`) since `order_item_id` alone is just a sequence within each order, not globally unique
- `stg_customers` - passthrough keeping both `customer_id` (order-scoped) and `customer_unique_id` (real person)
- `stg_customers_deduped` - one row per real person, feeds the snapshot and dim
- `stg_products` - joins the Portuguese → English category translation
- `stg_sellers` - passthrough

**Marts:**
- `fct_order_items` - incremental merge, grain is order line item
- `dim_customers`, `dim_products`, `dim_sellers`

**Snapshot:**
- `snap_customers` - SCD Type 2 on `customer_unique_id`, tracking changes to city/state/zip. Keyed on `customer_unique_id` rather than `customer_id` because Olist mints a fresh `customer_id` per order - snapshotting on it would never produce a Type 2 change row.

### Lineage

The DAG below shows the full dependency chain from raw sources through staging into marts. The customer path is worth noting - `stg_customers` fans out into `stg_customers_deduped`, which feeds both `snap_customers` and `dim_customers`. That split exists because the fact table needs to join on `customer_id` (order-scoped) while the dim and snapshot work at the person level (`customer_unique_id`).

![dbt lineage DAG](dbt/screenshots/dbt_dag.png)

### Tests

15 tests across all models - `unique` and `not_null` on all primary keys, and `dbt_utils.expression_is_true` checking `item_revenue >= 0` on the fact table.

---

## Setup

**Prerequisites:** Snowflake account, AWS account with an S3 bucket, Python 3.11+.

**Snowflake** - run the three scripts in [`snowflake/`](snowflake/) in order: `snowflake_setup.sql` first, then `dbt_service_user.sql`, then `raw_schema_load.sql`. The load script assumes the Olist CSVs are already uploaded to your S3 bucket under an `olist/` prefix — update the bucket name and your AWS account ID before running.

**dbt** - generate a key pair, register the public key on `DBT_SVC_USER` in Snowflake, copy `dbt/profiles.yml.example` to `~/.dbt/profiles.yml` and fill in your account identifier and private key path. Then:

```bash
cd dbt
dbt deps
dbt debug       # confirm connection before running anything
dbt snapshot
dbt run
dbt test
```

---

## What's next

Power BI layer - composite model (DirectQuery fact, Import dims), DAX measures, RLS/CLS via Tabular Editor
