{{
    config(
        materialized = 'incremental',
        unique_key = 'order_id'
    )
}}

-- one row per order, with its customer, province and item totals
with orders as (

    select * from {{ ref('stg_thecakedaddy_orders') }}

    {% if is_incremental() %}
    -- only orders updated since the last run, plus the 7 days before that
    where Updated_date >= {{ dbt.dateadd('day', -7, '(select max(updated_date) from ' ~ this ~ ')') }}
    {% endif %}

),

customers as (

    -- keep one customer row per order, so orders are never duplicated
    select * from {{ ref('stg_thecakedaddy_customers') }}
    qualify row_number() over (partition by order_id order by customer_id desc) = 1

),

items as (

    select * from {{ ref('int_order_items_summarized') }}

)

select
    orders.order_id,
    orders.Name                                     as order_name,
    customers.customer_id,
    customers.email                                 as customer_email,
    customers.province,
    orders.order_date_at                            as ordered_at,
    cast(orders.order_date_at as date)              as order_date,
    orders.Updated_date                             as updated_date,
    coalesce(items.item_quantity, 0)                as item_quantity,
    coalesce(items.items_amount, 0)                 as items_amount,
    coalesce(items.celebration_cakes_amount, 0)     as celebration_cakes_amount
from orders
left join customers on orders.order_id = customers.order_id
left join items on orders.order_id = items.order_id