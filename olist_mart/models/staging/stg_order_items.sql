-- Staging model: typed order items (the money layer).
-- Grain: 1 row per item inside an order.
with typed as (
    select
        order_id,
        order_item_id,
        product_id,
        seller_id,
        try_cast(shipping_limit_date as timestamp_ntz) as shipping_limit_at,
        try_cast(price as number(10,2)) as price_usd,
        try_cast(freight_value as number(10,2)) as freight_usd
    from {{ source('olist_raw', 'order_items_landing') }}
)
select * from typed