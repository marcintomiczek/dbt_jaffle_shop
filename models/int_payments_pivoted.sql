with payments as (
    select * from {{ ref('stg_stripe__payments') }}
    where status = 'success'
)
, pivoted as (
    select
    order_id,
    {%- for method in ['bank_transfer', 'credit_card', 'coupon', 'gift_card'] %}
        sum(case when payment_method = '{{ method }}' then amount else 0 end) as {{method}}_amount
        {%- if not loop.last -%}
        ,
        {% endif %}
    {%- endfor %}
    from payments
    group by 1
)
select * from pivoted