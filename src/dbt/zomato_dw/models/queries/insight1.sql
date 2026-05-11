-- Which cuisines and cities consistently produce the highest rated restaurants in India?

SELECT 
    c.cuisines,
    COUNT(DISTINCT f.rest_id) as restaurant_count,
    AVG(f.aggregate_rating) as avg_rating
FROM fact_restaurants f
JOIN dim_cuisines c ON f.cuisine_id = c.cuisine_id
WHERE f.votes > 0
GROUP BY c.cuisines
ORDER BY avg_rating DESC
LIMIT 10