with source as (

    select * from {{ source('thecakedaddy', 'customers') }}

),

renamed as (

    select
        id                                      as customer_id,
        orderid                                as order_id,
        firstname,
        lastname,
        lower(trim(email)) as email,                      
        phone,                                  
        upper(trim(Address1)) as Address                   
    from source

)

select * from renamed