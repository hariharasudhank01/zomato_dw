select distinct
    row_number() over (order by rest_id) as row_id,
    rest_id,
    address_id,
    price_id,
    cuisine_id,
    rating_id,
    avg_cost_for_two,
    aggregate_rating,
    votes
from {{ ref('stg_zomato') }}
