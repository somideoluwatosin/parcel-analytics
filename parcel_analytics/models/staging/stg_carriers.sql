-- One row per carrier
select
carrier_id,
carrier_name,
country_code
from {{ ref('raw_carriers') }}
