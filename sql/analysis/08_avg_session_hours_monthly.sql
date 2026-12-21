-- Average session duration (hours) by month of year
-- columns: month, month_name, avg_session_hours
-- note: Months are pooled across 2020 and 2021, as in the original report.
SELECT
    dt.month,
    dt.month_name,
    round(avg(f.session_duration_sec) / 3600.0, 4) AS avg_session_hours
FROM fact_traffic AS f
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY dt.month, dt.month_name
ORDER BY dt.month;
