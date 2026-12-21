-- Top 5 cities by total page views
-- columns: city, total_page_views
-- note: The original 'Total Page Views - top 5 cities' query summed session duration; fixed here.
SELECT
    g.location_city AS city,
    sum(f.page_views)::BIGINT AS total_page_views
FROM fact_traffic AS f
JOIN dim_geo AS g ON g.location_key = f.location_key
GROUP BY g.location_city
ORDER BY total_page_views DESC, city
LIMIT 5;
