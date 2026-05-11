select distinct
    rest_id,
    rest_name,
    has_online_delivery,
    has_table_booking,
    is_delivering_now
from {{ ref("stg_zomato") }}