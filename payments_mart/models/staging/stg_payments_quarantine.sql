-- Rows that failed typing, preserved with a reason.
with typed as (
  select
    payment_id, customer_id, paid_on, amount_usd, status, source_file, loaded_at
  from {{ source('raw', 'payments_landing') }}
)
select *, 'failed_typing' as quarantine_reason
from typed
where try_cast(payment_id  as int) is null
   or try_cast(customer_id as int) is null
   or try_cast(paid_on     as date) is null
   or try_cast(amount_usd  as number(10,2)) is null