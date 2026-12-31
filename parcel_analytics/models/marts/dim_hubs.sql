-- Hub dimension
select
hub_id,
hub_name,
country_code
from {{ ref('stg_hubs') }}
