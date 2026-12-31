-- SLA performance per carrier (delivered parcels only for on-time %)
select
c.carrier_name,
count(*) as parcels,
count(case when f.is_delivered then 1 end) as delivered,
count(case when f.is_on_time then 1 end) as delivered_on_time,
round(100.0 * count(case when f.is_on_time then 1 end) / nullif(count(case when f.is_delivered then 1 end), 0), 1) as on_time_pct,
round(avg(f.delivery_hours), 1) as avg_delivery_hours,
count(case when f.had_customs_hold then 1 end) as parcels_with_customs_hold
from {{ ref('fct_parcel_journeys') }} f
join {{ ref('dim_carriers') }} c on f.carrier_id = c.carrier_id
group by c.carrier_name
order by on_time_pct desc
