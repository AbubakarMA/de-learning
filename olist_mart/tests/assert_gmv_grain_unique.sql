-- Fails if the declared grain (month, state, category) repeats.
select revenue_month, customer_state, category_english, count(*) as n
from {{ ref('mart_gmv_monthly') }}
group by 1, 2, 3
having count(*) > 1