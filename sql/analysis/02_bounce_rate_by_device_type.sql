-- Bounce rate by device type
-- columns: device_type, sessions, bounce_rate_pct
SELECT
    d.device_type     AS device_type,
    count(*)    AS sessions,
    round(100.0 * avg(CASE WHEN f.is_bounce THEN 1 ELSE 0 END), 2)    AS bounce_rate_pct
FROM fact_traffic AS f
JOIN dim_device AS d ON d.device_key = f.device_key
GROUP BY d.device_type
ORDER BY bounce_rate_pct DESC;
