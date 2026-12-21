-- Top 5 cities by total session time (hours)
-- columns: city, total_session_hours
SELECT
    g.location_city AS city,
    round(sum(f.session_duration_sec) / 3600.0, 2) AS total_session_hours
FROM fact_traffic AS f
JOIN dim_geo AS g ON g.location_key = f.location_key
GROUP BY g.location_city
ORDER BY total_session_hours DESC, city
LIMIT 5;
