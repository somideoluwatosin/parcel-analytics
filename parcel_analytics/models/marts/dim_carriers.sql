-- Carrier dimension
select
carrier_id,
carrier_name,
country_code
from {{ ref('stg_carriers') }}
