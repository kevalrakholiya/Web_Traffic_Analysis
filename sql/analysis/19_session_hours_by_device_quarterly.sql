-- Total session time (hours) by device type, per quarter
-- columns: device_type, year, quarter, total_session_hours
SELECT
    d.device_type,
    dt.year,
    dt.quarter,
    round(sum(f.session_duration_sec) / 3600.0, 2) AS total_session_hours
FROM fact_traffic AS f
JOIN dim_device AS d ON d.device_key = f.device_key
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY d.device_type, dt.year, dt.quarter
ORDER BY d.device_type, dt.year, dt.quarter;
