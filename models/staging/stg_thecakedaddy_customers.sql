with source as (

    select * from {{ source('thecakedaddy', 'customers') }}

),

renamed as (

    select
        id                                      as customer_id,
        orderid                                as order_id,
        firstname,
        lastname,
       {{ to_lower('email') }}  as email,                      
        phone,                                  
        upper(trim(Address1)) as Address  ,
        province                 
    from source

)

select * from renamed