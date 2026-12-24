with source as (

    select * from {{ source('thecakedaddy', 'orders') }}

),

renamed as (

    select
        Id                              as order_id,
        Name,
        Note                            as order_note,
        cast(CreatedAt as timestamp)    as order_date_at,
        cast(UpdatedAt as date)         as Updated_date
    from source

)

select * from renamed