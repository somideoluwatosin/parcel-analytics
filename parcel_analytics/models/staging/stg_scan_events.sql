-- One row per scan event, with duplicate scans removed.
-- A duplicate is the same parcel, event type, hub and timestamp scanned twice
-- under a different event_id; we keep the first event_id.
with ranked as (
select
event_id,
parcel_id,
event_type,
nullif(hub_id, '') as hub_id,
cast(event_at as timestamp) as event_at,
row_number() over (
partition by parcel_id, event_type, coalesce(hub_id, ''), event_at
order by event_id
) as rn
from {{ ref('raw_scan_events') }}
)
select
event_id,
parcel_id,
event_type,
hub_id,
event_at
from ranked
where rn = 1
