-- Top 5 cities by number of sessions
-- columns: city, sessions
-- note: The original 'Total Sessions - top 5 cities' query summed page views; fixed here.
SELECT
    g.location_city AS city,
    count(*) AS sessions
FROM fact_traffic AS f
JOIN dim_geo AS g ON g.location_key = f.location_key
GROUP BY g.location_city
ORDER BY sessions DESC, city
LIMIT 5;
