-- Staging model: typed customers.
-- Grain: 1 row per order-scoped customer_id (NOT per person).
with typed as (
    select
        customer_id,
        customer_unique_id,
        try_cast(customer_zip_code_prefix as int) as zip_code_prefix,
        trim(customer_city)                       as city,
        upper(trim(customer_state))               as state,
        loaded_at
    from {{ source('olist_raw', 'customers_landing') }}
),
ranked as (
    select *,
           row_number() over (partition by customer_id order by loaded_at desc) as rn
    from typed
)
select customer_id, customer_unique_id, zip_code_prefix, city, state
from ranked
where rn = 1