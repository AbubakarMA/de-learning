with typed as (
  select
    try_cast(payment_id  as int)          as payment_id,
    try_cast(customer_id as int)          as customer_id,
    try_cast(paid_on     as date)         as paid_on,
    try_cast(amount_usd  as number(10,2)) as amount_usd,
    status, source_file, loaded_at
  from {{ source('raw', 'payments_landing') }}
),
clean as (
  select * from typed
  where payment_id is not null and customer_id is not null
    and paid_on is not null and amount_usd is not null
),
ranked as (
  select *,
         row_number() over (partition by payment_id order by loaded_at desc) as rn
  from clean
)
select payment_id, customer_id, paid_on, amount_usd, status, source_file, loaded_at
from ranked
where rn = 1