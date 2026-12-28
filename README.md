# The Cake Daddy: dbt + Databricks

An end-to-end dbt project that turns raw order data for The Cake Daddy, a cake shop, into tested, analytics-ready tables on Databricks.

It was built in the dbt platform and deployed as a production job, with separate branches and pull requests for the main steps.

## Architecture

```mermaid
flowchart LR
    src_li[(lineitems)] --> stg_li[stg_thecakedaddy_lineitems]
    src_o[(orders)] --> stg_o[stg_thecakedaddy_orders]
    src_c[(customers)] --> stg_c[stg_thecakedaddy_customers]

    stg_li --> int_items[int_order_items_summarized]
    seed_cat[/product_categories/] --> int_items
    stg_c --> int_prov[int_customer_province_pivoted]

    int_items --> fct[fct_orders]
    stg_o --> fct
    stg_c --> fct

    fct --> dim[dim_customers]
    stg_c --> dim
    seed_prov[/provinces/] --> dim
```

## Models

| Layer | Model | Materialization | Description |
|---|---|---|---|
| Staging | `stg_thecakedaddy_customers` | view | Customers with cleaned emails and addresses |
| Staging | `stg_thecakedaddy_orders` | view | Orders with typed dates |
| Staging | `stg_thecakedaddy_lineitems` | view | Order lines with a calculated line amount |
| Intermediate | `int_order_items_summarized` | view | Item quantity and value per order, including celebration cakes |
| Intermediate | `int_customer_province_pivoted` | view | One row per customer email, one column per UK nation |
| Marts | `fct_orders` | incremental | One row per order, with customer, province and item totals |
| Marts | `dim_customers` | table | One row per customer, with order history, lifetime value and customer type |
| Marts | `time_spine_daily` | table | One row per day, used by the Semantic Layer |

## Key features

- **Incremental loading:** `fct_orders` merges on `order_id` and reprocesses a 7-day window to catch late updates.
- **Jinja:** the `to_lower` macro standardizes text for cleaning and joins, and a loop generates the province columns.
- **Seeds:** `product_categories`, `provinces` and `order_statuses` hold reference data in version control.
- **Data tests:** `unique`, `not_null`, `accepted_values`, `relationships` and `dbt_utils.expression_is_true`, plus a singular test that checks order totals against their line items.
- **Semantic Layer:** one semantic model (`orders`) defines the metrics below.

## Metrics

| Metric | Definition |
|---|---|
| `revenue` | Sum of item values, before shipping, discounts or tax |
| `order_count` | Number of orders |
| `items_sold` | Total number of items sold |
| `celebration_cake_revenue` | Sum of celebration cake values |
| `average_order_value` | Revenue divided by number of orders |

## Project structure

```
macros/            reusable Jinja macros
models/
  staging/         source definitions and cleaned source tables
  intermediate/    reusable business logic
  marts/           fact and dimension tables, metrics, time spine
seeds/             reference data (CSV)
tests/             singular tests
```

## How to run it

You need a dbt environment connected to Databricks, with `customers`, `orders` and `lineitems` tables in the `workspace.thecakedaddy` schema. To use another location, edit `models/staging/_thecakedaddy_source.yml`. The raw data is not included in this repository.

```bash
dbt deps
dbt build
```

`dbt build` loads the seeds, builds the models and runs the tests.

To query a metric through the Semantic Layer:

```bash
dbt sl query --metrics revenue --group-by metric_time__month
```

## Tech stack

Databricks, dbt, SQL, Jinja, `dbt_utils`, GitHub
