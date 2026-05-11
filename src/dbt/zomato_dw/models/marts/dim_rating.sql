select distinct
    rating_id,
    rating_color,
    rating_text
from {{ ref("stg_zomato") }}