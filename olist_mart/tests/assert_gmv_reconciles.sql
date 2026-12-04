-- Fails if gold's millions differ from silver's item money, to the cent.
with gold as (
    select coalesce(sum(gmv_brl), 0) as amt
    from {{ ref('mart_gmv_monthly') }}
),
silver as (
    select coalesce(sum(i.price_brl + i.freight_brl), 0) as amt
    from {{ ref('stg_order_items') }} i
    join {{ ref('stg_orders') }} o on i.order_id = o.order_id
    where o.status in ('delivered', 'shipped')
)
select 1 as failure
from gold, silver
where gold.amt != silver.amt