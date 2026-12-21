-- Bounce rate by content segment
-- columns: content_segment, sessions, bounce_rate_pct
SELECT
    d.content_segment     AS content_segment,
    count(*)    AS sessions,
    round(100.0 * avg(CASE WHEN f.is_bounce THEN 1 ELSE 0 END), 2)    AS bounce_rate_pct
FROM fact_traffic AS f
JOIN dim_device AS d ON d.device_key = f.device_key
GROUP BY d.content_segment
ORDER BY bounce_rate_pct DESC;
