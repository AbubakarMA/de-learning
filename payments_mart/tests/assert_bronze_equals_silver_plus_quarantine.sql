-- dbt test fails if this query returns any rows.
with bronze as (select count(*) as cnt from {{ source('raw', 'payments_landing') }}),
silver as (select count(*) as cnt from {{ ref('stg_payments') }}),
quarantine as (select count(*) as cnt from {{ ref('stg_payments_quarantine') }})
select 1 as failure
from bronze, silver, quarantine
where bronze.cnt != silver.cnt + quarantine.cnt