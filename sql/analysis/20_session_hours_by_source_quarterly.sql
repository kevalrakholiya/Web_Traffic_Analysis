-- Total session time (hours) by source type, per quarter
-- columns: source_type, year, quarter, total_session_hours
SELECT
    d.source_type,
    dt.year,
    dt.quarter,
    round(sum(f.session_duration_sec) / 3600.0, 2) AS total_session_hours
FROM fact_traffic AS f
JOIN dim_source AS d ON d.source_key = f.source_key
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY d.source_type, dt.year, dt.quarter
ORDER BY d.source_type, dt.year, dt.quarter;
