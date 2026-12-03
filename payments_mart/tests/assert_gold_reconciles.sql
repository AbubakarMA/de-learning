-- Fails if gold's total revenue differs from silver's total settled revenue.
with gold as (
    select coalesce(sum(revenue_usd), 0) as amt
    from {{ ref('revenue_by_segment') }}
),
silver as (
    select coalesce(sum(amount_usd), 0) as amt
    from {{ ref('stg_payments') }}
    where status = 'settled'
)
select 1 as failure
from gold, silver
where gold.amt != silver.amt