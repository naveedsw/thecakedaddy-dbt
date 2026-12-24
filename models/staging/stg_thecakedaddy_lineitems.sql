with source as (

    select * from {{ source('thecakedaddy', 'lineitems') }}

),

renamed as (

    select
        id                                                          as order_item_id,
        orderid,
        Title,
        Quantity,
        VariantPrice                  as unit_price,
        Quantity * VariantPrice       as line_amount

    from source

)

select * from renamed