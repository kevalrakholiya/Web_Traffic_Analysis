-- Share of total page views by region
-- columns: region, page_views_share_pct
SELECT
    g.location_region AS region,
    round(100.0 * sum(f.page_views)::BIGINT / (SELECT sum(page_views) FROM fact_traffic), 2) AS page_views_share_pct
FROM fact_traffic AS f
JOIN dim_geo AS g ON g.location_key = f.location_key
GROUP BY g.location_region
ORDER BY page_views_share_pct DESC;
