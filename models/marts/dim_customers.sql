-- one row per customer (identified by email), with province and order history
with customers as (

    -- the customers table can hold several rows per person; keep the latest one
    select * from {{ ref('stg_thecakedaddy_customers') }}
    qualify row_number() over (partition by email order by order_id desc, customer_id desc) = 1

),

provinces as (

    select * from {{ ref('provinces') }}

),

customer_orders as (

    select
        customer_email,
        min(order_date)     as first_order_date,
        max(order_date)     as most_recent_order_date,
        count(*)            as number_of_orders,
        sum(items_amount)   as lifetime_value
    from {{ ref('fct_orders') }}
    group by customer_email

)

select
    customers.email,
    customers.customer_id,
    customers.firstname                                     as first_name,
    customers.lastname                                      as last_name,
    customers.phone,
    provinces.province_code,
    coalesce(provinces.province_name, customers.province)   as province_name,
    provinces.country_name,
    customer_orders.first_order_date,
    customer_orders.most_recent_order_date,
    coalesce(customer_orders.number_of_orders, 0)           as number_of_orders,
    coalesce(customer_orders.lifetime_value, 0)             as lifetime_value,
    case
        when customer_orders.number_of_orders >= 2 then 'repeat'
        when customer_orders.number_of_orders = 1 then 'one-time'
        else 'no orders'
    end                                                     as customer_type
from customers
-- match on the full name (England) or the code (ENG)
left join provinces
    on {{ to_lower('customers.province') }} in (lower(provinces.province_name), lower(provinces.province_code))
left join customer_orders on customers.email = customer_orders.customer_email