-- One row per parcel: its journey, SLA deadline and whether it was on time
with parcels as (
select * from {{ ref('stg_parcels') }}
),
milestones as (
select * from {{ ref('int_parcel_milestones') }}
)
select
p.parcel_id,
p.client_name,
p.carrier_id,
p.origin_hub_id,
p.created_at,
p.sla_days,
p.created_at + p.sla_days * interval 1 day as sla_deadline_at,
m.received_at_hub_at,
m.departed_hub_at,
m.out_for_delivery_at,
m.delivered_at,
m.last_scan_at,
m.scan_count,
m.customs_holds,
m.customs_holds > 0 as had_customs_hold,
m.delivered_at is not null as is_delivered,
case
when m.delivered_at is null then null
when m.delivered_at <= p.created_at + p.sla_days * interval 1 day then true
else false
end as is_on_time,
round(date_diff('minute', p.created_at, m.delivered_at) / 60.0, 1) as delivery_hours,
case
when m.delivered_at is not null then 'Delivered'
when m.out_for_delivery_at is not null then 'Out for delivery'
else 'In network'
end as journey_status
from parcels p
left join milestones m on p.parcel_id = m.parcel_id
