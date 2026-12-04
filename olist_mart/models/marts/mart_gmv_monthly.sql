{{ config(materialized='table') }}

-- Gold mart: monthly GMV per customer state per English category.
-- Grain: 1 row per (revenue_month, customer_state, category_english).
select
    date_trunc('month', o.purchased_at)          as revenue_month,
    c.state                                    as customer_state,
    coalesce(p.category_english, 'unknown')    as category_english,
    sum(i.price_brl + i.freight_brl)           as gmv_brl,
    count(*)                                   as item_count
from {{ ref('stg_order_items') }} i
join {{ ref('stg_orders') }} o
    on i.order_id = o.order_id
join {{ ref('stg_customers') }} c
    on o.customer_id = c.customer_id
left join {{ ref('stg_products') }} p
    on i.product_id = p.product_id
where o.status in ('delivered', 'shipped')
group by 1, 2, 3