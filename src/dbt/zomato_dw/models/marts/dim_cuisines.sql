select distinct
    cuisine_id,
    cuisines
from {{ ref("stg_zomato") }}