-- one row per customer, one column per province
{% set provinces = ['England', 'Scotland', 'Wales', 'Northern Ireland'] %}

with customers as (

    select * from {{ ref('stg_thecakedaddy_customers') }}

)

select
    email,

    {% for province in provinces %}
    max(case when province = '{{ province }}' then 1 else 0 end) as {{ province | lower | replace(' ', '_') }}_customer
    {%- if not loop.last %},{% endif %}
    {% endfor %}

from customers
group by email