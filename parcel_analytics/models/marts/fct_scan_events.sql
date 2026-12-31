-- One row per scan event, built incrementally: after the first run,
-- only scans newer than the latest one already loaded are processed.
{{ config(
materialized='incremental',
unique_key='event_id',
on_schema_change='append_new_columns'
) }}

select
s.event_id,
s.parcel_id,
p.carrier_id,
s.event_type,
coalesce(s.hub_id, p.origin_hub_id) as hub_id,
s.event_at,
cast(s.event_at as date) as event_date
from {{ ref('stg_scan_events') }} s
join {{ ref('stg_parcels') }} p on s.parcel_id = p.parcel_id

{% if is_incremental() %}
where s.event_at > (select max(event_at) from {{ this }})
{% endif %}
