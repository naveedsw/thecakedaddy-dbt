-- one row per order: how many items, how much, and how much of it was Celebration Cakes
with items as (

    select
        orderid                     as order_id,
        Title                       as product_title,
        Quantity                    as quantity,
        Quantity * unit_price       as line_amount
    from {{ ref('stg_thecakedaddy_lineitems') }}

),

categories as (

    select * from {{ ref('product_categories') }}

),

joined as (

    select
        items.order_id,
        items.quantity,
        items.line_amount,
        categories.product_category
    from items
    left join categories
        on {{ to_lower('items.product_title') }} = {{ to_lower('categories.product_title') }}

)

select
    order_id,
    sum(quantity)       as item_quantity,
    sum(line_amount)    as items_amount,
    sum(case when product_category = 'Celebration Cakes' then line_amount else 0 end) as celebration_cakes_amount
from joined
group by order_id