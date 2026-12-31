-- One row per parcel with the first time it reached each milestone
select
parcel_id,
min(case when event_type = 'RECEIVED_AT_HUB' then event_at end) as received_at_hub_at,
min(case when event_type = 'DEPARTED_HUB' then event_at end) as departed_hub_at,
min(case when event_type = 'OUT_FOR_DELIVERY' then event_at end) as out_for_delivery_at,
min(case when event_type = 'DELIVERED' then event_at end) as delivered_at,
count(case when event_type = 'CUSTOMS_HOLD' then 1 end) as customs_holds,
max(event_at) as last_scan_at,
count(*) as scan_count
from {{ ref('stg_scan_events') }}
group by parcel_id
