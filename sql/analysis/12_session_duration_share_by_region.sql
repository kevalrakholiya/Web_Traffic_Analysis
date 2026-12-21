-- Share of total session time by region
-- columns: region, session_duration_share_pct
SELECT
    g.location_region AS region,
    round(100.0 * sum(f.session_duration_sec) / (SELECT sum(session_duration_sec) FROM fact_traffic), 2) AS session_duration_share_pct
FROM fact_traffic AS f
JOIN dim_geo AS g ON g.location_key = f.location_key
GROUP BY g.location_region
ORDER BY session_duration_share_pct DESC;
