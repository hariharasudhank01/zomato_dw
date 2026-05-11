-- Which cities offer the best value for money based on cost vs rating?

SELECT 
    a.city, 
    count(distinct f.rest_id), 
    avg(f.aggregate_rating) as avg_rating, 
    avg(f.avg_cost_for_two) as avg_cost_for_two 
FROM fact_restaurants f JOIN dim_address a ON f.address_id = a.address_id 
WHERE f.aggregate_rating > 0
GROUP BY a.city HAVING count(distinct f.rest_id) > 10 
ORDER BY avg(f.aggregate_rating)
LIMIT 10