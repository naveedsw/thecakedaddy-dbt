-- an order's total must equal the sum of its line items: returns the orders where it does not
with line_items as (

    select
        orderid             as order_id,
        sum(line_amount)    as line_items_total
    from {{ ref('stg_thecakedaddy_lineitems') }}
    group by orderid

)

select
    orders.order_id,
    orders.items_amount,
    coalesce(line_items.line_items_total, 0)    as line_items_total
from {{ ref('fct_orders') }} as orders
left join line_items on orders.order_id = line_items.order_id
where abs(orders.items_amount - coalesce(line_items.line_items_total, 0)) > 0.01