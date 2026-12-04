{{ config(materialized='incremental',
          unique_key='order_id',
          incremental_strategy='merge') }}

-- Gold mart: one row per delivered order, with lifecycle durations in days.
with durations as (
    select
        order_id,
        customer_id,
        purchased_at,
        approved_at,
        delivered_carrier_at,
        delivered_customer_at,
        estimated_delivery_at,
        loaded_at,
        datediff('day', purchased_at, approved_at)                   as days_purchase_to_approval,
        datediff('day', approved_at, delivered_carrier_at)           as days_approval_to_carrier,
        datediff('day', delivered_carrier_at, delivered_customer_at) as days_carrier_to_customer,
        datediff('day', purchased_at, delivered_customer_at)         as days_purchase_to_delivery,
        datediff('day', estimated_delivery_at::date, delivered_customer_at::date) as days_vs_estimate,
        (delivered_customer_at::date > estimated_delivery_at::date)  as is_late
    from {{ ref('stg_orders') }}
    where status = 'delivered'
    {% if is_incremental() %}
      and loaded_at > (select coalesce(max(loaded_at), '1900-01-01'::timestamp_ntz)
                       from {{ this }})
    {% endif %}
)
select *,
       coalesce(days_purchase_to_approval < 0
                or days_approval_to_carrier < 0
                or days_carrier_to_customer < 0, false) as has_time_travel,
       (approved_at is null
        or delivered_carrier_at is null
        or delivered_customer_at is null)              as has_missing_stage
from durations