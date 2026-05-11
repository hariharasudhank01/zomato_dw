select distinct
    address_id,
    city,
    address,
    longitude,
    latitude
from {{ ref("stg_zomato") }}