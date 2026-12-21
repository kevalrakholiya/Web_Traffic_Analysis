-- Bounce rate by source type
-- columns: source_type, sessions, bounce_rate_pct
SELECT
    d.source_type     AS source_type,
    count(*)    AS sessions,
    round(100.0 * avg(CASE WHEN f.is_bounce THEN 1 ELSE 0 END), 2)    AS bounce_rate_pct
FROM fact_traffic AS f
JOIN dim_source AS d ON d.source_key = f.source_key
GROUP BY d.source_type
ORDER BY bounce_rate_pct DESC;
