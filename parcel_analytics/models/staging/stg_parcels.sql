-- One row per parcel
select
parcel_id,
client_name,
carrier_id,
origin_hub_id,
cast(created_at as timestamp) as created_at,
cast(sla_days as integer) as sla_days
from {{ ref('raw_parcels') }}
