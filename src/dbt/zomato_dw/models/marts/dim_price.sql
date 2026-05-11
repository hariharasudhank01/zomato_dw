select distinct
    price_id,
    price,
    currency
from {{ ref("stg_zomato") }}