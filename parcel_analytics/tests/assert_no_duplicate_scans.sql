-- Fails if the same parcel has the same event type, hub and time more than once
select
parcel_id,
event_type,
hub_id,
event_at,
count(*) as scans
from {{ ref('stg_scan_events') }}
group by 1, 2, 3, 4
having count(*) > 1
