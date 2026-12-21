-- Bounce rate by day of week
-- columns: day_of_week, day_name, bounce_rate_pct
SELECT
    dt.day_of_week,
    dt.day_name,
    round(100.0 * avg(CASE WHEN f.is_bounce THEN 1 ELSE 0 END), 2) AS bounce_rate_pct
FROM fact_traffic AS f
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY dt.day_of_week, dt.day_name
ORDER BY dt.day_of_week;
