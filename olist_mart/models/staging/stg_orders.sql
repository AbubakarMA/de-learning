-- Staging model: typed orders, deduplicated by latest load.
-- Grain: 1 row per order.
with typed as (
    select
        order_id,
        customer_id,
        order_status as status,
        try_cast(order_purchase_timestamp as timestamp_ntz)      as purchased_at,
        try_cast(order_approved_at as timestamp_ntz)            as approved_at,
        try_cast(order_delivered_carrier_date as timestamp_ntz) as delivered_carrier_at,
        try_cast(order_delivered_customer_date as timestamp_ntz) as delivered_customer_at,
        try_cast(order_estimated_delivery_date as timestamp_ntz) as estimated_delivery_at,
        loaded_at
    from {{ source('olist_raw', 'orders_landing') }}
),
ranked as (
    select *,
           row_number() over (partition by order_id order by loaded_at desc) as rn
    from typed
)
select order_id, customer_id, status, purchased_at, approved_at,
       delivered_carrier_at, delivered_customer_at, estimated_delivery_at, loaded_at
from ranked
where rn = 1