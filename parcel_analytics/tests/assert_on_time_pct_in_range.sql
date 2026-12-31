-- Fails if any on-time percentage is outside 0-100
select carrier_name as name, on_time_pct from {{ ref('mart_sla_by_carrier') }}
where on_time_pct < 0 or on_time_pct > 100
union all
select hub_name, on_time_pct from {{ ref('mart_sla_by_hub') }}
where on_time_pct < 0 or on_time_pct > 100
