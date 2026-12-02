with payments as (
    select * from {{ ref('stg_payments') }}
    where status = 'settled'
),
customers as (
    select * from {{ source('raw', 'customers_v2') }}
)
select
    date_trunc('month', p.paid_on) as revenue_month,
    coalesce(c.segment, 'unknown') as segment,
    sum(p.amount_usd) as revenue_usd,
    count(p.payment_id) as settled_count
from payments p
left join customers c
  on  p.customer_id = c.customer_id
  and p.paid_on >= c.valid_from
  and p.paid_on <  c.valid_to
group by 1, 2