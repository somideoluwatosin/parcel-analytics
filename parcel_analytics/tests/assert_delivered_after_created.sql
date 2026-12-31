-- Fails if a parcel was delivered before it was created
select parcel_id, created_at, delivered_at
from {{ ref('fct_parcel_journeys') }}
where delivered_at < created_at
