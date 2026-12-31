-- One row per hub
select
hub_id,
hub_name,
country_code
from {{ ref('raw_hubs') }}
