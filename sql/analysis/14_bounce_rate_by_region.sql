-- Bounce rate by region
-- columns: region, sessions, bounce_rate_pct
SELECT
    g.location_region AS region,
    count(*)          AS sessions,
    round(100.0 * avg(CASE WHEN f.is_bounce THEN 1 ELSE 0 END), 2)          AS bounce_rate_pct
FROM fact_traffic AS f
JOIN dim_geo AS g ON g.location_key = f.location_key
GROUP BY g.location_region
ORDER BY bounce_rate_pct DESC;
