-- Does offering online delivery impact a restaurant's votes and rating across Indian cities?

SELECT 
    r.has_online_delivery, 
    count (distinct r.rest_id), 
    avg(f.aggregate_rating) as avg_rating, 
    avg(f.votes) as avg_votes
FROM fact_restaurants f JOIN dim_restaurant r ON f.rest_id = r.rest_id 
WHERE f.aggregate_rating > 0
GROUP BY r.has_online_delivery