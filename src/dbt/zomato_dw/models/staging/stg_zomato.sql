with 

source as (
    select * from {{ source("zomato_db", "zomato_raw_data")}}
),

stg_zomato as (
    select
        "Restaurant ID"::bigint as rest_id,
        "Restaurant Name"::varchar(100) as rest_name,
        "City"::varchar(100) as city,
        "Address"::varchar(250) as address,
        "Locality Verbose"::varchar(250) as locality,
        "Longitude"::double precision as longitude,
        "Latitude"::double precision as latitude,
        "Cuisines"::varchar(50) as cuisines,
        "Average Cost for two"::float as avg_cost_for_two,
        "Currency"::varchar(5) as currency,
        "Has Table booking"::boolean has_table_booking,
        "Has Online delivery"::boolean has_online_delivery,
        "Is delivering now"::boolean is_delivering_now,
        "Price range"::int price,
        "Aggregate rating"::double precision aggregate_rating,
        "Rating color"::varchar(10) rating_color,
        "Rating text"::varchar(10) rating_text,
        "Votes"::int votes,
        "Address_id"::bigint address_id,
        "Price_id"::bigint price_id,
        "Cuisine_id"::bigint cuisine_id,
        "Rating_id"::bigint rating_id
    from source
)

select * from stg_zomato

