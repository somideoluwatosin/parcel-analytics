-- SLA performance per origin hub
select
h.hub_name,
count(*) as parcels,
count(case when f.is_delivered then 1 end) as delivered,
count(case when f.is_on_time then 1 end) as delivered_on_time,
round(100.0 * count(case when f.is_on_time then 1 end) / nullif(count(case when f.is_delivered then 1 end), 0), 1) as on_time_pct,
round(avg(f.delivery_hours), 1) as avg_delivery_hours,
count(case when f.journey_status <> 'Delivered' then 1 end) as not_yet_delivered
from {{ ref('fct_parcel_journeys') }} f
join {{ ref('dim_hubs') }} h on f.origin_hub_id = h.hub_id
group by h.hub_name
order by on_time_pct desc
