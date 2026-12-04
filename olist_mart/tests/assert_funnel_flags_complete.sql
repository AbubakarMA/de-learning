-- Fails if any flag is NULL, or any negative duration escapes unflagged.
select order_id
from {{ ref('mart_fulfillment_funnel') }}
where has_time_travel is null
   or has_missing_stage is null
   or (not has_time_travel
       and (days_purchase_to_approval < 0
         or days_approval_to_carrier < 0
         or days_carrier_to_customer < 0))