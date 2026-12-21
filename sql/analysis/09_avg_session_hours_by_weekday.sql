-- Average session duration (hours) by day of week
-- columns: day_of_week, day_name, avg_session_hours
SELECT
    dt.day_of_week,
    dt.day_name,
    round(avg(f.session_duration_sec) / 3600.0, 4) AS avg_session_hours
FROM fact_traffic AS f
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY dt.day_of_week, dt.day_name
ORDER BY dt.day_of_week;
