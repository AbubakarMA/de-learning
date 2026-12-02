-- Fails if any customer has overlapping validity windows.
-- Returns the customer_id and the two conflicting versions.
select
  a.customer_id,
  a.valid_from as version_a_from,
  a.valid_to as version_a_to,
  b.valid_from as version_b_from,
  b.valid_to as version_b_to
from {{ source('raw', 'customers_v2') }} a
join {{ source('raw', 'customers_v2') }} b
  on  a.customer_id = b.customer_id
  and a.valid_from < b.valid_from          -- a starts before b
  and b.valid_from < a.valid_to            -- but b starts before a ends = overlap