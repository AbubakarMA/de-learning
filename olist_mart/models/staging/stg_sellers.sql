-- Staging model: typed, deduplicated sellers.
-- Grain: 1 row per seller.
with typed as (
    select
        seller_id,
        try_cast(seller_zip_code_prefix as int) as zip_code_prefix,
        trim(seller_city)                     as city,
        upper(trim(seller_state))             as state,
        loaded_at
    from {{ source('olist_raw', 'sellers_landing') }}
),
ranked as (
    select *,
           row_number() over (partition by seller_id order by loaded_at desc) as rn
    from typed
)
select seller_id, zip_code_prefix, city, state
from ranked
where rn = 1