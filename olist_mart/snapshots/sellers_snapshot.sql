{% snapshot sellers_snapshot %}

{{
    config(
      target_schema='snapshots',
      unique_key='seller_id',
      strategy='check',
      check_cols=['seller_city', 'seller_state']
    )
}}

-- We snapshot the raw landing table so we have a permanent,
-- immutable history of exactly what the source system sent us.
select * from {{ source('olist_raw', 'sellers_landing') }}

{% endsnapshot %}